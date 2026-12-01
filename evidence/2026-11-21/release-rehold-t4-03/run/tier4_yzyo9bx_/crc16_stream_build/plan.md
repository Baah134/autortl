# PLAN — iteration 3

## Current state assessment

The timing-feasible incumbent uses 15 routed LUTs and 34 FFs, with setup WNS of +0.445 ns and hold WHS of +0.212 ns. Iterations 1 and 2 passed behavioral checks and closed timing at 16 routed LUTs and 18 FFs, so both lost on the primary metric. At 10 ns on `xc7a35tcpg236-1` in chip-top mode, promotion requires all static, simulation, independent reference, receipt and routed metric gates, plus `timing_met=true`, nonnegative setup and hold slack, and either fewer than 15 routed LUTs or 15 with fewer than 34 FFs. The frozen integration testbench checks valid payloads against a bit-serial reference, including extreme bytes, frame boundaries, stalls, same-edge replacement and reset priority.

## Hypothesis

Explicit 7-series dual-output LUT packing of the seed-aware CRC equations can fit the byte datapath into 10 LUTs across two logic levels before routing, giving the 18-FF design a path to 15 or fewer routed LUTs without DSP48s or BRAM.

## Instruction for generator

In `crc16_stream_core`, replace `frame_crc` and the loop-based `crc_update` with feedback from `slot_crc`, using retained `slot_last` to select the `0xFFFF` seed after frame end and setting `slot_last` on synchronous reset while clearing `slot_valid`. Let `x` be the input byte XOR the effective CRC high byte, let `t` be the 8-bit value `x XOR (x >> 4)`, and derive the 16-bit result as `(effective CRC low byte << 8) XOR (t << 12) XOR (t << 5) XOR t`, widening before the left shifts. Use explicit `LUT6_2` packing to distinguish this trial from iteration 2’s factored equations, pairing `t` bits `(0,4)`, `(1,5)`, `(2,6)` and `(3,7)` with seed selection folded in, then pairing result bits `(5,12)`, `(6,13)`, `(7,14)`, `(8,15)` and `(9,10)` with low-byte seed selection folded into the affected outputs and bit 11 in a separate LUT. Keep the top interface and `// @latency 1`, the registered one-slot outputs, exact combinational readiness, one-cycle minimum transfer age, stall hold, same-edge retire and replace, and synchronous reset priority.