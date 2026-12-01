# PLAN — iteration 3

## Current state assessment

Iteration 1 is the verified incumbent at 50 LUTs, 67 FFs, +0.337 ns setup WNS and +0.069 ns hold WHS. Its dedicated `full_flag` path restored chip-top timing after the baseline’s −0.430 ns setup violation at `in_ready`. Iteration 2 closed timing but used 60 LUTs and 67 FFs, so the narrower-tap experiment was rejected. Use the supplied seed for edits and iteration 1’s routed results for comparison. Promotion requires fewer than 50 LUTs, or 50 LUTs with fewer than 67 FFs, plus `timing_met=true`, nonnegative routed setup and hold slack, and final ACCEPT with every deterministic gate passed. These gates include the static and latency checks, successful tool receipts, standalone `TEST PASSED` from the frozen integration bench, `SYNTH_COMPLETE`, and retained routed metric integrity under the fixed 10 ns `clk` and zero I/O delays.

## Hypothesis

Eliminating the redundant valid-hold muxes may let Vivado pack the next-valid logic into fewer 7-series LUTs and route below 50 LUTs at the existing FF count while retaining setup and hold closure.

## Instruction for generator

In `signed_fir4_core`, replace the default-and-override mux pattern for `next_valid1`, `next_valid2` and `next_valid3` with the OR of each slot’s incoming valid and the inverse of that slot’s ready, using `in_valid`, old `valid1` and old `valid2` respectively. This is exact because a slot that cannot advance is already valid, so its hold value is always one. Keep the dedicated `full_flag` and `port_ready` path, derive `full_flag` from the same three next-valid bits, and preserve the seed’s signed FIR arithmetic, accepted-only history, data enables, synchronous reset priority and lack of combinational reset gating. Keep the top interface and `// @latency 3`, including three-slot capacity, full-rate replacement, minimum transfer age three and registered valid-payload hold under stalls.