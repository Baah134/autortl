# PLAN — iteration 2

## Current state assessment

Iteration 1 is the verified best at 26 LUTs and 30 FFs, with routed setup WNS of +0.149 ns and hold WHS of +0.127 ns. Its registered head recovered timing after the baseline’s read-pointer-to-RAMD32-to-output path failed setup at −1.028 ns. Use the supplied fixed-slot seed for edits and the verified incumbent for comparison. Promote iteration 2 only if it uses fewer than 26 LUTs, or exactly 26 LUTs with fewer than 30 FFs, and passes all gates under the same Vivado 2025.2 chip-top flow on `xc7a35tcpg236-1` with a 10 ns `clk` and zero I/O delays. Require static and latency checks, successful tool exits, the frozen independent scoreboard’s standalone `TEST PASSED` verdict, `SYNTH_COMPLETE`, valid retained routed reports and metric receipts, `timing_met=true`, nonnegative setup and hold slack, and evaluator ACCEPT with zero failed criteria.

## Hypothesis

Replacing the seed’s binary occupancy counter, separate valid flag, and slot-index comparisons with one registered occupied bit per slot should reduce routed LUT usage below 26 at the default depth by replacing arithmetic and comparisons with local LUT6 control, while retaining the direct registered head-to-pad path.

## Instruction for generator

In `packet_fifo_core`, replace `count_width`, the binary `occupancy` register, and `out_valid_reg` with `DEPTH` registered occupied bits that form a contiguous prefix, using the first bit for `out_valid` and the inverse of the last bit OR `out_ready` for `in_ready`. On push only, set the first clear bit, on pop only, clear the last set bit, and on simultaneous push and pop, hold the bits, with synchronous `rst` taking priority and clearing them all. Replace each slot’s `write_slot` comparisons with local boundary tests that append the incoming tuple at the first clear bit on push only or at the last set bit on simultaneous push and pop, and shift the successor tuple forward on a pop when that successor was occupied before the edge. Keep slot zero as the registered output and `packet_fifo_core` live under the parameterless `packet_fifo` with its `// @latency 1` annotation, and check the boundary rules across `WIDTH=1..16` and `DEPTH=1..8`, especially depth-one replacement, full simultaneous transfers, stall stability, reset priority, full-width marker alignment, and the one-edge minimum transfer age.