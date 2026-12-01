# PLAN — iteration 2

## Current state assessment

Iteration 1 is the verified incumbent at 11 routed LUTs and 18 FFs, down from 12 LUTs and 18 FFs, with setup WNS of +0.171 ns and hold WHS of +0.071 ns. Use those measurements as the promotion reference and the supplied valid-bit source as the generation seed. Under Vivado 2025.2 on `xc7a35tcpg236-1` in chip-top mode with the fixed 10 ns `clk` and zero I/O delays, promote only a strict routed `(LUTs, FFs)` improvement over `(11, 18)` with `timing_met=true`, nonnegative setup and hold slack, valid retained reports and receipts, and final ACCEPT with zero failed criteria. Require static/interface and latency checks, successful tool exits, the frozen independent queue testbench’s standalone `TEST PASSED` verdict, and `SYNTH_COMPLETE`. The `XDCH-2` advisory reflects the fixed I/O delays.

## Hypothesis

Packing pairs of head-data mux bits into four 7-series `LUT6_2` primitives can reduce routed LUT use below 11 while retaining 18 FFs, zero DSP48 and BRAM use, and one LUT level from payload inputs to the head register’s D pins.

## Instruction for generator

In `skid_buffer_core`, replace the priority assignments to `head_data` with an explicit shared clock enable using the union of the existing two head-write conditions, inhibited by `rst`, and a two-input mux that selects the old `tail_data` when `tail_valid` is set and `in_data` otherwise. Map the eight mux bits into four `LUT6_2` instances, using four payload inputs and `tail_valid` on the five shared inputs and tying the sixth input high so `O5` and `O6` implement independent mux outputs. Keep both valid-bit equations, the tail write logic, combinational `in_ready`, and the registered outputs, and preserve the top interface and `// @latency 1`. Check that an empty capture or one-entry replacement loads `in_data`, a full pop promotes the old tail even during simultaneous refill, and stalls and synchronous reset preserve the specified cycle behavior, including the one-cycle minimum transfer age and unspecified invalid payload.