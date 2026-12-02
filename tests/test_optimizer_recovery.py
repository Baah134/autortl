"""Bound candidate design repairs and prioritize verified timing recovery."""
import json
from unittest.mock import Mock
import pytest
from autortl import fsm
from autortl.bestofn import Candidate
from autortl.config import RunConfig
from autortl.report_parser import VivadoMetrics
from autortl.roles import Evaluation
from autortl.triage import FailureKind
from tests.test_fsm_resume import SOURCE, WINNER, configuration, install_models, install_tools, write_mock_tool_receipts


def setup_candidate(tmp_path, monkeypatch, fixes=1):
    o = fsm.Orchestrator(RunConfig(mode="optimize", top_module="m", max_fix_attempts=fixes), tmp_path / "run")
    tb = tmp_path / "m_tb.v"; tb.write_text("// frozen temporal test")
    parent = o.state.iter_dir(1)
    candidate = Candidate(SOURCE, "standard")
    repair = Mock(return_value=WINNER)
    monkeypatch.setattr(o.generator, "fix", repair)
    return o, candidate, o._infer_contract(SOURCE, "m"), tb, parent, repair


def test_compile_repair_restarts_all_gates_and_retains_each_source(tmp_path, monkeypatch):
    o, c, contract, tb, parent, repair = setup_candidate(tmp_path, monkeypatch)
    calls = []
    def tool(name, *args, **kwargs):
        work = args[2] if name == "xvlog_check" else args[4]
        calls.append((name, work))
        if name == "xvlog_check" and work.name == "cand_standard":
            (work / "xvlog.log").write_text("WARNING: [VRFC 10-3609] overwriting previous definition")
            return False, "WARNING: [VRFC 10-3609] overwriting previous definition", FailureKind.DESIGN
        return True, "", FailureKind.DESIGN
    monkeypatch.setattr(o, "_tool", tool)
    errors = []
    o._verify_optimization_candidate(c, contract, tb, [], parent, errors)
    assert c.alive and c.ladder_rungs_passed == 4
    assert [name for name, _ in calls] == ["xvlog_check", "xvlog_check", "xsim_run"]
    assert calls[0][1].name == "cand_standard" and calls[1][1].name == "repair_001"
    assert c.artifact_dir == calls[-1][1]
    assert (parent / "cand_standard/m.v").read_text() == SOURCE
    assert (c.artifact_dir / "m.v").read_text() == WINNER
    assert "overwriting" in (parent / "cand_standard/xvlog.log").read_text()
    assert "frozen companion" in repair.call_args.args[1]
    assert repair.call_args.args[3] == tb.read_text()
    assert len(errors) == 1 and repair.call_count == 1


@pytest.mark.parametrize("kind", [FailureKind.INFRA, FailureKind.UNKNOWN])
@pytest.mark.parametrize("stage", ["xvlog_check", "xsim_run"])
def test_infrastructure_never_consumes_design_repair(tmp_path, monkeypatch, kind, stage):
    o, c, contract, tb, parent, repair = setup_candidate(tmp_path, monkeypatch)
    def tool(name, *args, **kwargs):
        return (False, "license unavailable", kind) if name == stage else (True, "", FailureKind.DESIGN)
    monkeypatch.setattr(o, "_tool", tool)
    errors = []
    o._verify_optimization_candidate(c, contract, tb, [], parent, errors)
    assert c.alive and c.ladder_rungs_passed < 4 and c.verilog == SOURCE
    assert c.fail_reason.startswith("unverified:") and errors == []
    repair.assert_not_called()
    assert o.state.read_designs() == []


def test_shared_compile_and_simulation_repair_bound(tmp_path, monkeypatch):
    o, c, contract, tb, parent, repair = setup_candidate(tmp_path, monkeypatch, fixes=2)
    calls = []
    def tool(name, *args, **kwargs):
        work = args[2] if name == "xvlog_check" else args[4]
        calls.append((name, work.name))
        if work.name == "cand_standard" or name == "xsim_run":
            return False, "TEST FAILED controlled design failure", FailureKind.DESIGN
        return True, "", FailureKind.DESIGN
    monkeypatch.setattr(o, "_tool", tool)
    errors = []
    o._verify_optimization_candidate(c, contract, tb, [], parent, errors)
    assert not c.alive and c.ladder_rungs_passed < 4
    assert repair.call_count == 2 and len(errors) == 3
    assert repair.call_args_list[0].args[4] == []
    assert repair.call_args_list[1].args[4] == ["TEST FAILED controlled design failure"]
    assert [work for name, work in calls if name == "xvlog_check"] == ["cand_standard", "repair_001", "repair_002"]


