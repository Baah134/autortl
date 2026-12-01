# PLAN — iteration 2

## Current state assessment

Iteration 1 is the verified incumbent at 23 LUTs and 13 FFs, with routed setup WNS of −0.389 ns and hold WHS of +0.075 ns. Its reported setup bottleneck is the occupancy decode feeding `out_valid`. The advisory trial reached −0.115 ns WNS and +0.085 ns WHS, with the reported violation at the three-input LUT feeding `in_ready`. Timing recovery is the first objective under the fixed 10 ns chip-top constraints. Once both designs meet timing, compare routed LUT count first and FF count second.

## Hypothesis

Replacing binary occupancy with registered occupancy thresholds will drive `out_valid` directly from a flip-flop and reduce the trial’s three-input `in_ready` decode to a single two-input LUT before the OBUF, with a target of nonnegative routed setup and hold slack.

## Instruction for generator

In `packet_fifo_core.g_head_and_tail`, replace the binary `occupancy` counter and its decodes with `DEPTH` threshold bits, where bit `k` means occupancy is at least `k+1`, and clear all bits on synchronous reset, shift in a one toward higher thresholds on push-only, shift in a zero toward lower thresholds on pop-only, and hold on simultaneous transfer or idle. Drive `out_valid` directly from bit 0 and form `in_ready` from the inverted top threshold OR `out_ready`, explicitly eliminating the trial’s multi-bit capacity decode, and use bit 1 to distinguish a head-only queue from one with a tail tuple. Keep the `DEPTH=1` branch, registered head, and distributed tail with explicit pointer wrap and pre-edge tail capture on same-slot replacement, preserving full-width tuple order, stall behavior, reset priority, full simultaneous transfer, and the one-cycle minimum transfer age across all supported configurations. Keep the unconditional live core and top `// @latency 1`, then require static checks, successful tool exits, the frozen independent testbench’s standalone `TEST PASSED`, `SYNTH_COMPLETE`, valid retained routed timing and utilization evidence under the fixed constraints, and evaluator ACCEPT with zero failed criteria before promotion as timing recovery or as qualifying timing progress under the incumbent WNS and hold-tolerance rule.