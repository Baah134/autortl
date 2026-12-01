# PLAN — iteration 3

## Current state assessment

Iteration 1 is the verified incumbent at 23 LUTs and 37 FFs, with routed setup WNS of +0.315 ns and hold WHS of +0.009 ns. Iteration 2 closed timing at 23 LUTs and 38 FFs and was rejected on area. Use the supplied generation seed for the edit and iteration 1’s routed result for comparison. On the fixed Vivado 2025.2 chip-top flow for `xc7a35tcpg236-1`, with a 10 ns `clk` and zero I/O delays, promote only a candidate that uses fewer than 23 LUTs or ties at 23 with fewer than 37 FFs. Promotion requires static interface and latency checks, the unchanged independent arithmetic and temporal testbench and qualified-mutant checks, successful tool exits, the standalone `TEST PASSED` verdict, `SYNTH_COMPLETE`, consistent retained routed metrics, `timing_met=true`, nonnegative setup and hold slack, and final evaluator ACCEPT with zero failures.

## Hypothesis

A minimum-width down-counter that decrements on every compute edge can remove terminal-count qualification from the counter enable, saving at least one routed LUT while retaining the seed’s carry-chain datapath and meeting setup and hold timing.

## Instruction for generator

In `iterative_divider_core`, replace the seed’s zero-loaded `iteration` up-counter, conditional increment, and `LAST_ITERATION` comparison with an unsigned down-counter of `max(1, ceil(log2(WIDTH)))` bits, cleared by synchronous reset and loaded with `WIDTH - 1` only on accepted input. Decrement on every busy edge, including the terminal edge, and use the pre-edge zero test only to finish computation and assert `result_valid`, so the terminal wrap is ignored and the next capture reloads the counter. Preserve the seed’s restoring datapath and registered payloads, including high-bit arithmetic and divide-by-zero behavior across `WIDTH=1..16`, along with reset priority, stall stability, result availability at age `WIDTH`, earliest retirement at age `WIDTH+1`, and the retirement-edge input bubble. Keep `iterative_divider_core` testbench-compatible and unconditionally instantiated by the fixed top, with the top’s `// @latency 9` annotation.