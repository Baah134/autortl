# PLAN — iteration 3
## Current state assessment

Iteration 1 is the verified incumbent at 50 LUTs and 67 FFs, with routed setup WNS of +0.466 ns and hold WHS of +0.015 ns. Its registered `full` flag recovered timing on a design whose baseline failed setup at `in_ready`. Iteration 2 closed timing but the tap-width rewrite increased routed usage to 60 LUTs with the same FF count. Under the fixed 10 ns chip-top flow, retain iteration 3 only if the frozen integration test and independent reference checks pass, tool receipts and routed metrics are valid, setup and hold both close, and the evaluator returns ACCEPT with fewer than 50 LUTs or exactly 50 LUTs and fewer than 67 FFs.

## Hypothesis

Mapping the final 13-bit FIR addition to one combinational DSP48E1 should remove its fabric adder and bring routed LUT usage below 50, with the 67 FF count preserved and DSP-to-`data1` routing as the principal new setup risk.

## Instruction for generator

In the supplied `signed_fir4_core`, keep the signed 13-bit taps and form `tap0 - tap1` and `tap2 - tap3` as signed 13-bit fabric differences. Sign-extend the two differences into the DSP48E1 concatenated A:B operand and C operand, configure it for addition with all internal pipeline registers disabled, and feed the low 13 bits of P to the existing `data1` capture. Preserve `full`-based `in_ready`, accepted-only history, all three elastic slot enables, synchronous reset priority, registered outputs, and the top `// @latency 3` annotation. Use the frozen scoreboard to check both signed extrema, stalls, full-rate replacement, reset, and minimum transfer age, and confirm the routed implementation uses one DSP48E1 and meets whole-design setup and hold.