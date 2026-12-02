# P3 tier 7 — first campaign (December 2, 2026)

One `run.py bench --tier 7` campaign on the four optimisation entries
(`curriculum/tier7/README.md`). **2 of 4 entries pass; the tier is not held**
(holding needs three consecutive qualifying campaigns; this is the first).
Per the v1.2 plan a shortfall is a valid P3 outcome when its cause is recorded;
both causes are below.

## Identity

- Runtime: `main` at `c0942aa7e`, detached worktree. Runtime and governance
  digests are in `summary.json` (`runtime_identity`); cohort
  `3a1dd2e7…be0ebe`.
- Model: `gpt-6-luna` (`--model`, every role), Codex CLI.
- Vivado 2025.2, out of context, xc7a35tcpg236-1.
- Budgets per entry (the gate's tier 1–6 values): 30 model calls, 40 Vivado
  minutes, 60 wall minutes, best-of-1, 1 infrastructure retry; iterations from
  each entry's `meta.yaml` (3, dot4 5).
- Command and full log: `console.txt`; the bench record: `results-record.json`.

## Results

| Entry | Pass criteria | First design | Best found | Verdict | Calls |
|---|---|---|---|---|---|
| `bin2bcd14_opt` | timing met, ≤ 80 LUT | 133 LUT | 43 LUT, WNS +6.125 ns (iteration 1) | PASS | 12 |
| `mac_dsp_opt` | timing met, ≤ 100 LUT | 313 LUT, 0 DSP | 0 LUT, 1 DSP, WNS +6.785 ns (iteration 1) | PASS | 10 |
| `delay512_opt` | timing met, ≤ 64 LUT | 256 LUT (SRL) | none better; first design kept | FAIL (max_luts exceeded) | 13 |
| `dot4_retime_opt` | timing met at 200 MHz | WNS −4.105 ns | none promoted; first design kept | FAIL (timing closure failed) | 25 |

Both passes match their known-better references (43 LUT; 0 LUT with 1 DSP).

## Causes of the two shortfalls

**`delay512_opt`: the BRAM rewrite lost its pointer initial value, and repair
undid the optimisation.**
- Iteration 1's generator wrote the right structure: a 512-entry circular
  buffer, read-first (`iter_001/`).
- Its 9-bit pointer had no initial value. The entry has no reset port, and the
  reference uses `reg [8:0] ptr = 9'd0`.
- Simulation read `xxxx` from edge 512 on (`iter_001/sim_log.txt`).
- The fix step then returned the original shift register (the repaired
  candidate, code hash `4f8ae7cd596fe8ce`). It passed simulation at 256 LUT and was rejected as no improvement.
- Iterations 2 and 3 tried other structures:
  - iteration 2, block memory plus a chain, which failed the same way;
  - iteration 3, 16 SRL chains.
- Each repaired candidate came back to the cached shift register (same code
  hash `4f8ae7cd596fe8ce`).
- The harness never told the generator that the X came from an uninitialised
  pointer, so no repair kept the buffer.

**`dot4_retime_opt`: measured timing progress was vetoed by the evaluator's
checklist.**
- Iterations 2 and 3 were verified (testbench passed) and improved setup WNS:
  −4.105 → −3.739 ns, then −0.591 ns.
- `autortl/objectives.py` classified both as `timing_progress`, which the
  contract allows to replace an infeasible incumbent.
- Promotion also requires the model evaluator to say ACCEPT with zero failed
  checks (`autortl/fsm.py`, `is_best`). In both evaluations it listed "Timing
  closure: FAIL" (`iter_002/evaluation.md`, `iter_003/evaluation.md`), so
  neither was promoted.
- Every later iteration restarted from the −4.105 ns first design.
- Iteration 4 changed cycle behaviour, and the testbench caught it (`cycle 9 y=0
  expected 4294967296`). Iteration 5 returned the first design.
- The −0.591 ns design (`iter_003/dot4_retime.v`) was one step from closure,
  and the loop discarded it.

## Follow-ups (not done here)

1. In the evaluator prompt or the promotion rule, do not let a "timing not
   closed" check veto a candidate that the deterministic comparison
   classifies as `timing_progress`. This needs a taxonomy entry first.
2. In repair, when simulation shows X on registered state in a design with
   no reset port, say so (initial value missing) instead of letting the fix
   step fall back to the first design.
3. Hold attempts 2 and 3 only after those fixes; the tier counts as held
   after three consecutive qualifying campaigns.
