# PLAN — iteration 1

## Current state assessment

The retained baseline passes the frozen independent cycle-reference testbench and closes timing on the xc7a35tcpg236-1 with Vivado 2025.2, a 10 ns `clk`, and fixed chip-top I/O constraints. It uses 55 LUTs, 37 FFs, no DSPs or BRAM, and has +0.494 ns setup WNS and +0.113 ns hold WHS. Numeric top latency is unknown, so keep `counter` unannotated and preserve its registered cycle behavior. Promotion requires evaluator ACCEPT with zero failed criteria, passing static and interface checks, successful tool exits, the exact standalone `TEST PASSED` verdict with no failure verdict or tool error, `SYNTH_COMPLETE`, and valid retained receipts and routed reports. Under the same constraints, require `timing_met=true`, nonnegative setup and hold slack, and either fewer than 55 LUTs or 55 LUTs with fewer than 37 FFs.

## Hypothesis

Removing the all-ones override from the count data path should let Vivado map the width-limited increment onto the 7-series CARRY4 chain with less wrap-selection logic, targeting fewer routed LUTs with the same 37 FFs.

## Instruction for generator

In the enabled increment branch, replace the all-ones conditional assignments to `count` with a single `WIDTH`-bit modular increment, which already wraps an all-ones count to zero. Keep the existing procedural all-ones decision for `overflow` and preserve synchronous reset over load over enable, including load clearing overflow and disabled cycles holding both count and overflow. Keep all four flag registers sampling the pre-edge count on each non-reset edge, including load and disabled edges, and leave the interface, parameter semantics, and threshold expressions intact. Use the frozen testbench unchanged and independently check wrap at `WIDTH=1` and the default width, overflow hold and clear, simultaneous controls, and high-bit loads, retaining any failing traces.