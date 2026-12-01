# PLAN — iteration 1

## Current state assessment

The supplied seed matches the measured incumbent source. Its descending priority chain and separate valid reduction routed in Vivado 2025.2 at 6 LUTs, 4 FFs, 0 DSPs and 0 BRAMs on `xc7a35tcpg236-1`. The incumbent passed simulation and closed timing at 10 ns with +0.528 ns WNS and +0.009 ns WHS under the fixed chip-top I/O constraints. The frozen testbench independently computes the highest set bit for all 256 request patterns and checks synchronous reset and between-edge output stability. Promote only a candidate with all static, simulation, tool-receipt, independent-reference and routed-metric gates satisfied, evaluator ACCEPT with zero failed criteria, `timing_met=true`, nonnegative routed WNS and WHS, and a strictly better `(LUTs, FFs)` pair.

## Hypothesis

Sharing the upper-nibble presence term across the encoder and valid logic should reduce routed utilization to at most 5 LUTs with 4 FFs, zero DSPs and zero BRAMs while retaining setup and hold closure.

## Instruction for generator

In `priority_encoder8_core`, replace the descending `if`/`else if` index chain and separate eight-bit valid reduction with shared combinational terms for upper-nibble presence and whether the highest asserted upper-nibble bit is odd. Drive the index MSB from upper-nibble presence, set the middle bit when bit 7 or 6 is set or when the upper nibble is empty and bit 3 or 2 is set, select the index LSB from the upper or lower nibble’s highest-set-bit parity with an empty nibble yielding zero, and form valid from upper-nibble presence or any lower-nibble request. Keep the four existing output FFs, synchronous active-high reset priority, top interface and `// @latency 1`, with both outputs updating on each rising `clk` edge and holding between edges. Preserve bit 7 priority, bit 0 producing valid with index zero, and an all-zero request producing both outputs zero.