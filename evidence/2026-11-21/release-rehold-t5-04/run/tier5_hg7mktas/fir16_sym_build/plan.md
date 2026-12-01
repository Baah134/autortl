# PLAN — iteration 6

## Current state assessment

Iteration 5 is the verified incumbent at 16 LUTs, 269 FFs, 10 DSP48s and zero BRAM, with +0.425 ns setup WNS and +0.159 ns hold WHS. The generation seed expresses ready and payload enables as Boolean equations, and its routed counts and packing are unverified. Iterations 3 and 4 changed saturation without improving the objective, and iteration 5 targeted packing of the existing control predicates. The fixed Vivado 2025.2 out-of-context flow constrains `clk` at 6.667 ns on `xc7a35tcpg236-1`. The advisory TIMING-18 reflects unconstrained data ports in that flow. Promotion requires a strict routed improvement over `(16 LUTs, 269 FFs)`, `timing_met=true` with nonnegative WNS and WHS, and final ACCEPT with zero failed criteria, including static checks, verified tool exits, the frozen independent checker’s standalone `TEST PASSED`, `SYNTH_COMPLETE`, and retained routed metric integrity.

## Hypothesis

Using each slot’s existing `ready` signal as the payload clock enable for slots 2–5 will let Vivado eliminate enough separate enable logic to route at 15 LUTs or fewer, with the main timing risk coming from higher fanout on the ready nets.

## Instruction for generator

In `fir16_sym_core`, replace the `payload_en[2]` through `payload_en[5]` guards on `product`, `subtotal`, `accumulator` and `result` with the corresponding `ready[2]` through `ready[5]` guards, and remove the unused payload-enable terms. These registers may capture data on bubbles or reset edges because their associated valid bits qualify the data, and `ready[5]` remains low during a valid output stall so the registered result holds. Keep the slot-1 acceptance guard, synchronous history clear, valid-bit updates, ready equations, signed FIR arithmetic and top interface with `// @latency 5`, preserving one-sample-per-cycle throughput and the five-cycle minimum transfer age. Use the frozen checker’s bubble, stall, reset, signed-extreme, rounding-tie and saturation cases, retain any qualified mutant failures, and check routed ready-net fanout and DSP48 register mapping when comparing the candidate with the incumbent.