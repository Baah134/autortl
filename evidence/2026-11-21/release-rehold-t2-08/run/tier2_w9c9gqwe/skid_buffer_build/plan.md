# PLAN — iteration 2

## Current state assessment

Iteration 1 is the verified incumbent at 7 routed LUTs, 18 FFs, setup WNS of +0.169 ns, and hold WHS of +0.052 ns. The supplied seed has the shared head write enable and paired head muxes, but its routed utilization is unverified. Promote iteration 2 only if it passes the fixed interface, latency, simulation, tool receipt, and routed metric integrity gates, earns evaluator ACCEPT with zero failures, and reports `timing_met=true` with nonnegative setup and hold slack. Compare routed utilization against `(7 LUTs, 18 FFs)` using the same Vivado 2025.2 chip-top flow on `xc7a35tcpg236-1`, with the 10 ns `clk` and fixed zero I/O delays.

## Hypothesis

Using `in_ready` as the shared native clock enable for the tail data and valid registers can eliminate a dedicated write-enable LUT and reach 6 routed LUTs with 18 FFs while meeting timing, though the added load on `in_ready` makes routed slack a key check.

## Instruction for generator

In `skid_buffer_core`, replace the nested `tail_data` and `tail_valid` updates with a shared `in_ready` clock enable: sample `in_data` into the tail payload whenever enabled, and set tail validity on an enabled edge only when `in_valid` and `head_valid` are high and either the tail was already valid or `out_ready` is low. Give synchronous `rst` priority over the tail-valid enable so reset discards the queue even when full and stalled, and preserve the existing head logic, registered outputs, combinational ready rule, and top `// @latency 1`. Use the frozen independent queue testbench unchanged to check that speculative writes to an invalid tail stay unobservable, a full stall preserves both queued words, and a full pop/push promotes the old tail while capturing the new word. Confirm that the testbench also passes empty capture with a minimum one-edge transfer age, all eight payload bits, and reset while occupied.