@pytest.mark.parametrize("stage", ["xvlog_check", "xsim_run"])
def test_zero_repair_budget_is_honored(tmp_path, monkeypatch, stage):
    o, c, contract, tb, parent, repair = setup_candidate(tmp_path, monkeypatch, fixes=0)
    monkeypatch.setattr(o, "_tool", lambda name, *args, **kwargs: (False, "FAIL broken RTL", FailureKind.DESIGN) if name == stage else (True, "", FailureKind.DESIGN))
    o._verify_optimization_candidate(c, contract, tb, [], parent, [])
    assert not c.alive and c.ladder_rungs_passed < 4
    repair.assert_not_called()


def test_repair_cannot_change_public_interface(tmp_path, monkeypatch):
    o, c, contract, tb, parent, repair = setup_candidate(tmp_path, monkeypatch)
    repair.return_value = "module m(output [7:0] other); assign other=0; endmodule"
    tool = Mock(return_value=(False, "FAIL compile", FailureKind.DESIGN))
    monkeypatch.setattr(o, "_tool", tool)
    o._verify_optimization_candidate(c, contract, tb, [], parent, [])
    assert not c.alive and c.ladder_rungs_passed == 0
    assert tool.call_count == 1 and repair.call_count == 1
    assert (parent / "cand_standard/repair_001/m.v").read_text() == repair.return_value


def test_full_loop_promotes_higher_area_timing_recovery_and_done_replays(tmp_path, monkeypatch):
    cfg = configuration(tmp_path)
    o = fsm.Orchestrator(cfg, tmp_path / "run")
    install_models(o); install_tools(monkeypatch)
    def metrics(work):
        base = "iter_000" in work.parts
        return VivadoMetrics(sim_passed=True, lut_used=13 if base else 20, lut_total=100,
            ff_used=6 if base else 30, ff_total=200, wns_ns=-.931 if base else .2,
            whs_ns=.091 if base else .1, timing_met=not base)
    monkeypatch.setattr(fsm.vivado, "full_metrics", metrics)
    result = o.run()
    assert result["best_iteration"] == 1 and result["timing_closed"] is True
    assert result["improvement_kind"] == "timing_recovery" and result["best_metrics"]["lut_used"] == 20
    facts = json.loads((o.state.run_dir / "iter_001/evaluation_facts.json").read_text())
    assert facts["improvement_kind"] == "timing_recovery" and facts["measured_improvement"] is True
    assert facts["candidate_timing_feasible"] and not facts["previous_best_timing_feasible"]
    assert o.state.read_designs()[-1]["improvement_kind"] == "timing_recovery"
    resumed = fsm.Orchestrator(RunConfig.load(o.state.run_dir / "config.json"), o.state.run_dir)
    install_models(resumed, forbidden=True)
    assert resumed.run() == result


# taxonomy: infeasible_progress_discarded. fir8 seed -9.918 ns; verified candidates -3.797/-2.766 ns were discarded.
PROGRESS_2 = WINNER.replace("y=1", "y=rst")
PROGRESS_3 = WINNER.replace("y=1", "y=~rst")


def progress_loop(tmp_path, monkeypatch, iterations, slack):
    """slack: iteration -> (wns, whs, timing_met); iteration 0 is the baseline."""
    cfg = configuration(tmp_path); cfg.max_iterations = iterations
    o = fsm.Orchestrator(cfg, tmp_path / "run")
    install_models(o); install_tools(monkeypatch)
    generate = Mock(side_effect=[WINNER, PROGRESS_2, PROGRESS_3][:iterations])
    monkeypatch.setattr(o.generator, "generate", generate)
    def metrics(work):
        it = next(int(p[5:]) for p in work.parts if p.startswith("iter_"))
        wns, whs, met = slack[it]
        return VivadoMetrics(sim_passed=True, lut_used=13 + it, lut_total=100, ff_used=6, ff_total=200,
                             wns_ns=wns, whs_ns=whs, timing_met=met)
    monkeypatch.setattr(fsm.vivado, "full_metrics", metrics)
    return o, generate


def test_infeasible_progress_is_retained_but_never_counts_as_closure(tmp_path, monkeypatch):
    from curriculum.runner import _accepted
    o, generate = progress_loop(tmp_path, monkeypatch, 2,
        {0: (-9.918, .05, False), 1: (-3.797, .05, False), 2: (-5.0, .05, False)})
    result = o.run()
    designs = o.state.read_designs()
    assert [(d["iteration"], d["is_best"], d.get("improvement_kind")) for d in designs] == [
        (0, True, None), (1, True, "timing_progress"), (2, False, None)]
    # The next iteration builds on the progress candidate, not the seed.
    assert generate.call_args_list[1].args[1] == WINNER
    facts = json.loads((o.state.run_dir / "iter_001/evaluation_facts.json").read_text())
    assert facts["improvement_kind"] == "timing_progress" and facts["measured_improvement"] is True
    assert not facts["candidate_timing_feasible"] and not facts["previous_best_timing_feasible"]
    worse = json.loads((o.state.run_dir / "iter_002/evaluation_facts.json").read_text())
    assert worse["improvement_kind"] is None and worse["measured_improvement"] is False
    assert result["status"] == "done" and result["best_iteration"] == 1
    assert result["timing_closed"] is False and result["improvement_kind"] == "timing_progress"
    assert result["best_metrics"]["wns_ns"] == -3.797
    assert (o.state.run_dir / "m_best.v").read_text() == WINNER
    assert _accepted(result, {}) == (False, "timing closure failed")
    resumed = fsm.Orchestrator(RunConfig.load(o.state.run_dir / "config.json"), o.state.run_dir)
    install_models(resumed, forbidden=True)
    assert resumed.run() == result


