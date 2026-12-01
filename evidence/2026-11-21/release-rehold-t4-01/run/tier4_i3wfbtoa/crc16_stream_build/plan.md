# PLAN — iteration 3

## Current state assessment

Iteration 1 is the verified incumbent at 16 LUTs, 18 FFs, +0.062 ns routed setup WNS, and +0.002 ns routed hold WHS. Iteration 2’s folded CRC equations passed verification and tied that area, so iteration 3 should change how the equations map to physical LUTs. Promotion requires all deterministic gates, including the frozen independent bit-serial checker and valid routed reports, plus `timing_met=true`, nonnegative setup and hold slack, and a strict improvement over `(16 LUTs, 18 FFs)` under the fixed 10 ns chip-top flow.

## Hypothesis

Explicitly packing pairs of CRC functions into 7-series `LUT6_2` primitives can reduce routed usage to 15 LUTs or fewer with 18 FFs, though the tight setup and hold slack must be rechecked after routing.

## Instruction for generator

Replace `update_crc` and its 16-bit seed mux in `crc16_stream_core` with four `LUT6_2` instances that each produce a pair of terms from `t = x XOR (x >> 4)`, where `x` is the input byte XOR the selected seed’s high byte. For each index `i` from 0 through 3, use the two input bits at `i` and `i+4`, the corresponding two `slot_crc` high-byte bits, and `slot_last` as the five shared inputs, tie `I5` high, and encode `t[i]` and `t[i+4]` directly in the two truth tables. Form the 16-bit result by XORing `t`, `t` shifted left by 5 and 12, and the selected seed’s low byte shifted left by 8, folding the low-byte selection into the final LUTs and packing output pairs 5/6, 8/9, 10/11, and 13/14 into dual-output LUTs. Keep the existing slot registers and control logic, including synchronous reset priority, restart from `0xFFFF`, stable stalled outputs, same-edge replacement, and one-cycle minimum transfer age, and retain `// @latency 1` on `crc16_stream`.