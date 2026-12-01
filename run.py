#!/usr/bin/env python3
"""AutoRTL v4 CLI.

  python run.py optimize --design d.v --tb d_tb.v --top d --objective minimize_luts
  python run.py build    --spec designs/uart/spec.md --objective maximize_freq
  python run.py resume   --run logs/run_v4_.../
  python run.py bench    --tier 0
"""
import argparse
import json
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from autortl.config import IMPLEMENTATIONS, SPEC_CROSS_CHECK_POLICIES, VERIFICATION_POLICIES, RunConfig
from autortl.fsm import Orchestrator
from autortl.state import CheckpointLockedError


def main(argv=None):
    ap = argparse.ArgumentParser(prog="autortl")
    sub = ap.add_subparsers(dest="cmd", required=True)

    common = argparse.ArgumentParser(add_help=False, argument_default=argparse.SUPPRESS)
    common.add_argument("--target_part", "--target-part")
    common.add_argument("--target_freq_mhz", "--target-freq-mhz", type=float)
    common.add_argument("--objective",
                        choices=["minimize_luts", "minimize_ffs",
                                 "maximize_freq", "minimize_power"])
    common.add_argument("--iterations", type=int)
    common.add_argument("--best_of_n", "--best-of-n", type=int)
    common.add_argument("--vivado")
    common.add_argument("--xvlog")
    common.add_argument("--xelab")
    common.add_argument("--xsim")
    common.add_argument("--output-dir", "--work-dir", type=Path,
                        help="exact new run directory (benchmark: campaign output root)")
    common.add_argument("--max-llm-calls", type=int)
    common.add_argument("--max-vivado-minutes", type=float)
    common.add_argument("--max-wall-minutes", type=float)
    common.add_argument("--max-infra-retries", type=int)
    common.add_argument("--proposal-feedback", action=argparse.BooleanOptionalAction,
                        default=None,
                        help="enable experimental prior-proposal context for a new run (default: off; "
                             "bounded proposal journal audit is always retained)")
    common.add_argument("--model", help="model alias for every role (default: the backend's own default), "
                        "or backend.model such as openai.gpt-4o-mini to pick the backend too; "
                        "saved in config.json and part of the bench cohort")
    common.add_argument("--route", help="unsupported: routing is Codex-only")

    # A harness choice from a fixed list, never model text (chip_top_flow_for_soc_block).
    # Saved in config.json, part of the cohort and the fixed contract evidence.
    flow = argparse.ArgumentParser(add_help=False)
    flow.add_argument("--implementation", choices=list(IMPLEMENTATIONS), default="chip_top",
                      help="chip_top (default): every port on a package pin through an I/O buffer; "
                           "out_of_context: implement a block of a larger design without I/O buffers, "
                           "timing its internal clocked paths only")
    flow.add_argument("--synthesis-timeout-minutes", type=float, default=15.0,
                      help="limit for one synthesis/implementation call (default 15); the remaining "
                           "tool budget still caps it (fixed_synthesis_timeout_blocks_heavy_designs)")
    # Experiment-only ablation (benchmark arm B, ablation_policy_seam_absent); not offered to bench.
    flow.add_argument("--verification-policy", choices=list(VERIFICATION_POLICIES), default="full",
                      help="full (default): qualify every testbench by bug injection; "
                           "skip_generated_tb_mutations: experiment only, skip bug-injection qualification "
                           "of generated module testbenches (recorded; simulation still gates)")

    # Benchmark-only (grader_rejects_vendor_attribute): off unless a path is given.
    flow.add_argument("--grader-iverilog", default=None, metavar="PATH",
                      help="also compile design RTL with this Icarus Verilog executable and the "
                           "VerilogEval grader's flags at every RTL compile check; a rejection goes "
                           "to the bounded repair loop (default: off)")

    p_opt = sub.add_parser("optimize", parents=[common, flow])
    p_opt.add_argument("--design", required=True, type=Path)
    p_opt.add_argument("--tb", type=Path, default=None)
    p_opt.add_argument("--top", required=True)

    p_bld = sub.add_parser("build", parents=[common, flow])
    p_bld.add_argument("--spec", required=True, type=Path)
    p_bld.add_argument("--tb", type=Path, default=None,
                       help="independent integration testbench")
    p_bld.add_argument("--top", default="")
    p_bld.add_argument("--generate-golden", action="store_true",
                       help="generate and qualify a unit oracle even when an independent --tb is supplied")
    # planner_spec_error_shared_by_oracle_and_rtl; not offered to bench (supplied specs are law).
    p_bld.add_argument("--spec-cross-check", choices=list(SPEC_CROSS_CHECK_POLICIES), default="off",
                       help="off (default until measured): v1.0.0 behaviour, recorded; request_traces: check a "
                            "planner-written spec's golden model against traces an independent role call "
                            "writes from the prose request (one replan at most). A supplied JSON spec is "
                            "never cross-checked")

    p_res = sub.add_parser("resume", help="load config.json; no configuration overrides")
    p_res.add_argument("--run", required=True, type=Path)

    p_bch = sub.add_parser("bench", parents=[common])
    p_bch.add_argument("--tier", type=int, required=True)
    p_bch.add_argument("--entries", nargs="+", help="run only named entries; never holds the full tier")
    p_bch.add_argument("--resume", type=Path, default=None,
                       help="continue a no-verdict campaign folder in place; finished entries are not rerun")
    def positive(text):
        value = int(text)
        if value < 1:
            raise argparse.ArgumentTypeError("must be at least 1")
        return value
    p_bch.add_argument("--jobs", type=positive, default=1,
                       help="run up to this many entries at once, as separate processes (default 1); not part of the cohort")

    p_doc = sub.add_parser("doctor", help="check Python, Vivado and the model CLI; runs no design")
    for name in ("vivado", "xvlog", "xelab", "xsim"):
        p_doc.add_argument("--" + name, default=None)

    a = ap.parse_args(argv)
    if hasattr(a, "route"):
        ap.error("--route is unsupported; all roles use the configured Codex route")

    if a.cmd == "doctor":
        from autortl import doctor
        return doctor.main({name: getattr(a, name) for name in doctor.TOOLS}, Path(__file__).resolve().parent)

    if a.cmd == "resume":
        try:
            cfg = RunConfig.load(a.run.resolve() / "config.json")
        except (OSError, ValueError, TypeError) as exc:
            ap.error(f"cannot resume saved configuration: {exc}")
        orch = Orchestrator(cfg, run_dir=a.run.resolve())
    else:
        names = {"target_part": "target_part", "target_freq_mhz": "target_freq_mhz",
                 "objective": "objective", "iterations": "max_iterations",
                 "best_of_n": "best_of_n", "vivado": "vivado_bin", "xvlog": "xvlog_bin",
                 "xelab": "xelab_bin", "xsim": "xsim_bin", "max_llm_calls": "max_llm_calls",
                 "max_vivado_minutes": "max_vivado_minutes", "max_wall_minutes": "max_wall_minutes",
                 "max_infra_retries": "max_infra_retries",
                 "proposal_feedback": "proposal_feedback", "model": "model"}
        kw = {dest: getattr(a, source) for source, dest in names.items()
              if hasattr(a, source) and getattr(a, source) is not None}
        for key in ("max_iterations", "best_of_n", "target_freq_mhz"):
            if key in kw and (not math.isfinite(kw[key]) or kw[key] <= 0):
                ap.error(f"{key} must be positive")
        for key in ("max_llm_calls", "max_vivado_minutes", "max_wall_minutes", "max_infra_retries"):
            if key in kw and (not math.isfinite(kw[key]) or kw[key] < 0):
                ap.error(f"{key} cannot be negative")

    # Resolve the model before anything runs (mistyped_endpoint_routes_to_codex).
    from llm.client import check_model
    try:
        check_model(cfg.model if a.cmd == "resume" else kw.get("model"))
    except ValueError as exc:
        ap.error(str(exc))

    if a.cmd == "bench":
        from curriculum.runner import run_tier
        if hasattr(a, "output_dir"):
            kw["output_root"] = a.output_dir.resolve()
        if a.entries:
            kw["entries"] = a.entries
        if a.jobs != 1:
            kw["jobs"] = a.jobs
        if a.resume:
            kw["resume"] = a.resume
        return run_tier(a.tier, **kw)

    if a.cmd == "optimize":
        cfg = RunConfig(mode="optimize", top_module=a.top, design_path=a.design,
                        testbench_path=a.tb, implementation=a.implementation,
                        synthesis_timeout_minutes=a.synthesis_timeout_minutes,
                        verification_policy=a.verification_policy,
                        grader_iverilog=a.grader_iverilog, **kw)
        orch = Orchestrator(cfg, run_dir=a.output_dir.resolve() if hasattr(a, "output_dir") else None)
    elif a.cmd == "build":
        cfg = RunConfig(mode="build", spec_path=a.spec, testbench_path=a.tb,
                        top_module=a.top, generate_golden=a.generate_golden,
                        implementation=a.implementation,
                        synthesis_timeout_minutes=a.synthesis_timeout_minutes,
                        verification_policy=a.verification_policy,
                        grader_iverilog=a.grader_iverilog,
                        spec_cross_check=a.spec_cross_check, **kw)
        orch = Orchestrator(cfg, run_dir=a.output_dir.resolve() if hasattr(a, "output_dir") else None)

    try:
        summary = orch.run()
    except CheckpointLockedError as exc:
        # Infrastructure: the last checkpoint is intact and the run resumes.
        print(json.dumps({"status": "infra_blocked", "error": str(exc),
                          "run_dir": str(orch.state.run_dir)}, indent=2))
        return 3
    print(json.dumps({k: v for k, v in summary.items()
                      if k in ("status", "best_iteration", "timing_closed", "improvement_kind", "run_dir",
                               "target_capacity")}, indent=2))
    return 0 if summary.get("status") == "done" else 1


if __name__ == "__main__":
    sys.exit(main())
