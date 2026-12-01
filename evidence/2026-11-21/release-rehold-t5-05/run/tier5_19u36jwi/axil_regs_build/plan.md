# PLAN — iteration 3

## Current state assessment

The verified incumbent closes timing at 10 ns on `xc7a35tcpg236-1` with 96 LUTs, 254 FFs, zero DSPs and zero BRAMs, +6.004 ns setup WNS, and +0.140 ns hold WHS. The DSP48E1 counter and one-hot read selector passed verification and timing but were rejected at 103 and 137 LUTs, respectively. Promotion requires fewer than 96 routed LUTs, or exactly 96 LUTs with fewer than 254 FFs, plus all deterministic gates and evaluator ACCEPT with zero failed criteria. Those gates include static and interface checks, verified tool exits, the unchanged independent integration testbench’s standalone `TEST PASSED` verdict, `SYNTH_COMPLETE`, valid routed reports and metric integrity, and `timing_met=true` with nonnegative setup and hold slack. The top’s numeric latency is unknown and needs no annotation. TIMING-18 reflects unconstrained data ports in the fixed out-of-context flow, so routed slack covers internal paths.

## Hypothesis

Packing pairs of write-byte enables into 7-series `LUT6_2` primitives will reduce routed LUT usage below 96 if Vivado currently uses more than six physical LUTs for the twelve enables, with no additional FFs, DSPs, BRAMs, or pipeline stages.

## Instruction for generator

In `axil_regbank`, replace the twelve per-lane conditions formed from `wr_strb[lane]` and `write_ctrl`, `write_scratch`, or `write_config` with six `LUT6_2` instances, pairing lanes 0 and 1 and lanes 2 and 3 separately for each word. Feed each instance the existing word enable and both strobes on `I0` through `I2`, tie `I3` and `I4` low and `I5` high, and configure the lower and upper halves of `INIT` so `O5` and `O6` each AND the word enable with their respective strobe. Use those outputs as the existing byte-register clock enables and retain synchronous reset priority, the CONFIG reset value, and all write commit and read sampling edges. Keep the seed’s fabric counter and indexed read selector, and review the routed mapping and slack to confirm whether the paired enables save physical LUTs.