# PLAN — iteration 2

## Current state assessment

Iteration 1 is the verified incumbent at 11 routed LUTs and 18 FFs, down from 12 LUTs and 18 FFs in iteration 0. It passed the frozen independent queue test over 893 checked cycles and closed timing at +0.146 ns setup WNS and +0.008 ns hold WHS. Those measurements belong to the incumbent, and the supplied generation seed has no independently established routed count. Promotion requires fewer than 11 routed LUTs, or 11 with fewer than 18 FFs, after all static, simulation, tool receipt, routed metric integrity, and evaluator gates pass under the fixed 10 ns `clk` chip-top flow, with `timing_met=true` and nonnegative setup and hold slack.

## Hypothesis

Packing the FIFO control into three `LUT6_2` cells should bring the candidate below 11 routed LUTs at 18 FFs by collapsing intermediate handshake logic and sharing LUTs across control outputs, with the incumbent’s 8 ps hold slack making post-route hold the main risk.

## Instruction for generator

In `skid_buffer_core`, replace the cascaded `push`, `pop`, `full_pop`, `head_write`, and `tail_write` decode and the flag-update expressions with three explicit `LUT6_2` pairs driven directly by the current `full` and `out_valid` flags, `in_valid`, `out_ready`, and `rst` as needed. Pair next `out_valid` with next `full`, pair the reset-gated head and tail write enables, and pair combinational `in_ready` with the `full_pop` head-mux select, using the lower and upper truth-table halves for independent O5 and O6 functions with I5 tied high. Keep the seed’s four two-bit head mux groups and both eight-bit payload registers, and drive the flags from the paired next-state outputs so reset clears occupancy synchronously and disables both payload writes at the reset edge. Preserve the top interface and `// @latency 1`, and check all three occupancies across every valid, ready, and reset combination, including empty capture, full pop/push, stalled output stability, and reset while occupied, with payload comparisons limited to valid cycles.