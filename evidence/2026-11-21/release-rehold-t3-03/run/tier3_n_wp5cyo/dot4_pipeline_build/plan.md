# PLAN — iteration 1

## Current state assessment

The verified incumbent passes simulation and routed timing in Vivado 2025.2 on `xc7a35tcpg236-1` with a 10 ns `clk` and fixed zero I/O delays. It uses 325 LUTs, 52 FFs, zero DSP48s and zero BRAMs. Full-chip WNS is +0.087 ns and WHS is +0.202 ns. The +7.022 ns register-to-register WNS is diagnostic, and the supplied evidence leaves the limiting full-chip path unidentified. The top’s declared numeric latency is unknown, so leave it unannotated and preserve its observable edge behavior. Promote only with evaluator `ACCEPT` and zero failed criteria, passing static and independent reference checks, successful tool exits and receipts, the unchanged testbench’s standalone `TEST PASSED` verdict, `SYNTH_COMPLETE`, and valid retained routed reports under matching constraints. Those reports must confirm `timing_met=true`, nonnegative full-chip WNS and WHS, and either fewer than 325 LUTs or 325 LUTs with fewer than 52 FFs.

## Hypothesis

Mapping the four unsigned multipliers to four DSP48E1 blocks should reduce routed LUT usage below 325 with zero BRAM use, while chip-top routing from the input pads to the DSP columns remains the main timing risk to check.

## Instruction for generator

In `dot4_pair01` and `dot4_pair23`, apply Vivado `use_dsp="yes"` to the four individual 16-bit product signals `product0` through `product3` so each unsigned 8×8 multiply targets a combinational DSP48E1. Preserve the zero-extended 17-bit pair additions and their existing rising-edge registers, with synchronous active-high reset priority and one sample per edge. Keep `dot4_merge` live and unconditional in `dot4_pipeline`, preserving its registered 18-bit sum across the full unsigned 17-bit input domain, and keep the top interface and cycle behavior intact. Use the frozen testbench’s independent arithmetic and cycle checks to verify high-bit operands, pair and merge carries, back-to-back samples, off-edge reset pulses, and the zero output on the first edge after reset release.