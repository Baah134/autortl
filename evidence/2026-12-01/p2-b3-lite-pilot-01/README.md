# P2 B3-lite pilot: does the optimiser beat one call? (unregistered)

**Status: unregistered pilot. The numbers are descriptive and make no
registered claim.** It ran to decide whether to freeze a slim B3 registration
(ROADMAP v1.2, P2).

## Identity

- Runtime: commit `e22023b70`. The runtime digest and how it was computed are
  in `runtime-identity.txt`.
- Dataset: VerilogEval spec-to-RTL, commit `c498220d0a52248f8e3fdffe279075215bde2da6`.
- Model: Codex CLI through `llm/routing.yaml`, the same for both arms.
- Vivado v2025.2, out of context on xc7a35tcpg236-1 at 10.0 ns.

## Protocol

- **Tasks:** the 8 candidates chosen in `evidence/2026-11-21/b3-candidates-01`.
- **Trials:** one per arm.
- **Arm A, `single_call`:** one model call, with no verification.
- **Arm C-opt, `full`:** the harness with `--iterations 3 --best-of-n 2 --objective minimize_luts`.
  - Its manifest cell carries these settings; see `benchmark_registration.json`.
  - Budget: 32 calls, 7,200 tool-seconds and 10,800 wall-seconds per cell.
- **Grading:** upstream VerilogEval tests (`benchmark.report grade`).
- **Measurement:** every functionally passing design (`benchmark.ppa measure`).
- **Report:** `benchmark.ppa_report render`.
- **Comparison:** only tasks correct in both arms are compared.

## Results

- **Correctness:** all 14 finished cells pass the upstream tests: A 8/8, C-opt 6/6.
- **Lost cells:** 2 C-opt cells, Prob055 and Prob097, ended `model_blocked`.
  - At the time, Codex generator calls were exceeding the 180 s client
    timeout.
  - They are infrastructure losses, are excluded, and were not rerun.
- **Area:** LUT ratio C-opt/A, geometric mean of (LUT+1), is **0.741** (95% CI
  0.588 to 0.917) over 6 tasks.
  - Smaller in 4 tasks, equal in 2, larger in none.
- **FF ratio** (descriptive): 0.895 (95% CI 0.718 to 1.000).
- **Timing:** every measured design closes timing at 10 ns.
  - The WNS difference is −1.06 ns (95% CI −2.60 to +0.10), descriptive.
  - The objective was area, not timing.
- **Cost:** C-opt used 103 model calls and 3.3 hours over 6 completed cells
  plus 2 blocked ones. Each completed cell took 15–16 calls and 19–42
  minutes. A used 1 call and about 10 s per task.

| Task | A LUT/FF/WNS (ns) | C-opt LUT/FF/WNS (ns) |
|---|---|---|
| Prob018_mux256to1 | 68 / 0 / 5.906 | 67 / 0 / 1.382 |
| Prob043_vector5 | 20 / 0 / 7.905 | 10 / 0 / 7.905 |
| Prob055_conditional | 36 / 0 / 2.867 | blocked |
| Prob097_mux9to1v | 49 / 0 / 6.513 | blocked |
| Prob108_rule90 | 510 / 512 / 8.147 | 510 / 512 / 8.147 |
| Prob115_shift18 | 97 / 64 / 6.838 | 97 / 64 / 6.614 |
| Prob144_conwaylife | 1246 / 256 / 5.035 | 752 / 256 / 3.012 |
| Prob153_gshare | 477 / 263 / 3.104 | 253 / 135 / 3.522 |

The full report, with its bootstrap settings and disclosures, is in
`ppa-report.md`. Per-cell measurements are in `ppa/`, and the functional
report is in `report.md`.

## Reading

- **The area difference is clear:** the interval excludes 1, and no task got
  larger.
- **Where it comes from:** the gains are on the larger designs.
  - conwaylife: −40 % LUTs.
  - gshare: −47 % LUTs, with FFs halved.
  - vector5 is tiny (20 → 10 LUTs).
  - The two equal tasks were already minimal or register-bound.
- **By the plan's rule, this means:** freeze a slim registration (about 12
  tasks × 2 trials) rather than publish a negative result.

## Limits

- **Only 6 paired tasks** (the registered minimum is 10), one trial and one
  model: the result is descriptive only.
- **Timing coverage:** out-of-context timing covers internal clocked paths
  only, on one part at one period.
- **Correctness:** checked by the upstream tests' 100 samples per task, with
  no formal equivalence check against the reference.
- **The lost cells** came from model latency on the day, not from the
  harness's own checks.