# taxonomy: timing_progress_vetoed_by_checklist (p3-tier7-hold-01, dot4_retime_opt -4.105 -> -0.591 ns).
@pytest.mark.parametrize("vetoes_other_check", [False, True])
def test_closure_only_veto_does_not_discard_timing_progress(tmp_path, monkeypatch, vetoes_other_check):
    from tests.test_tier7_hold_fixes import DOT4_ITER3
    raw = DOT4_ITER3
    if vetoes_other_check:
        raw = raw.replace("- Behavioral contract: PASS", "- Behavioral contract: FAIL").replace(
            "Passed: 5 of 6", "Passed: 4 of 6").replace("Failed: 1 of 6", "Failed: 2 of 6")
    o, generate = progress_loop(tmp_path, monkeypatch, 2,
        {0: (-4.105, .105, False), 1: (-.591, .204, False), 2: (-3.0, .2, False)})
    def evaluate(*args, **kwargs):
        o.budget.charge_llm()
        return Evaluation.parse(raw)
    o.evaluator.evaluate = Mock(side_effect=evaluate)
    result = o.run()
    designs = [(d["iteration"], d["is_best"], d.get("improvement_kind")) for d in o.state.read_designs()]
    overrides = [e for e in o.state.read_events() if e.get("outcome") == "timing_progress_closure_veto_overridden"]
    if vetoes_other_check:
        assert designs == [(0, True, None), (1, False, None), (2, False, None)] and overrides == []
        assert result["best_iteration"] == 0
    else:
        assert designs == [(0, True, None), (1, True, "timing_progress"), (2, False, None)]
        assert generate.call_args_list[1].args[1] == WINNER  # iteration 2 builds on the progress
        assert [e["iteration"] for e in overrides] == [1]
        assert result["best_iteration"] == 1 and result["timing_closed"] is False


def test_feasible_candidate_after_progress_is_timing_recovery(tmp_path, monkeypatch):
    from curriculum.runner import _accepted
    o, generate = progress_loop(tmp_path, monkeypatch, 3,
        {0: (-9.918, .05, False), 1: (-3.797, .05, False), 2: (-2.766, .04, False), 3: (.1, .05, True)})
    result = o.run()
    assert [d.get("improvement_kind") for d in o.state.read_designs()] == [
        None, "timing_progress", "timing_progress", "timing_recovery"]
    assert [call.args[1] for call in generate.call_args_list] == [SOURCE, WINNER, PROGRESS_2]
    assert result["best_iteration"] == 3 and result["timing_closed"] is True
    assert result["improvement_kind"] == "timing_recovery"
    assert _accepted(result, {}) == (True, "mandatory gates passed")


def test_infeasible_candidate_never_replaces_feasible_incumbent_in_loop(tmp_path, monkeypatch):
    o, generate = progress_loop(tmp_path, monkeypatch, 2,
        {0: (-9.918, .05, False), 1: (.1, .05, True), 2: (-.01, .5, False)})
    result = o.run()
    assert [(d["is_best"], d.get("improvement_kind")) for d in o.state.read_designs()] == [
        (True, None), (True, "timing_recovery"), (False, None)]
    assert result["best_iteration"] == 1 and result["timing_closed"] is True


