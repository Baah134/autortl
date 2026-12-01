# PLAN — iteration 1

## Current state assessment

The verified incumbent uses 6 LUTs, 4 FFs, no DSP48s or BRAM, and passes simulation and routed timing with +0.528 ns setup WNS and +0.009 ns hold WHS. Compare the candidate in the same Vivado 2025.2 chip-top flow on `xc7a35tcpg236-1`, with the 10 ns `clk` and fixed I/O delays. Promote only on strict improvement over `(6 LUTs, 4 FFs)`, final ACCEPT with zero failed criteria, and all deterministic gates, including static interface and latency checks, successful tool exits and verified receipts, the frozen testbench’s standalone `TEST PASSED`, independent reference verification, `SYNTH_COMPLETE`, and valid routed metrics with `timing_met=true` and nonnegative setup and hold slack. The frozen testbench independently scans all 256 request patterns in both orders and checks reset priority and between-edge hold.

## Hypothesis

Packing two upper-nibble functions into one 7-series `LUT6_2` and using three single-output LUT functions should reduce routed utilization from 6 to 4 LUTs with four FFs, at most two LUT levels before the registers, and no DSP48 or BRAM use.

## Instruction for generator

In `priority_encoder8_core`, replace the descending `if`/`else if` chain and standalone eight-input valid reduction with a shared upper-nibble decode, using one `LUT6_2` for upper-nibble presence and whether the highest upper-nibble request is at bit 7 or 5. Use three LUT functions for the remaining register inputs: `index[1]` is true when either bit 7 or 6 is set or when both bits 5 and 4 are clear and either bit 3 or 2 is set, `index[0]` selects the upper odd-position result when the upper nibble is present and otherwise tests bit 3 or bit 1 with bit 2 clear, and `valid` ORs upper-nibble presence with the four lower request bits. Drive the `index[2]` register from upper-nibble presence and keep all four output FFs on rising `clk` with synchronous active-high reset taking priority, one result per cycle, and zero index and valid on a zero request. Preserve the exact `priority_encoder8` interface and top `// @latency 1` annotation, and return the complete unit with the child first and top last.