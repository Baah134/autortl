# PLAN — iteration 1

## Current state assessment

The verified incumbent passes simulation and closes timing with 6 LUTs, 4 FFs, zero DSP48s and zero BRAMs. Routed setup WNS is +0.528 ns and hold WHS is +0.009 ns on the xc7a35tcpg236-1 at a 10 ns `clk` period, with chip-top I/O delays included in the timing analysis. The seed uses a descending priority chain and a separate valid reduction. The frozen testbench independently checks all 256 request values in both orders, reset priority and between-edge output stability. Promote only after static interface and latency checks, successful `xvlog`, `xelab`, `xsim -runall` and Vivado exits, the standalone `TEST PASSED` verdict, `SYNTH_COMPLETE`, all independent reference checks, valid routed metrics and receipts, and evaluator `ACCEPT` with zero failed criteria. Under matching constraints, require `timing_met=true`, nonnegative setup and hold slack, and either fewer than 6 LUTs or 6 LUTs with fewer than 4 FFs.

## Hypothesis

Factoring the priority chain into five LUT functions with at most two LUT levels before the existing registers will reduce routed use to 5 LUTs and 4 FFs while preserving setup and hold closure.

## Instruction for generator

In `priority_encoder8_core`, replace the `next_index` priority chain and independent valid reduction with five combinational functions sized for 7-series LUTs. Use a four-input reduction of requests 7–4 for `index[2]` and share it with the valid function, which ORs it with requests 3–0. Compute the low group's odd-winner flag from requests 3–1, then compute `index[0]` from requests 7–4 and that flag, selecting the upper group's odd-winner result whenever the upper group is nonempty, and compute `index[1]` in one LUT from requests 7–2, selecting requests 7 or 6 for a nonempty upper group and requests 3 or 2 otherwise. Feed these functions into the existing four rising-edge registers with synchronous active-high reset taking priority, preserving zero index for an empty request, valid for every nonzero request including bit 0 alone, one sample per cycle, between-edge hold, and the exact `priority_encoder8` interface and `// @latency 1` annotation.