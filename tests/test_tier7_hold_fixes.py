"""Fixes from the first tier-7 campaign (evidence/2026-12-02/p3-tier7-hold-01).

timing_progress_vetoed_by_checklist: the evaluator listed "Timing recovery: FAIL"
for a verified timing_progress candidate (dot4_retime_opt, WNS -4.105 -> -0.591 ns)
and rejected it, so the progress was discarded.

unknown_value_repair_reverts_optimisation: a resetless circular buffer read X from
an uninitialised pointer; repair got no diagnosis and reverted to the first design
(delay512_opt).
"""
from pathlib import Path

import yaml

from autortl.roles import Evaluation, admits_promotion
from autortl.triage import unknown_value_hint

DOT4_ITER3 = """# EVALUATION — iteration 3
## Contract check
- Top latency annotation: PASS — candidate declares `// @latency 4`, matching authoritative latency.
- Simulation and tool gates: PASS — compile, elaboration, and simulation succeeded.
- Routed metrics and integrity: PASS — routed reports are recorded.
- Behavioral contract: PASS — the fixed testbench passes.
- Timing recovery: FAIL — candidate remains timing-infeasible (WNS -0.591 ns), so it does not recover timing closure.
- Timing progress: PASS — setup WNS improves from -4.105 ns to -0.591 ns.

## Summary
- Passed: 5 of 6
- Failed: 1 of 6
- Improved over previous best: YES

## Recommendation
REJECT

## Reason
Valid timing progress, but still infeasible at 5 ns.
"""


def test_recorded_dot4_evaluation_is_rejected_by_the_model_but_admitted_as_progress():
    ev = Evaluation.parse(DOT4_ITER3)
    assert ev.recommendation == "REJECT" and ev.failed == 1
    assert ev.closure_only_failures()
    assert admits_promotion(ev, "timing_progress")


def test_closure_only_failures_never_admit_anything_but_timing_progress():
    ev = Evaluation.parse(DOT4_ITER3)
    for kind in (None, "objective", "timing_recovery"):
        assert not admits_promotion(ev, kind)


def test_a_failed_progress_check_is_not_a_closure_veto():
    raw = DOT4_ITER3.replace("- Timing progress: PASS", "- Timing progress: FAIL").replace(
        "Passed: 5 of 6", "Passed: 4 of 6").replace("Failed: 1 of 6", "Failed: 2 of 6")
    ev = Evaluation.parse(raw)
    assert not ev.closure_only_failures() and not admits_promotion(ev, "timing_progress")


def test_any_other_failed_or_unresolved_check_still_rejects():
    other = DOT4_ITER3.replace("- Behavioral contract: PASS", "- Behavioral contract: FAIL").replace(
        "Passed: 5 of 6", "Passed: 4 of 6").replace("Failed: 1 of 6", "Failed: 2 of 6")
    assert not admits_promotion(Evaluation.parse(other), "timing_progress")
    unresolved = DOT4_ITER3.replace("- Behavioral contract: PASS", "- Behavioral contract: INVESTIGATE")
    assert not admits_promotion(Evaluation.parse(unresolved), "timing_progress")


def test_inconsistent_summary_or_restart_is_not_overridden():
    inconsistent = DOT4_ITER3.replace("Passed: 5 of 6", "Passed: 5 of 7")
    assert not admits_promotion(Evaluation.parse(inconsistent), "timing_progress")
    restart = DOT4_ITER3.replace("## Recommendation\nREJECT", "## Recommendation\nRESTART")
    assert not admits_promotion(Evaluation.parse(restart), "timing_progress")


def test_a_clean_accept_still_admits_every_kind():
    clean = DOT4_ITER3.replace("- Timing recovery: FAIL", "- Timing recovery: PASS").replace(
        "Passed: 5 of 6", "Passed: 6 of 6").replace("Failed: 1 of 6", "Failed: 0 of 6").replace(
        "## Recommendation\nREJECT", "## Recommendation\nACCEPT")
    ev = Evaluation.parse(clean)
    assert ev.recommendation == "ACCEPT"
    for kind in ("objective", "timing_recovery", "timing_progress"):
        assert admits_promotion(ev, kind)
    assert not admits_promotion(ev, None)


RESETLESS = """module delay512 (input wire clk, input wire [15:0] din, output reg [15:0] dout);
    reg [15:0] mem [0:511];
    reg [8:0] ptr;
    always @(posedge clk) begin mem[ptr] <= din; dout <= mem[ptr]; ptr <= ptr + 9'd1; end
endmodule
"""
WITH_RESET = RESETLESS.replace("input wire clk,", "input wire clk, input wire rst,")
X_LOG = "FAIL: edge 512 dout=xxxx expected 0005\nTEST FAILED: 2588 errors\n"


def test_unknown_values_in_a_resetless_design_name_the_missing_initial_value():
    hint = unknown_value_hint(X_LOG, RESETLESS)
    assert "initial value" in hint and "no reset input" in hint
    assert "Keep the optimised structure" in hint


def test_unknown_values_with_a_reset_port_point_at_the_reset_branch():
    hint = unknown_value_hint(X_LOG, WITH_RESET)
    assert "reset branch" in hint and "no reset input" not in hint


def test_single_bit_x_is_detected_and_ordinary_failures_get_no_hint():
    assert unknown_value_hint("FAIL: cycle 9 out_valid=x expected 1\n", RESETLESS)
    for log in ("FAIL: cycle 9 y=0 expected 4294967296\n", "FAIL: addr 0x1f data 0xab expected 0xcd\n",
                "TEST PASSED\n"):
        assert unknown_value_hint(log, RESETLESS) == ""


def test_taxonomy_records_both_failures():
    root = Path(__file__).resolve().parents[1]
    entries = yaml.safe_load((root / "data" / "taxonomy.yaml").read_text(encoding="utf-8"))["harness_failures"]
    assert "timing_progress_vetoed_by_checklist" in entries
    assert "unknown_value_repair_reverts_optimisation" in entries
