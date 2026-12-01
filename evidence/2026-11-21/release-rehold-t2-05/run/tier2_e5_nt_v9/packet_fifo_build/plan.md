# PLAN — iteration 3

## Current state assessment

Iteration 2 is the timing-feasible incumbent at 26 LUTs, 14 FFs, +0.298 ns setup WNS and +0.093 ns hold WHS. The frozen baseline’s failing path ran from the read pointer through distributed RAM to an output pad. The generation seed drives the payload ports from a registered head, and the supplied path excerpt identifies only the baseline path. Promote iteration 3 only with fewer than 26 routed LUTs or with 26 LUTs and fewer than 14 FFs, under the same 10 ns `clk` and zero I/O delays, with `timing_met=true`, nonnegative routed WNS and WHS, valid reports and receipts, and evaluator ACCEPT with zero failed criteria. The static, compile, elaboration and frozen independent simulation gates remain mandatory, including successful tool exits, standalone `TEST PASSED` and `SYNTH_COMPLETE`.

## Hypothesis

Separating the head register’s shared clock enable from its payload mux select can reduce control LUTs by keeping handshake logic off the select net that fans out across the nine default-width tuple bits, while preserving timing closure without additional FFs, DSP48s or BRAM.

## Instruction for generator

In `packet_fifo_core`, replace the registered head’s `promote_tail`-then-`load_input` update with one shared clock enable and a two-input tuple mux selected solely by `has_tail_tuple`, selecting `tail_front` when set and `input_tuple` otherwise. Enable the head on a non-reset edge when an empty FIFO accepts input, or when a valid head retires and either a tail tuple exists or an input is accepted on that edge. Keep the occupancy flags, tail write and pointer logic, and depth-one branch, and check that a stalled head holds while full simultaneous pop/push captures the old tail front even when its slot is written on the same edge. Keep the fixed wrapper and live core interface, the top’s `// @latency 1`, synchronous reset priority, and the one-edge minimum transfer age across the supported widths and depths.