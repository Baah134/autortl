# PLAN — iteration 2
## Current state assessment

Iteration 1 is the verified best at 38 LUTs and 34 FFs, with routed setup WNS of +0.192 ns and hold WHS of +0.134 ns. The generation seed contains the distributed-RAM register file and an arbiter that computes a binary winner, decodes it into a grant, and selects the write payload. Target the arbiter for this trial and use the routed incumbent as the comparison point. Promotion requires evaluator ACCEPT with zero failed criteria, verified tool exits and `SYNTH_COMPLETE`, the frozen independent checker’s standalone `TEST PASSED` verdict, and valid routed evidence under the fixed 10 ns chip-top constraints showing `timing_met=true`, nonnegative WNS and WHS, and fewer than 38 LUTs or exactly 38 LUTs with fewer than 34 FFs.

## Hypothesis

Computing each grant bit directly as a six-input function of `last` and `req` can eliminate the binary-winner-to-grant decode and reduce routed LUT use while preserving setup and hold closure.

## Instruction for generator

Replace the `case (last)` priority chain and `1 << winner` grant decode in `rr_arbiter4` with four parallel grant equations, each true only when its requester is asserted and all requesters earlier in the cyclic order after `last` are clear. Drive `grant_reg` from those equations and encode the selected requester into two bits for the existing address/data mux and `last` update, preserving idle pointer hold, zero idle outputs, and reset priority with `last` returning to 3. Retain the distributed RAM, validity mask and existing register edges so a request selected at edge N writes at edge N+1 unless reset blocks it, and a same-edge read still captures the old logical value. Keep the `rr_regfile` interface and unannotated top, and cross-check all 64 pointer/request combinations against the cyclic scan, including idle and wraparound.