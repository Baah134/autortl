# PLAN — iteration 2

## Current state assessment

Iteration 1 is the verified incumbent at 21 LUTs, 26 FFs, −0.127 ns setup WNS and +0.148 ns hold WHS. It earned `timing_progress`, and setup remains 0.127 ns short of closure. The separate advisory trial identifies a binary occupancy register path to `in_ready` through one LUT3 and an OBUF, with 2.137 ns of data routing delay. The required combinational `out_ready` path rules out clocking `in_ready`. The incumbent metrics are the promotion reference, while the supplied shift-slot source is the edit target.

## Hypothesis

Replacing binary occupancy with one registered occupied bit per slot should remove the multi-bit decode from `in_ready`, simplify slot control and improve routed setup WNS toward zero at the cost of one additional control FF at the default depth, with a single OR LUT still on the ready path.

## Instruction for generator

In `sync_fifo_core`, replace the binary counter, capacity comparison and slot-index decodes with a contiguous prefix of `DEPTH` registered occupied bits, synchronously cleared by `rst` with priority over transfers, shifted toward the tail with a one inserted at the head on push only, shifted toward the head with a zero inserted at the tail on pop only, and held otherwise. Drive `out_valid` from the head bit and `in_ready` from the inverse of the tail bit OR `out_ready`; after any pop, append an accepted word at the first empty slot using adjacent occupancy bits, shift only surviving words, and drive `out_data` from the existing registered head. Preserve the live core and fixed wrapper with `// @latency 1`, and check the full parameter domain, especially depth-one replacement, full simultaneous transfers, stalls, occupied reset, high payload bits and the one-cycle minimum transfer age. Use the unchanged independent testbench and all static, tool-exit, exact verdict, synthesis-marker, routed metric and receipt gates under the fixed 10 ns chip-top flow, then compare both the routed `in_ready` paths and global timing against the incumbent and require evaluator `ACCEPT` with zero failed criteria for promotion as `timing_recovery` on closure or `timing_progress` on strict WNS improvement within the allowed hold tolerance.