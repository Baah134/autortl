# PLAN — iteration 3

## Current state assessment

Iteration 1 is the timing-feasible incumbent at 50 routed LUTs and 67 FFs, with +0.471 ns setup WNS and +0.031 ns hold WHS. The original baseline missed setup by 0.430 ns on the path to `in_ready`, so preserve the seed’s registered `full` decode. Iteration 2’s tap-width rewrite met timing but increased routed utilization to 60 LUTs at 67 FFs. Promote iteration 3 only if it uses fewer than 50 routed LUTs, or exactly 50 with fewer than 67 FFs, and passes static and latency checks, the unchanged integration scoreboard, verified tool exits and completion markers, routed metric integrity, and evaluator ACCEPT with zero failed criteria. The fixed Vivado 2025.2 chip-top flow on `xc7a35tcpg236-1` must report `timing_met=true` and nonnegative WNS and WHS at the 10 ns `clk` with zero I/O delays.

## Hypothesis

Mapping only the final FIR addition to one combinational DSP48E1 should reduce routed LUT usage by removing a fabric carry chain while preserving the existing FF count and timing closure.

## Instruction for generator

In `signed_fir4_core`, split `(tap0 - tap1) + (tap2 - tap3)` into two signed 13-bit fabric differences and implement only their final sum in one DSP48E1 with all internal pipeline registers disabled. Sign-extend both differences into the DSP adder and feed its low 13 result bits to the existing `data1` register so the full signed result, including both extrema, is preserved. Keep the accepted-sample history, registered `full` decode, three elastic stages, synchronous reset priority, and registered output hold behavior, with `signed_fir4` last in the unit and its `// @latency 3` annotation intact. Verify the one-DSP mapping in the retained implementation evidence and inspect the routed paths into `data1` for any timing loss from routing through the DSP.