# PLAN — iteration 3

## Current state assessment

Iteration 2 is the verified timing-feasible incumbent at 18 LUTs, 30 FFs, +0.300 ns setup WNS and +0.032 ns hold WHS. The generation seed already uses fixed payload slots, a registered head and prefix occupancy. The original pointer-to-RAMD32 output path explains the move to fixed slots, and the available evidence leaves iteration 2’s worst-path endpoints undetermined. Promote iteration 3 only with fewer than 18 routed LUTs, or 18 LUTs and fewer than 30 FFs, after static and latency checks, successful tool exits, standalone `TEST PASSED` from the frozen independent testbench, `SYNTH_COMPLETE`, valid retained routed metrics and receipts, `timing_met=true`, nonnegative setup and hold slack, and evaluator ACCEPT with zero failed criteria under the fixed 10 ns chip-top constraints.

## Hypothesis

Sharing each slot’s next-occupancy decode with its payload write enable should reduce routed LUT usage below 18 by removing duplicated push, pop and append logic while retaining the registered output path and 30 FFs.

## Instruction for generator

In `packet_fifo_core`, replace the global push/pop occupancy update and per-slot `load_input` decode with a slot-local next-occupancy function driven by `out_ready`, `in_valid` and neighboring occupancy bits. For the head, use `in_valid` OR the successor’s occupied bit when ready, or OR the head’s occupied bit when stalled, treating a missing successor as empty. For every later slot, compute next occupancy as successor occupied OR (input valid AND current slot occupied) when ready, or current slot occupied OR (input valid AND predecessor occupied) when stalled. Use that same next-occupancy value to enable the whole payload tuple when reset is low and either `out_ready` is high or the slot was empty, selecting the old successor when ready and occupied and the input tuple otherwise, with synchronous reset clearing occupancy and blocking writes, the live child and top `// @latency 1` preserved, and the depth-one boundary, full replacement, stalled head and full-width marker alignment checked.