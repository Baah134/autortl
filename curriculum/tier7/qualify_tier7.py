"""Qualify a tier7 (optimisation) entry's testbench against both designs and the mutants.

A tier7 entry is an optimize-mode entry: a working first design (meta.yaml
``design``) that the harness must improve, and a known-better design in
qualification/reference.v that shows the improvement exists. Qualification
needs three things, judged exactly as tier4 judges them (this file reuses
curriculum/tier4/qualify_tier4.py's simulate and judge):

- the testbench PASSES the entry's design (control);
- it PASSES qualification/reference.v (control: the testbench does not depend
  on the first design's structure, so a correct rewrite can pass it);
- it FAILS every mutant in qualification/mutants.json with a raw assertion (a
  line starting ``FAIL`` plus a ``TEST FAILED`` verdict). Mutants are
  single-site faults in the entry's design. A watchdog, a missing verdict or a
  compile error is not a detection.

    python curriculum/tier7/qualify_tier7.py <entry-dir> <out-dir> [--vivado BIN]

Importing this file launches no tools.
"""
import argparse
import hashlib
import importlib.util
import json
from pathlib import Path
import sys

_SOURCE = Path(__file__).resolve().parents[1] / "tier4" / "qualify_tier4.py"
_LOADER = importlib.util.spec_from_file_location("qualify_tier4", _SOURCE)
_SHARED = importlib.util.module_from_spec(_LOADER)
_LOADER.loader.exec_module(_SHARED)

DEFAULT_VIVADO = _SHARED.DEFAULT_VIVADO
judge = _SHARED.judge
simulate = _SHARED.simulate


def load_entry(entry):
    """Return the testbench path, its top module and every case (two controls, then mutants)."""
    entry = Path(entry).resolve()
    meta = (entry / "meta.yaml").read_text(encoding="utf-8")
    top = _SHARED._meta_value(meta, "top")
    tb = entry / _SHARED._meta_value(meta, "tb")
    design = (entry / _SHARED._meta_value(meta, "design")).read_text(encoding="utf-8")
    reference = (entry / "qualification" / "reference.v").read_text(encoding="utf-8")
    mutants = json.loads((entry / "qualification" / "mutants.json").read_text(encoding="utf-8"))
    cases = [{"name": "design", "why": "control: the first design", "source": design, "expect_pass": True},
             {"name": "reference", "why": "control: the known-better design", "source": reference,
              "expect_pass": True}]
    for mutant in mutants:
        count = design.count(mutant["find"])
        if count != 1:
            raise ValueError(f"mutant {mutant['name']}: find text occurs {count} times")
        cases.append({"name": mutant["name"], "why": mutant["why"], "expect_pass": False,
                      "source": design.replace(mutant["find"], mutant["replace"], 1)})
    if len({case["source"] for case in cases}) != len(cases):
        raise ValueError("duplicate case sources")
    return tb, top + "_tb", cases


def main(argv=None):
    parser = argparse.ArgumentParser()
    parser.add_argument("entry", type=Path)
    parser.add_argument("out", type=Path)
    parser.add_argument("--vivado", type=Path, default=DEFAULT_VIVADO)
    args = parser.parse_args(argv)
    args.out = args.out.resolve()  # the simulator runs inside each case folder
    if args.out.exists() and any(args.out.iterdir()):
        raise SystemExit(f"{args.out} must be new or empty")
    tb, top, cases = load_entry(args.entry)
    results = {"entry": Path(args.entry).name, "top": top,
               "testbench_sha256": hashlib.sha256(tb.read_bytes()).hexdigest(), "runs": []}
    ok = True
    for case in cases:
        work = args.out / case["name"]
        src = work / "src" / "design.v"
        src.parent.mkdir(parents=True)
        src.write_text(case["source"], encoding="utf-8", newline="\n")
        verdict, passed, detected = simulate(src, tb, top, work / "sim", args.vivado)
        good = passed if case["expect_pass"] else detected
        ok &= good
        results["runs"].append({"case": case["name"], "why": case["why"], "expect_pass": case["expect_pass"],
                                "verdict": verdict, "assertion_detected": detected, "as_required": good,
                                "source_sha256": hashlib.sha256(src.read_bytes()).hexdigest()})
        print(f"{case['name']:30} {'ok ' if good else 'BAD'} {verdict}", flush=True)
    results["qualified"] = ok
    (args.out / "qualification.json").write_text(json.dumps(results, indent=2) + "\n",
                                                 encoding="utf-8", newline="\n")
    print("QUALIFIED" if ok else "NOT QUALIFIED")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
