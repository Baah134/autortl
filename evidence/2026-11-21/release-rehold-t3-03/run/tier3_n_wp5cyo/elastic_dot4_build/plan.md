# PLAN — iteration 3

## Current state assessment

Iteration 2 is the verified incumbent at 3 LUTs, 20 FFs, 5 DSP48E1s and 0 BRAM, with routed setup WNS of +0.134 ns and hold WHS of +0.147 ns. The generation seed uses `use_dsp` inference for the final sum and its register. The supplied evidence does not establish that the seed matches the routed incumbent or identify where the incumbent’s 20 FFs sit. Moving the final result register into the DSP48E1 is a concrete way to target the FF tie-break, with the DSP-to-output-pad path a timing risk under the fixed 10 ns chip-top constraints.

## Hypothesis

Explicitly packing the final 18-bit result into the add-only DSP48E1’s P register can beat the incumbent’s routed `(3, 20)` LUT/FF tuple by reducing slice FFs while meeting setup and hold.

## Instruction for generator

In `elastic_dot4_core`, replace the inferred `addend_ab` and `addend_c` addition and conditional `result` register with an explicit add-only DSP48E1 that sums the two zero-extended 17-bit partials through A:B and C, with `PREG=1`, all other DSP pipeline registers disabled, and `out_data` driven from P bits 17 through 0. Drive `CEP` with the existing `capture_result` condition and tie `RSTP` inactive so the P register captures only when the second slot advances with valid data. Preserve the first-stage arithmetic, both valid-slot updates, synchronous reset priority, exact ready/valid behavior, stall stability, full-rate replacement, the two-edge minimum retirement age, and the top’s `// @latency 2` annotation. Promote only after all fixed gates pass, including the frozen scoreboard’s standalone `TEST PASSED`, verified tool exits and `SYNTH_COMPLETE`, valid routed metrics with `timing_met=true` and nonnegative WNS and WHS, a strict improvement over `(3, 20)`, and evaluator `ACCEPT` with zero failures.