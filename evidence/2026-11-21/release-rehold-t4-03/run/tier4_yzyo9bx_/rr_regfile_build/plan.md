# PLAN — iteration 2
## Current state assessment

Iteration 1 is the verified incumbent at 46 LUTs, 34 FFs, +0.195 ns routed WNS, and +0.121 ns routed WHS. Use these counts as the promotion baseline and the supplied generation seed as the edit target. The seed already contains the distributed RAM and per-entry validity pattern accepted in iteration 1. Top numeric latency is unknown, so leave `rr_regfile` unannotated and preserve its exact observable cycles. Promote only with verified tool exits, the frozen independent integration testbench’s standalone `TEST PASSED`, `SYNTH_COMPLETE`, valid retained routed metrics, `timing_met=true`, nonnegative setup and hold slack, and evaluator `ACCEPT` with zero failed criteria. Under the fixed 10 ns chip-top constraints, the candidate must use fewer than 46 LUTs or tie at 46 with fewer than 34 FFs.

## Hypothesis

Expressing each winner bit directly as a function of the four request bits and two `last` bits should let Vivado map the arbiter decision to four 7-series LUT6s and reduce routed LUT usage while preserving setup and hold closure.

## Instruction for generator

In `rr_arbiter4`, replace the `priority_mask` → `masked_req` → `candidates` → `winner` network with four fully specified six-input winner functions, each asserted exactly when its requester is first in the cyclic scan after `last`. Cross-check all 64 pointer/request combinations against the cyclic scan, including idle, lone requests, and wraparound. Keep the existing winner-driven write muxes and registers, the idle pointer hold, and the synchronous reset priority that restores requester 0 and clears the pending write. Keep the seed’s distributed RAM and validity logic so a grant at edge N queues a write for edge N+1, a same-address read at N+1 returns the old word, and reset cancels the pending write and clears the logical file and registered outputs.