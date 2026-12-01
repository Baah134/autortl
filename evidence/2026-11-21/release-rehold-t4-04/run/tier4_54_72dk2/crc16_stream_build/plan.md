# PLAN — iteration 3

## Current state assessment

The timing-feasible incumbent remains at 14 routed LUTs and 34 FFs, with setup WNS of +0.320 ns and hold WHS of +0.067 ns. Both prior shared-state trials passed verification and timing at 15 LUTs and 18 FFs, so iteration 3 must recover at least one routed LUT to turn the FF savings into an objective gain. Promotion still requires the frozen independent checker and verification ladder, valid tool receipts and routed metrics, nonnegative full-chip setup and hold slack under the fixed 10 ns `clk` constraints, and evaluator ACCEPT with zero failed criteria.

## Hypothesis

Factoring the frame-seed selection into the byte-mix and final XOR equations can eliminate a standalone LUT through 7-series LUT packing, targeting at most 14 routed LUTs and 18 FFs with setup and hold closure.

## Instruction for generator

In `crc16_stream_core`, remove `frame_crc` and replace the seed-select-plus-eight-step CRC pattern with explicit GF(2) XOR equations factored around the eight-bit mix of `in_data` and the upper byte of `slot_crc`, forcing each upper feedback bit to one when `slot_last` is set. Derive the mix contribution from polynomial `0x1021` and fold each lower-byte feedback term, forced to one by `slot_last`, directly into its corresponding upper output equation so Vivado can pack the seed logic into the CRC LUTs. Set `slot_last` synchronously on reset, clear `slot_valid` with reset priority, and retain the last accepted CRC and frame-end flag across stalls, idle cycles, and retirement without replacement so the next byte uses the correct seed or running CRC. Preserve the top interface and `// @latency 1`, combinational readiness, registered valid payloads, and same-edge retire-and-replace behavior.