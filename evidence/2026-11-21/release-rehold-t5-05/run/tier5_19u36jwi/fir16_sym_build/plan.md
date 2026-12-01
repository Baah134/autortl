# PLAN — iteration 7
## Current state assessment

Iteration 6 is the verified timing-feasible incumbent at 17 LUTs, 245 FFs, 10 DSP48E1s, and zero BRAM, with routed setup WNS of +0.333 ns and hold WHS of +0.153 ns. The generation seed contains the narrowed slot-3 partial sums and the slot-5 saturation mux bank. Its routed mapping and slack remain unverified. The TIMING-18 advisory reflects unconstrained data ports in the fixed out-of-context flow, whose timing gates cover internal clocked paths. Promotion requires fewer than 17 routed LUTs or 17 LUTs with fewer than 245 FFs, plus verified tool exits and logs, the frozen independent checker’s standalone `TEST PASSED`, the qualified mutant ladder, `SYNTH_COMPLETE`, valid routed metric evidence, `timing_met=true`, nonnegative setup and hold slack, and evaluator ACCEPT with zero failed criteria.

## Hypothesis

Moving the slot-5 saturation mux bank into two cascaded DSP48E1 logic ALUs should reduce routed LUTs below 17 at a cost of up to two DSP48E1s, with the accumulator-to-output-register path as the main setup risk.

## Instruction for generator

In `fir16_sym_core`, replace `result_low` and the slot-5 `result` register with a DSP48E1 logic cascade: the first ALU ANDs the 16-bit rounded payload with a mask that always passes the sign bit and passes bits 14:0 only when `rounded[16]` equals `rounded[15]`. Feed its unregistered `PCOUT` into the second ALU, which ORs in ones on bits 14:0 only for positive overflow and captures the final 16-bit result in its `PREG` under the existing `!rst && ready5 && valid[3]` enable. Preserve the signed accumulator slice, exact rounding and both saturation rails, accepted-sample history, all five elastic slots, synchronous reset priority, off-edge reset behavior, and registered output hold, including the five-cycle minimum transfer age and top `// @latency 5`. Check the routed cascade and its overflow-control fanout under the fixed 6.667 ns `clk` constraint.