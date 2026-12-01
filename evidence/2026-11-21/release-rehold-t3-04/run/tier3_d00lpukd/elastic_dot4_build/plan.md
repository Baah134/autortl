# PLAN — iteration 3

## Current state assessment

Iteration 1 is the timing-feasible incumbent at 52 LUTs, 54 FFs, four DSP48E1s and zero BRAM, with routed setup WNS of +0.165 ns and hold WHS of +0.208 ns. Iteration 2 tied its LUT and FF counts and failed setup at −0.017 ns on `v2` to `in_ready`, already a single LUT followed by an output buffer. The supplied generation seed has fabric pair adders and a fabric final adder, and its routed metrics are unverified. Immediate backpressure requires `in_ready` to follow `out_ready` between edges when both slots are occupied.

## Hypothesis

Fusing each stage-1 pair sum into a two-DSP48E1 `PCOUT`/`PCIN` cascade should remove the two 17-bit fabric adders and their 34 slice FFs while retaining four DSPs, with the unregistered pad-to-DSP cascade as the main setup risk.

## Instruction for generator

In `elastic_dot4_core`, replace `product0` through `product3` and the fabric `partial01` and `partial23` add-and-register paths with two DSP48E1 cascades for pairs 0–1 and 2–3, each using an unregistered first multiplier feeding `PCIN` of a second DSP that adds its own product and captures the full 17-bit pair sum in `PREG`. Zero-extend all unsigned operands at the DSP inputs, disable intermediate DSP pipeline registers, and enable each `PREG` only on a non-reset input handshake so it captures on the original stage-1 edge. Retain the seed’s 18-bit fabric result register, valid-state transitions, synchronous reset priority, immediate combinational ready path, and top `// @latency 2` annotation so stalls and simultaneous retire/advance/replace preserve their exact cycles. Confirm both cascades and `PREG`s in the mapped design, then promote only with the frozen independent simulation’s standalone `TEST PASSED`, all static, tool receipt, `SYNTH_COMPLETE`, and routed metric integrity gates, `timing_met=true` with nonnegative full WNS and WHS under the fixed flow, a routed `(LUTs, FFs)` pair strictly below `(52, 54)`, and evaluator `ACCEPT` with zero failed criteria.