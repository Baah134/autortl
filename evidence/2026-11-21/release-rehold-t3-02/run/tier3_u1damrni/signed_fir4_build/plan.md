# PLAN — iteration 3

## Current state assessment

Iteration 1 is the timing-feasible incumbent at 50 LUTs and 67 FFs, with routed WNS of +0.337 ns and WHS of +0.144 ns. Its registered `full` flag addressed the baseline’s −0.430 ns setup violation on `in_ready`, and the generation seed includes that structure. Iteration 2’s narrower intermediates closed timing but increased usage to 60 LUTs at 67 FFs. At the fixed 10 ns `clk` and zero I/O delays on `xc7a35tcpg236-1`, promote iteration 3 only if retained routed reports confirm `timing_met=true`, nonnegative setup and hold slack, and either fewer than 50 LUTs or 50 LUTs with fewer than 67 FFs. Promotion also requires the static and top latency checks, successful tool exits, the frozen independent integration scoreboard’s standalone `TEST PASSED`, `SYNTH_COMPLETE`, valid receipts and metrics, and evaluator `ACCEPT` with zero failed criteria.

## Hypothesis

Moving the final FIR addition and its existing stage-1 payload register into one DSP48E1 should remove the fabric LUTs and CARRY4 resources for that addition, with routed timing dependent on placement and routing to and from the DSP column.

## Instruction for generator

In `signed_fir4_core`, keep the seed’s signed 13-bit `term0` through `term3` arithmetic and pair differences, then replace the final addition in `fir_result` and the fabric `data1` register with one DSP48E1 configured to add the two sign-extended differences on its A:B and C inputs, using only PREG and taking its low 13 bits as stage-1 data. Enable PREG on `ready1 && in_valid && !rst` and keep its reset inactive to match the seed’s stage-1 payload hold. Preserve registered `full`, accepted-only history, synchronous reset priority, all three elastic slot transitions, and registered outputs, including stable valid data under stalls, full retire-and-replace throughput, and minimum transfer age 3. Keep the parameterless `signed_fir4` interface and top `// @latency 3`, and use the frozen scoreboard to check both signed extrema, accepted-sample history, stalls, and on-edge and off-edge reset behavior.