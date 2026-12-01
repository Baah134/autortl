# PLAN — iteration 1

## Current state assessment

The verified incumbent closes timing at 100 MHz on `xc7a35tcpg236-1` in the Vivado 2025.2 chip-top flow, using 325 LUTs, 52 FFs, zero DSPs and zero BRAM. Routed setup WNS is +0.087 ns and hold WHS is +0.202 ns. Register-to-register WNS is +7.022 ns, so the pad-inclusive timing checks warrant particular attention when moving the multipliers. The authoritative top latency annotation is unknown, and its absence is acceptable. Promotion requires all static, independent reference, simulation, receipt and routed metric integrity gates, including successful tool exits, standalone `TEST PASSED`, `SYNTH_COMPLETE`, and evaluator `ACCEPT` with zero failed criteria. Under matching constraints, the candidate must report `timing_met=true`, nonnegative setup and hold slack, and fewer than 325 routed LUTs or exactly 325 LUTs with fewer than 52 FFs.

## Hypothesis

Mapping the four unsigned multipliers to four DSP48E1 slices should reduce routed LUT use below 325 while preserving both existing register stages, with pad-to-DSP-to-pair-register routing the main timing risk.

## Instruction for generator

In `dot4_pair01` and `dot4_pair23`, apply Vivado’s `use_dsp="yes"` attribute to the four existing 16-bit `product0` through `product3` signals to target one combinational DSP48E1 per unsigned 8×8 multiply, and retain the zero-extended 17-bit pair additions at the existing register boundary. Preserve the top interface, synchronous active-high reset priority, between-edge hold, and one sample per rising edge, with each sample reaching the registered output on the next rising edge unless reset clears it. Keep `dot4_merge` live under `dot4_pipeline` with its existing interface and exact registered 18-bit sum over the full 17-bit input domain, and leave the top unannotated. Use the frozen bench’s independent arithmetic and cycle checks to verify high-bit operands, pair and merge carry, back-to-back samples, reset flushing and off-edge reset pulses, then confirm DSP mapping and compare the retained routed utilization and full setup and hold reports.