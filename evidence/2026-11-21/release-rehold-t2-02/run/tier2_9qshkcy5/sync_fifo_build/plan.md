# PLAN — iteration 2

## Current state assessment

Iteration 1 is the verified best at 21 LUTs and 26 FFs, with routed setup WNS of −0.127 ns and hold WHS of +0.148 ns. The advisory trial also failed setup, with a path from `occupancy_reg[1]` through a LUT3 and OBUF to `in_ready`. At full occupancy, `in_ready` must follow `out_ready` between clock edges, so the timing target is the occupancy decode feeding that combinational path. Compare retained post-route reports under the fixed 10 ns `clk` and zero I/O delays, checking both the register-to-`in_ready` and `out_ready`-to-`in_ready` paths. Promotion requires evaluator ACCEPT with zero failed criteria, successful tool receipts, the frozen independent testbench’s standalone `TEST PASSED`, `SYNTH_COMPLETE`, and valid routed metrics. Nonnegative WNS and WHS with `timing_met=true` qualify as timing recovery. An infeasible result qualifies only as timing progress if setup WNS strictly improves and hold WHS stays within the harness tolerance. Once both designs are feasible, compare LUTs first and FFs second.

## Hypothesis

Registering the full predicate alongside the existing occupancy counter should replace the LUT3 readiness decode with a two-input OR fed by a dedicated FF, shortening the routed path enough to recover 0.127 ns at an expected cost of one control FF.

## Instruction for generator

In `sync_fifo_core`, replace the `occupancy < CAPACITY` term of `in_ready` with the inverse of a registered `full` flag, keeping `out_ready` as the other direct input to the combinational OR. Clear `full` on synchronous reset or a pop-only edge, set it on a push-only edge whose pre-edge occupancy is `DEPTH-1`, and hold it otherwise, including during simultaneous push and pop at full capacity. Keep the occupancy counter and registered payload slots, preserve the unconditional child instance and top `// @latency 1`, and add no pipeline stage. Check the invariant that `full` equals occupancy at capacity across `DEPTH=1..8`, especially depth-one replacement and full release and re-stall, while preserving reset priority, stall stability, full-width FIFO ordering, and the one-cycle minimum transfer age.