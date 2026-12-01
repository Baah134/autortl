# PLAN — iteration 2

## Current state assessment

Iteration 1 is the verified incumbent at 46 LUTs and 34 FFs, with routed setup WNS of +0.206 ns and hold WHS of +0.096 ns. The supplied seed contains the distributed RAM and validity-bit design, but the incumbent measurements do not independently establish the seed’s utilization or slack. Promote iteration 2 only if it uses fewer than 46 LUTs, or 46 LUTs and fewer than 34 FFs, under the same Vivado 2025.2 chip-top flow on `xc7a35tcpg236-1` with a 10 ns `clk` and zero I/O delays. Require static and interface checks, successful tool exits, the unchanged independent integration testbench’s standalone `TEST PASSED`, `SYNTH_COMPLETE`, valid retained routed metrics and receipts, `timing_met=true`, nonnegative setup and hold slack, and final evaluator ACCEPT with zero failed criteria. The top’s numeric latency remains unknown, so its missing annotation is acceptable.

## Hypothesis

A shared two-bit winner selector will let Vivado map each of the 11 write-payload bits to a single LUT6 4:1 mux and reduce routed LUT use below 46 while preserving setup and hold closure.

## Instruction for generator

In `rr_arbiter4`, replace the `case (next_grant)` payload selection with a shared two-bit winner encoded from `next_grant` and use it to select all three address bits and all eight data bits. Reuse the winner code for `last` when a request wins, hold `last` on idle, and synchronously clear the existing write-payload registers on reset or idle so the zeroing can use their shared reset control. Preserve the registered one-hot grant and write enable, requester-0 priority after reset, and the existing edge on which the register file consumes the pending write. Retain the distributed RAM and validity scheme, including pre-write read capture on collisions, reset priority over pending writes, zero reads from invalidated entries, and between-edge output hold.