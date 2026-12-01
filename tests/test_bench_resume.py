"""bench --resume: a no-verdict campaign continues in place (quota_stop_reruns_finished_entries)."""
import json

import pytest

from curriculum import runner
from tests.test_curriculum import curriculum, frozen_runtime, records, successful_metrics  # noqa: F401  (fixture)

import run


def blocked_then_done(orch, blocked):
    """First pass: `blocked` entries hit the usage limit; every later pass finishes."""
    seen = []

    def construct(cfg, run_dir):
        run_dir.mkdir(parents=True, exist_ok=True)
        (run_dir / "runtime.json").write_text(json.dumps(frozen_runtime()))
        seen.append(run_dir)
        instance = orch.return_value.__class__()
        first = sum(1 for d in seen if d == run_dir) == 1
        if first and run_dir.name in blocked:
            instance.run.return_value = {"status": "model_blocked", "failure_kind": "infra",
                                         "error_code": "CODEX_QUOTA"}
        else:
            instance.run.return_value = {"status": "done", "best_metrics": successful_metrics()}
        return instance

    orch.side_effect = construct
    return seen


def only_campaign(output):
    campaigns = sorted(output.glob("tier0_*"))
    assert len(campaigns) == 1
    return campaigns[0]


def test_quota_blocked_campaign_resumes_in_place_and_gets_a_verdict(curriculum):
    _, orch, output = curriculum
    seen = blocked_then_done(orch, {"c"})
    assert runner.run_tier(0, output_root=output) == 3
    assert not runner.RESULTS.exists()  # infrastructure never enters the history
    campaign = only_campaign(output)
    first_dirs = list(seen)

    assert runner.run_tier(0, output_root=output, resume=campaign) == 0
    assert only_campaign(output) == campaign  # no new campaign folder
    assert sorted(seen[len(first_dirs):]) == sorted(first_dirs)  # same run_dirs, so finished runs are not redone
    record = records()[-1]
    assert record["passed"] == 5 and record["resumes"] == 1 and record["evidence_dir"] == str(campaign)
    assert (campaign / "summary-before-resume-1.json").is_file()
    assert json.loads((campaign / "summary-before-resume-1.json").read_text())["infra_blocked_entries"] == ["c"]


def test_resume_refuses_a_campaign_that_already_has_a_verdict(curriculum):
    _, orch, output = curriculum
    assert runner.run_tier(0, output_root=output) == 0
    with pytest.raises(ValueError, match="already has a verdict"):
        runner.run_tier(0, output_root=output, resume=only_campaign(output))


def test_resume_refuses_changed_sources(curriculum):
    root, orch, output = curriculum
    blocked_then_done(orch, {"a"})
    assert runner.run_tier(0, output_root=output) == 3
    (root / "tier0" / "b" / "m.v").write_text("module m; wire w; endmodule")
    with pytest.raises(ValueError, match="frozen inputs"):
        runner.run_tier(0, output_root=output, resume=only_campaign(output))


def test_resume_refuses_a_different_entry_selection(curriculum):
    _, orch, output = curriculum
    blocked_then_done(orch, {"a"})
    assert runner.run_tier(0, output_root=output) == 3
    with pytest.raises(ValueError, match="frozen inputs"):
        runner.run_tier(0, output_root=output, resume=only_campaign(output), entries=["a", "b"])


def test_resume_refuses_a_folder_without_frozen_inputs(curriculum, tmp_path):
    _, _, output = curriculum
    old = tmp_path / "old_campaign"
    old.mkdir()
    with pytest.raises(ValueError, match="campaign-inputs.json"):
        runner.run_tier(0, output_root=output, resume=old)


def test_cli_passes_resume_to_the_runner(monkeypatch, tmp_path):
    calls = {}
    import curriculum.runner as module
    monkeypatch.setattr(module, "run_tier", lambda tier, **kw: calls.update(tier=tier, **kw) or 0)
    monkeypatch.setattr("llm.client.check_model", lambda model: None)
    assert run.main(["bench", "--tier", "2", "--resume", str(tmp_path)]) == 0
    assert calls["tier"] == 2 and calls["resume"] == tmp_path
