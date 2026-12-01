# PLAN — iteration 1

## Current state assessment

The verified incumbent passes the frozen independent-reference testbench and closes timing in Vivado 2025.2 on `xc7a35tcpg236-1` with a 10 ns `clk` and fixed chip-top I/O constraints. It uses 55 LUTs, 37 FFs, zero DSP48s and zero BRAMs, with routed setup WNS of +0.494 ns and hold WHS of +0.113 ns. The seed explicitly selects zero on an enabled all-ones count even though the width-limited increment already wraps to zero. Numeric top latency is unknown and requires no annotation. Promote only with all deterministic gates passing, including static/interface checks, successful `xvlog`, `xelab`, and `xsim -runall` exits, an exact standalone `TEST PASSED` with no failure verdict, tool error, or timeout, successful Vivado exit with `SYNTH_COMPLETE`, valid routed reports and receipts, `timing_met=true`, nonnegative setup and hold slack, and final evaluator ACCEPT with zero failures. Under matching constraints, the candidate must use fewer than 55 LUTs or use 55 LUTs and fewer than 37 FFs.

## Hypothesis

Removing the explicit wrap-to-zero selection from the count datapath can reduce routed LUT use by removing the terminal-count signal from the count-data muxing while retaining the inferred 7-series CARRY4 incrementer and existing output registers.

## Instruction for generator

In the enabled branch of `counter`, replace the `count_next` temporary and all-ones-dependent count assignment with one width-limited increment into the existing `count` register, and retain the all-ones conditional solely for the registered `overflow` update. Preserve synchronous active-high reset, reset-over-load-over-enable priority, full-width loads, and the disabled hold of `count` and `overflow`. Keep all four status flags registered with their original reset values and comparisons, sampling pre-edge `count` on every non-reset edge, including load and disabled edges. Check the wrap identity for every supported `WIDTH`, including 1, and use the unchanged independent-reference bench to check high-bit loads, threshold boundaries, wrap, overflow hold and clear, and simultaneous reset, load, and enable.