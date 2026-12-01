# PLAN — iteration 1

## Current state assessment

The verified incumbent passes simulation and closes timing at 100 MHz on `xc7a35tcpg236-1` in Vivado 2025.2 chip-top mode. It uses 6 LUTs, 4 FFs, and zero DSP48s or BRAMs, with routed setup WNS of +0.528 ns and hold WHS of +0.009 ns. The full timing gates include pad delays under the fixed zero min/max I/O constraints, and the register-to-register report contains no paths. The frozen top-level testbench independently checks all 256 request patterns in both orders, reset priority, and between-edge output hold. Promote only with static/interface and latency checks, successful tool receipts, an exact standalone `TEST PASSED` verdict with no failure verdict, `SYNTH_COMPLETE`, valid retained routed metrics, `timing_met=true` with WNS and WHS both nonnegative, and final evaluator `ACCEPT` with zero failed criteria. Under matching constraints, the routed result must beat `(6 LUTs, 4 FFs)` lexicographically. Retain failed-case evidence and distinguish infrastructure stops from design failures.

## Hypothesis

A split-nibble priority encoder that packs upper-nibble presence and the upper winner’s low index bit into one `LUT6_2` should route in at most 5 LUTs with 4 FFs and zero DSP48s or BRAMs, with at most two LUT levels before the output registers and nonnegative setup and hold slack.

## Instruction for generator

In `priority_encoder8_core`, replace the descending `if`/`else if` chain with split-nibble logic and use one 7-series `LUT6_2` to compute upper presence from bits 7 through 4 and the upper winner’s low index bit, which is set by bit 7 or by bit 5 when bit 6 is clear. Use upper presence as the next MSB and as the selector for the next LSB, taking the packed upper result when present and otherwise using bit 3 or bit 1 with bit 2 clear. Set the next middle bit when bit 7 or 6 is set, or when the upper nibble is empty and bit 3 or 2 is set, and compute next `valid` from upper presence or any set bit in the lower nibble. Keep the four existing output FFs on rising `clk` with synchronous active-high `rst` clearing both outputs with priority, preserve one-cycle updates and between-edge hold, and keep the top interface and its `// @latency 1` annotation.