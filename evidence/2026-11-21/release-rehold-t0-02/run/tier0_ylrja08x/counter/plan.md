# PLAN — iteration 1

## Current state assessment

The verified incumbent passed the frozen independent cycle-reference testbench and routed at 55 LUTs, 37 FFs, zero DSP48s and zero BRAMs in Vivado 2025.2 on `xc7a35tcpg236-1`, with `clk` at 10 ns and the fixed chip-top I/O constraints. Full routed setup WNS is +0.494 ns and hold WHS is +0.113 ns. Register-to-register WNS is +1.672 ns on the reported `count[7]` to `count[31]` path. Top annotation latency is unknown, so the top stays unannotated and its registered cycle behavior governs equivalence. With no prior trials, promote iteration 1 only after final evaluator ACCEPT with zero failed criteria, all deterministic verification and receipt gates, valid retained routed reports, `timing_met=true`, nonnegative full WNS and WHS, and either fewer than 55 LUTs or exactly 55 LUTs with fewer than 37 FFs.

## Hypothesis

Removing the explicit wrap-to-zero selection from the count datapath should let Vivado map the modulo increment to the 7-series CARRY4 chain with less LUT logic and lower terminal-count fanout, yielding fewer than 55 routed LUTs with the existing output registers and nonnegative setup and hold slack.

## Instruction for generator

In `counter`’s enabled increment branch, replace the all-ones-controlled choice between zero and `count_next` with a single `WIDTH`-bit modulo increment into `count`, and retain the procedural all-ones test solely for `overflow` so its existing branch semantics are preserved. Preserve the exact interface and parameters, synchronous active-high reset priority over load over enable, reset values, registered outputs, disabled hold of `count` and `overflow`, and overflow clearing on load or an enabled non-wrap edge. Keep the four registered flag expressions and their parameter sizing and signedness intact, sampling pre-edge `count` on every non-reset edge, including load and disabled edges. Use the frozen testbench unchanged and check the transformation independently with the modulo identity across supported widths, including width one, full-width wrap, and high-bit loads, plus cycle checks for reset/load/enable collisions, wrap followed by a stall, and threshold boundaries.