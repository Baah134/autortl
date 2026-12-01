# PLAN — iteration 3

## Current state assessment

Iteration 1 is the verified incumbent at 3 LUTs, 20 FFs, 5 DSP48s and no BRAM, with routed setup WNS of +0.134 ns and hold WHS of +0.119 ns. Iteration 2’s add-only DSP48E1 passed verification and timing but tied the incumbent at (3 LUTs, 20 FFs). The generation seed shows an inferred pair-sum datapath and a conditional result register. Its routed utilization is unconfirmed, so iteration 3 must demonstrate a strict gain against iteration 1 using retained routed evidence.

## Hypothesis

Explicitly packing the four ready and capture functions into two Artix-7 `LUT6_2` sites alongside the five-DSP datapath can reduce routed LUT use from three to two while preserving both elastic stages.

## Instruction for generator

In `elastic_dot4_core`, replace the separate ready and capture expressions with two `LUT6_2` instances, using one for `stage2_ready` and `in_ready` and the other for the existing `stage1_capture` and a stage-two capture enable equal to `!rst && stage2_ready && v1`. Drive `I5` high on both instances so `O5` and `O6` implement independent functions of the common lower inputs, and derive the capture outputs directly from `v1`, `v2`, `out_ready`, `rst` and `in_valid` to avoid a second LUT level on the datapath enables. Keep the seed’s DSP pair-sum mapping and use the iteration-2 add-only DSP48E1 with its P register as the existing result stage, driven by the packed stage-two enable, while preserving the unsigned 17-bit pair sums, 18-bit result, synchronous reset priority, two-slot handshake and top `// @latency 2`. Promote only with evaluator ACCEPT, all frozen integration and receipt checks passing, and valid routed reports showing `timing_met=true`, nonnegative WNS and WHS, and a tuple strictly below `(3, 20)` under the fixed 10 ns chip-top constraints.