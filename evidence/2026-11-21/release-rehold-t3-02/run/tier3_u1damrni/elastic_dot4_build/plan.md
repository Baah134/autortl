# PLAN — iteration 3

## Current state assessment

Iteration 2 is the verified incumbent at 3 LUTs, 20 FFs, 5 DSP48s and zero BRAM, with routed setup WNS of +0.134 ns and hold WHS of +0.156 ns. The generation seed already requests DSP mapping for the four products and `final_sum`, and describes an explicit 18-bit `result` register. The available evidence does not establish the seed’s physical register mapping. With only three LUTs in the incumbent, the most direct opportunity is to reduce slice FFs while holding the LUT count, subject to full chip-top timing at 10 ns with the prescribed zero I/O delays.

## Hypothesis

Implementing the final add and its existing output register in one DSP48E1 with `PREG=1` should reduce routed slice FFs from 20 to 2 while holding the LUT count at 3, provided the DSP-to-pad paths and the register enable path close timing.

## Instruction for generator

In `elastic_dot4_core`, replace the DSP-attributed `final_sum` wire and fabric `result` register pattern with one explicitly instantiated DSP48E1 that adds the zero-extended `partial01` on concatenated A:B to the zero-extended `partial23` on C, using static add controls, `PREG=1`, and bypassed input and control registers. Drive `out_data` from the low 18 bits of registered P, enable P only when reset is inactive and stage 2 can advance with old `v1` asserted, and tie the DSP’s P reset inactive to preserve the seed’s payload hold. Keep the four unsigned 16-bit products, both 17-bit partial sums and their capture enables, both valid bits and their synchronous reset priority, the ready equations, and the top interface and `// @latency 2`, preserving stall stability, simultaneous retire/advance/replace, and minimum retirement age two. Use the frozen integration scoreboard to check unsigned extrema and carries through 260100, exact availability, stalls, replacements and resets, then retain the candidate only with verified process receipts, `TEST PASSED`, `SYNTH_COMPLETE`, valid routed metrics, `timing_met=true`, nonnegative full WNS and WHS, and evaluator ACCEPT with zero failed criteria and a strict lexicographic improvement over `(3 LUTs, 20 FFs)`.