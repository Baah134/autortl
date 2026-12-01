# PLAN — iteration 3

## Current state assessment

Iteration 1 is the verified incumbent at 24 LUTs and 37 FFs, with routed setup WNS of +0.315 ns and hold WHS of +0.009 ns. The supplied generation seed already exposes the working registers as registered outputs. Iteration 2’s trial-remainder narrowing passed verification and timing but routed at 32 LUTs and 44 FFs, so iteration 3 targets sequencing logic. Promotion requires fewer than 24 LUTs or exactly 24 LUTs with fewer than 37 FFs, plus final evaluator ACCEPT, verified tool exits and receipt integrity, the frozen testbench’s standalone `TEST PASSED`, `SYNTH_COMPLETE`, and valid routed reports showing `timing_met=true` with nonnegative setup and hold slack under the fixed 10 ns chip-top constraints.

## Hypothesis

A countdown that encodes busy as nonzero and clears itself on the final decrement can simplify the counter and control logic enough to beat the incumbent’s routed LUT/FF pair without consuming DSP48 or BRAM resources.

## Instruction for generator

In the live `iterative_divider_core`, replace the separate `busy` register, `iteration` incrementer, and `LAST_ITERATION` comparison with an unsigned remaining-step counter sized to represent zero through `WIDTH` (`$clog2(WIDTH+1)` bits), using a nonzero count as the compute condition. Load `WIDTH` on acceptance, decrement on each compute edge, and assert the registered result-valid flag when the pre-edge count is one, so that edge writes the final registered payload and leaves the count at zero. Keep the seed’s full-width restoring datapath and working-register outputs, including the divide-by-zero result, and preserve synchronous reset priority, stall stability, reset-independent ready decode, and the retirement-edge acceptance bubble across `WIDTH=1..16`. Keep the live core and top interface, retain the top `// @latency 9`, and check the countdown endpoints against the frozen temporal reference, especially final availability at `k+WIDTH`, earliest retirement at `k+WIDTH+1`, and reset on the final compute edge.