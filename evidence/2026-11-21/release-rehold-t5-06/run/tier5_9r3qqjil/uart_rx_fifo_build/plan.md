# PLAN — iteration 2

## Current state assessment

Iteration 1 is the verified incumbent at 56 LUTs and 58 FFs, with routed setup WNS of +0.015 ns and hold WHS of +0.094 ns. Its registered FIFO head recovered timing from the baseline’s read-pointer-to-output path through distributed RAM, so iteration 2 should preserve that direct register-to-output path. The incumbent metrics serve as the comparison point, while the supplied generation seed defines the edit. The top’s numeric latency is unknown, so leave it unannotated and preserve every observable cycle. Promotion requires all static, tool receipt, frozen independent simulation, and routed metric integrity gates, including standalone `TEST PASSED` and `SYNTH_COMPLETE`, plus `timing_met=true`, nonnegative routed WNS and WHS under the same 10 ns chip-top constraints, and evaluator ACCEPT with zero failures. The candidate must use fewer than 56 LUTs or tie at 56 LUTs with fewer than 58 FFs.

## Hypothesis

Replacing the FIFO occupancy counter’s separate increment and decrement expressions with shared per-bit toggle logic can reduce routed LUT use at the default depth while preserving both timing gates and requiring no additional FFs, DSP48s, or BRAM.

## Instruction for generator

In the seed’s `rx_fifo`, replace the `case ({push, pop})` occupancy update with an `ADDR_BITS+1`-bit toggle counter driven by shared push-only and pop-only enables derived from the existing accepted operations. Toggle bit zero on either exclusive operation, and toggle each higher bit when the operation is push-only and all lower bits are ones, or pop-only and all lower bits are zeros. Preserve synchronous reset priority and check transitions at empty, one entry, and full for `ADDR_BITS` 1 through 4, including occupancy hold on simultaneous push and pop. Keep the protected head register directly driving `out_data` and preserve zero when empty, first-word transfer age, stall behavior, full replacement ordering, and overflow pulse timing.