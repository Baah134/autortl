# PLAN — iteration 1

## Current state assessment

The verified incumbent uses 6 LUTs and 4 FFs with zero DSP48s and BRAMs. It closes timing on `xc7a35tcpg236-1` at a 10 ns `clk` period with routed WNS of +0.528 ns and WHS of +0.009 ns. Chip-top timing includes pad delays, so confirm both setup and hold after routing, especially given the 9 ps incumbent hold slack. The seed uses a descending priority chain for `index` and a separate eight-bit reduction for `valid`. The unchanged integration bench independently checks all 256 request values, synchronous reset priority, and between-edge output holds. Promote only with evaluator ACCEPT, zero failed criteria, successful tool exits, standalone `TEST PASSED`, `SYNTH_COMPLETE`, and valid retained routed metrics and receipts showing `timing_met=true`, nonnegative WNS and WHS, and a lexicographic improvement over `(6 LUTs, 4 FFs)` under the fixed constraints.

## Hypothesis

Sharing an upper-nibble presence term across the encoder and `valid` should fit the data logic into five 7-series LUTs or fewer, with at most two LUT levels before the four existing output FFs and zero DSP48s or BRAMs.

## Instruction for generator

In `priority_encoder8_core`, replace the descending `if`/`else if` encoder and standalone eight-bit `valid` reduction with a shared reduction of `request[7:4]`, used directly for `index[2]` and ORed with the reduction of `request[3:0]` for `valid`. For `index[1]`, select the OR of bits 7 and 6 when the upper nibble is present and the OR of bits 3 and 2 otherwise. For `index[0]`, select bit 7 OR (bit 5 AND the complement of bit 6) when the upper nibble is present and bit 3 OR (bit 1 AND the complement of bit 2) otherwise. Feed these functions into the existing rising-edge output registers, preserving active-high synchronous reset priority, zero `index` and `valid` for a zero request, `index=0` with `valid=1` for bit 0 alone, one result per cycle, between-edge holds, the exact top interface, and the top `// @latency 1` annotation.