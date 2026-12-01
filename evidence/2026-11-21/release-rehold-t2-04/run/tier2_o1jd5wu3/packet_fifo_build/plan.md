# PLAN — iteration 3

## Current state assessment

Iteration 1 closed the baseline’s −1.028 ns setup violation by replacing the pointer-addressed RAMD32 output path with a registered head. Iteration 2 is the verified incumbent at 17 LUTs, 30 FFs, +0.142 ns setup WNS, and +0.061 ns hold WHS under the fixed 10 ns chip-top flow. The generation seed contains the compacted slots and contiguous validity bits, with per-slot control derived through `valid_after_pop`; its routed metrics are unconfirmed. Promote iteration 3 only with evaluator ACCEPT, all deterministic gates passing, nonnegative routed setup and hold slack, and either fewer than 17 LUTs or 17 LUTs with fewer than 30 FFs.

## Hypothesis

Deriving each slot’s next validity and payload enable directly from adjacent registered valid bits can eliminate intermediate control LUTs and route in 16 or fewer LUTs at 30 FFs while preserving setup and hold closure.

## Instruction for generator

In `packet_fifo_core`, replace `valid_after_pop`, `predecessor_valid`, and the `append_here` and `shift_here` decode in `g_slot` with local control using the current, predecessor, and successor registered valid bits, with a constant valid predecessor at the head and a constant invalid successor at the tail. On a pop, set next validity when the successor is valid or when a push coincides with current validity, and otherwise set it when the current slot is valid or when a push coincides with predecessor validity. Enable a tuple write only when reset is low, next validity is true, and either a pop occurs or the current slot is invalid, selecting the successor tuple when valid and the input tuple otherwise, with the tail taking the input directly. Keep synchronous reset dominant over validity updates, preserve the direct registered head and existing handshake equations across all supported widths and depths, and keep the unconditional live core instance and `// @latency 1` on `packet_fifo`.