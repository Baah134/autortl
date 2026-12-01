# PLAN — iteration 2

## Current state assessment

The generation seed has separate `frame_crc` and `slot_crc` registers. The verified incumbent uses 15 LUTs and 34 FFs, with routed setup WNS of +0.445 ns and hold WHS of +0.150 ns. Iteration 1 shared the CRC register and passed functional and timing checks at 16 LUTs and 18 FFs, but the extra LUT decided the lexicographic comparison. Promote iteration 2 only with fewer than 15 routed LUTs or 15 LUTs and fewer than 34 FFs, plus static and latency checks, successful tool exits, the frozen independent testbench’s standalone `TEST PASSED`, `SYNTH_COMPLETE`, valid routed metrics and receipts, nonnegative full setup and hold slack with `timing_met=true`, and final evaluator `ACCEPT` with zero failed criteria.

## Hypothesis

Packing the eight seed-conditioned upper-byte XORs into four 7-series `LUT6_2` sites can bring the shared-state design to 15 or fewer routed LUTs while retaining 18 FFs and closing timing under the fixed 10 ns `clk` constraints.

## Instruction for generator

In `crc16_stream_core`, remove `frame_crc`, retain `slot_crc` and `slot_last` across retire-only and idle cycles, set `slot_last` on synchronous reset to select the seed, and load both payload registers on accepted bytes. Replace iteration 1’s full-width seed mux before the byte XOR with four explicit `LUT6_2` cells pairing adjacent upper-byte mix bits, using five shared inputs per pair (`slot_last`, two `slot_crc` bits and two `in_data` bits), tying `I5` high, and programming `O5` and `O6` so each produces its data bit XOR either the retained CRC bit or one when `slot_last` is set. Feed the mixed upper byte and the low CRC byte selected between `slot_crc[7:0]` and `0xFF` into the eight MSB-first `0x1021` steps, with the initial byte XOR already accounted for. Keep the exact top interface and `// @latency 1`, registered outputs, reset priority, combinational readiness, stall stability, same-edge replacement and minimum transfer age of one, with invalid payloads left unspecified.