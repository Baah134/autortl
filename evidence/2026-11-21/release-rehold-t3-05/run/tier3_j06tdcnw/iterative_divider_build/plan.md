# PLAN — iteration 3

## Current state assessment

Iteration 2 is the verified incumbent at 27 LUTs, 38 FFs, +0.315 ns setup WNS and +0.166 ns hold WHS. The supplied seed already contains the narrowed restoring datapath, and the incumbent counts are the promotion benchmark. Iteration 1’s merged busy/count state used 30 LUTs and 38 FFs despite closing timing. Promote iteration 3 only with fewer than 27 routed LUTs or with 27 LUTs and fewer than 38 FFs, after all static, independent-reference, frozen-testbench, tool-exit, receipt, and routed metric integrity gates pass and full chip-top timing reports confirm `timing_met=true` with nonnegative setup and hold slack under the fixed 10 ns `clk` and zero I/O delays.

## Hypothesis

Sizing the existing `WIDTH−1` countdown to its reachable range should remove one counter FF at `WIDTH=8` and may simplify the decrement and terminal decode enough to reduce routed LUT use.

## Instruction for generator

In the supplied `iterative_divider_core`, replace the fixed four-bit `FIRST_ITERATION` and `iterations_left_minus_one` with an unsigned width of `max(1, ceil(log2(WIDTH)))`, and use that width for the preload, reset, zero comparison and decrement. Retain separate `busy` and `result_valid` registers, preload `WIDTH−1` on capture, and publish the registered result on the compute edge that sees zero, including the first compute edge at `WIDTH=1` and the sixteenth at `WIDTH=16`. Keep the narrowed restoring datapath, divide-by-zero behavior, synchronous reset priority, stall hold and retirement-edge bubble so that a request accepted at edge `k` produces a valid result after edge `k+WIDTH` with earliest transfer at `k+WIDTH+1`. Keep the fixed `iterative_divider` interface, its unconditional live core instance at `WIDTH=8`, and its top-level `// @latency 9` annotation.