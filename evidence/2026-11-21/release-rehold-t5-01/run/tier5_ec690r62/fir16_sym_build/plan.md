# PLAN — iteration 6

## Current state assessment

Iteration 2 remains the timing-feasible incumbent at 19 LUTs, 301 FFs, and +0.256 ns setup WNS. Iterations 3–5 passed verification and timing but tied its resource counts. Use the supplied generation seed for edits and the incumbent’s retained metrics for comparison. Promote only with evaluator ACCEPT, zero failed criteria, successful tool receipts, standalone `TEST PASSED` from the unchanged independent integration bench, `SYNTH_COMPLETE`, and valid routed reports showing `timing_met=true`, nonnegative setup and hold slack, and either fewer than 19 LUTs or 19 LUTs with fewer than 301 FFs. The fixed Vivado 2025.2 out-of-context flow on `xc7a35tcpg236-1` constrains internal paths at 6.667 ns. The TIMING-18 advisory reflects the unconstrained data ports in that flow.

## Hypothesis

A single DSP48E1 packed add with its output register enabled can replace the slot-5 saturation LUT bank and fabric result register, improving the routed resource tuple if the rounding-to-DSP path closes timing.

## Instruction for generator

In `fir16_sym_core`, retain the seed’s signed rounding and overflow predicates, but replace `saturated_low` and the slot-5 `result` assignment with a DSP48E1 add using fifteen adjacent two-bit fields, each holding one rounded payload bit in its low position. Add a repeated field value of 0 for negative saturation, 1 for an in-range result, or 2 for positive saturation, and extract each field’s high bit because every field sum is at most 3 and therefore cannot carry into its neighbor. Put `rounded[16]` in bit 30 with a zero addend at that position, use only the DSP’s output register, and drive its enable with `!rst && ready5 && v4` so it replaces the existing slot-5 payload register on the same edge. Preserve the top interface and `// @latency 5`, the five elastic slots, synchronous reset priority and accepted-sample history, and check both saturation rails, signed rounding ties, full-rate traffic, and stalled-output hold with the frozen integration bench.