def test_compile_repair_journal_replay_does_not_repeat_model_fix(tmp_path, monkeypatch):
    cfg = configuration(tmp_path); cfg.max_fix_attempts = 1
    o = fsm.Orchestrator(cfg, tmp_path / "run")
    install_models(o); install_tools(monkeypatch)
    repair = Mock(return_value=WINNER); monkeypatch.setattr(o.generator, "fix", repair)
    original = fsm.vivado.xvlog_check
    def compile(files, config, work, **kwargs):
        if work.name == "cand_standard":
            return False, "WARNING: [VRFC 10-3609] overwriting previous definition", FailureKind.DESIGN
        if work.name == "repair_001":
            raise KeyboardInterrupt("interrupted repaired compile")
        return original(files, config, work, **kwargs)
    monkeypatch.setattr(fsm.vivado, "xvlog_check", compile)
    with pytest.raises(KeyboardInterrupt): o.run()
    assert repair.call_count == 1
    resumed = fsm.Orchestrator(RunConfig.load(o.state.run_dir / "config.json"), o.state.run_dir)
    install_models(resumed); install_tools(monkeypatch)
    duplicate = Mock(side_effect=AssertionError("journaled fix must not repeat"))
    monkeypatch.setattr(resumed.generator, "fix", duplicate)
    result = resumed.run()
    assert result["best_iteration"] == 1
    assert result["best_artifact_dir"].endswith("repair_001")
    duplicate.assert_not_called()
    assert (o.state.run_dir / "iter_001/cand_standard/m.v").is_file()
    assert (o.state.run_dir / "iter_001/cand_standard/repair_001/m.v").is_file()



def test_repair_cannot_change_known_latency(tmp_path, monkeypatch):
    o, c, contract, tb, parent, repair = setup_candidate(tmp_path, monkeypatch)
    contract.latency_known = True; contract.latency = 1
    c.verilog = "// @latency 1\n" + c.verilog  # the candidate declares the contract latency
    repair.return_value = "// @latency 2\n" + WINNER
    tool = Mock(return_value=(False, "FAIL compile", FailureKind.DESIGN))
    monkeypatch.setattr(o, "_tool", tool)
    o._verify_optimization_candidate(c, contract, tb, [], parent, [])
    assert not c.alive and "latency" in c.fail_reason
    assert tool.call_count == 1 and repair.call_count == 1


def test_completed_experiment_with_unclosed_baseline_is_explicit(tmp_path, monkeypatch):
    o = fsm.Orchestrator(configuration(tmp_path), tmp_path / "run")
    install_models(o); install_tools(monkeypatch)
    monkeypatch.setattr(o.generator, "generate", Mock(return_value="module invalid; endmodule"))
    monkeypatch.setattr(fsm.vivado, "full_metrics", lambda work: VivadoMetrics(
        sim_passed=True,lut_used=13,lut_total=100,ff_used=6,ff_total=200,
        wns_ns=-.931,whs_ns=.091,timing_met=False))
    result = o.run()
    assert result["status"] == "done" and result["best_iteration"] == 0
    assert result["timing_closed"] is False and result["improvement_kind"] is None
    o.evaluator.evaluate.assert_not_called()



def test_non_ascii_candidate_reaches_evaluation_and_promotion(tmp_path, monkeypatch):
    o = fsm.Orchestrator(configuration(tmp_path), tmp_path / "run")
    install_models(o); install_tools(monkeypatch)
    source = "// café Ω 中文\n" + WINNER
    monkeypatch.setattr(o.generator, "generate", Mock(return_value=source))
    result = o.run()
    assert result["best_iteration"] == 1 and result["timing_closed"] is True
    assert (o.state.run_dir / "m_best.v").read_text(encoding="utf-8") == source
    assert (o.state.run_dir / "iter_001/cand_standard/m.v").read_text(encoding="utf-8") == source



@pytest.mark.parametrize("change", ["tamper", "delete"])
def test_done_binds_generated_child_dependency(tmp_path, monkeypatch, change):
    from tests.test_fsm_build import create
    o, _ = create(tmp_path, monkeypatch)
    result = o.run(); assert result["status"] == "done"
    child = o.state.run_dir / "modules/counter8_core/counter8_core.v"
    if change == "delete": child.unlink()
    else: child.write_bytes(child.read_bytes() + b"\n// changed child identity\n")
    resumed = fsm.Orchestrator(RunConfig.load(o.state.run_dir / "config.json"), o.state.run_dir)
    forbidden = Mock(side_effect=AssertionError("DONE must not regenerate child"))
    monkeypatch.setattr(resumed.generator, "generate", forbidden)
    with pytest.raises(ValueError, match="Completed"):
        resumed.run()
    forbidden.assert_not_called()


def test_finalization_does_not_bless_changed_verified_child(tmp_path, monkeypatch):
    from tests.test_fsm_build import create, RTL
    o, _ = create(tmp_path, monkeypatch)
    count = 0
    def generate(*args, **kwargs):
        nonlocal count
        count += 1
        if count == 2:
            child = o.state.run_dir / "modules/counter8_core/counter8_core.v"
            child.write_bytes(child.read_bytes() + b"\n// changed after verified simulation\n")
        return RTL
    monkeypatch.setattr(o.generator, "generate", Mock(side_effect=generate))
    result = o.run()
    assert result["status"] == "infra_blocked" and result["failure_kind"] == "infra"
    assert "verification dependency" in result["error"]
    assert o.state.load_fsm()["phase"] == "INFRA_BLOCKED"
    assert not (o.state.run_dir / "counter8_best.v").exists()
