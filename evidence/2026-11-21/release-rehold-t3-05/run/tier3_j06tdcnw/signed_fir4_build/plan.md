# PLAN — iteration 3

## Current state assessment

Iteration 1 is the verified incumbent at 50 LUTs and 67 FFs, with routed setup WNS of +0.337 ns and hold WHS of +0.069 ns. Its registered `full` flag recovered timing on the chip-top ready path and is present in the generation seed. Iteration 2 closed timing but used 60 LUTs with the same FF count, so iteration 3 targets payload enable logic and keeps the seed’s signed arithmetic. Promotion requires fewer than 50 routed LUTs, or 50 LUTs with fewer than 67 FFs, under the fixed 10 ns `clk` and zero I/O delays. Require all static, tool-exit, frozen integration simulation, receipt, and routed metric integrity gates, including standalone `TEST PASSED`, `SYNTH_COMPLETE`, `timing_met=true`, nonnegative WNS and WHS, and final evaluator ACCEPT with zero failed criteria.

## Hypothesis

Driving the stage 2 and stage 3 payload FF enables directly from `r2` and `r3` can remove valid and reset qualification from two wide register banks and reduce routed LUT usage without adding FFs, DSP48s, or BRAM.

## Instruction for generator

In `signed_fir4_core`, move only the `data2` and `data3` updates outside the synchronous reset branch and enable them on `r2` and `r3` respectively, replacing the seed’s reset and predecessor-valid qualifications while still loading the old predecessor payload. On a non-reset edge, a ready slot takes the old predecessor’s validity, so copying from an invalid predecessor affects only an invalid payload, and when `r3` is low the registered output holds. Preserve the registered `full` logic, valid-bit updates, synchronous reset priority for history and validity, stage 1 capture, and signed FIR arithmetic. Keep the exact top interface and `// @latency 3`, including three-slot capacity, minimum transfer age of three cycles, and full-rate retire-and-replace behavior.