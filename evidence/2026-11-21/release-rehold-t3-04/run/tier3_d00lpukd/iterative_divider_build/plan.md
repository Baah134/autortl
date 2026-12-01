# PLAN — iteration 3

## Current state assessment

Iteration 2 is the verified incumbent at 26 LUTs and 37 FFs, with routed setup WNS of +0.193 ns and hold WHS of +0.132 ns. The generation seed contains both prior changes, shared work/result registers and a width-sized countdown, and still forms a `WIDTH+2`-bit trial difference. Compare the candidate against the incumbent using retained routed reports and verified tool receipts under the fixed Vivado 2025.2 chip-top flow, `xc7a35tcpg236-1`, 10 ns `clk`, and zero I/O delays. Promote only with evaluator ACCEPT and zero failures, passing static and latency checks, successful `xvlog`, `xelab`, and `xsim -runall` with the unchanged independent testbench and standalone `TEST PASSED`, successful Vivado execution with `SYNTH_COMPLETE`, valid routed metrics, `timing_met=true`, nonnegative WNS and WHS, and fewer than 26 LUTs or 26 LUTs with fewer than 37 FFs.

## Hypothesis

Removing the provably zero high trial bit from the restoring subtraction can shorten the 7-series carry path enough to save at least one routed LUT without adding registers, DSP48s, or BRAM or losing setup or hold closure.

## Instruction for generator

In `iterative_divider_core`, use the low `WIDTH` bits of `trial_remainder` and `divisor_reg` as unsigned operands, zero-extend both to `WIDTH+1` for `trial_difference`, and derive `quotient_bit` from the inverse of the new borrow bit at index `WIDTH` while retaining the existing low-bit remainder selection. Justify the narrowing for `WIDTH=1..16` by showing that the trial on compute step `j` is bounded by the first `j` captured dividend bits interpreted as an unsigned prefix, so it fits in `WIDTH` bits even on the final step and for a zero divisor. Keep the live core and top interfaces, top `// @latency 9`, synchronous reset priority, and registered work/result storage, with capture at edge `k`, first valid after `k+WIDTH`, earliest retirement at `k+WIDTH+1`, stable stalled payload, and the retirement-edge acceptance bubble. Review borrow polarity, unsigned high-bit operands, equality, and divide-by-zero against the frozen arithmetic and temporal checks, and preserve failure evidence if any gate fails.