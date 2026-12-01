# PLAN — iteration 4

## Current state assessment

The verified incumbent uses 3 LUTs and 4 FFs and closes timing on the xc7a35tcpg236-1 at 10 ns, with routed setup WNS of +0.570 ns and hold WHS of +0.057 ns. Iterations 1–3 passed verification and tied the incumbent on area. The frozen testbench never expects `clean` to go high, so independently check all 16 post-reset logical states against the typed reference for every binary `rst` and `noisy` combination, including reset at count seven and the eighth mismatch in both directions. Promote only with a strict routed `(LUTs, FFs)` improvement, final evaluator ACCEPT, and all deterministic gates satisfied, including verified tool exits, standalone `TEST PASSED`, `SYNTH_COMPLETE`, valid routed receipts and metrics, `timing_met=true`, and nonnegative setup and hold slack under the fixed chip-top flow.

## Hypothesis

Packing shift feedback and terminal decode into one `LUT6_2` and putting the shared count clear in a second LUT can route at 2 LUTs and 4 FFs, with one LUT level per control path.

## Instruction for generator

Replace `u_debouncer` only inside `debouncer_top` with three `FDRE` shift-state bits and one `FDRE` driving registered `clean`, preserving the scalar unsigned ports `clk`, `rst`, `noisy`, and `clean` and the authoritative `// @latency 0` annotation. Encode counts zero through seven as `000 → 001 → 011 → 111 → 110 → 101 → 010 → 100`, shifting left and appending the feedback bit, with `100` advancing to `000`. Explicitly pack the feedback bit and the `100` terminal decode into the two outputs of one `LUT6_2`, using the three state bits as shared inputs and tying `I5` high so each output has its own truth table. Use the second LUT to drive all three count registers’ synchronous clear on `rst` or a matching sample, and drive the `clean` register’s D from `noisy`, its synchronous reset from `rst`, and its CE directly from the terminal decode, since a terminal match reloads the value already held.