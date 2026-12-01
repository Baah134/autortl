# PLAN — iteration 4

## Current state assessment

Iteration 1 remains the verified incumbent at 2 routed LUTs and 4 FFs, with setup WNS of +0.577 ns and hold WHS of +0.213 ns. Iterations 2 and 3 passed verification and timing but each routed at 3 LUTs and 4 FFs. With the three-bit count and registered `clean` required, iteration 4 targets 1 routed LUT and 4 FFs under the fixed 10 ns chip-top constraints.

## Hypothesis

A single `CARRY4` can produce both the modulo-eight increment and the terminal-count enable, leaving one LUT for the counter’s synchronous clear.

## Instruction for generator

In `debouncer_top`, replace the seed’s `count_next` equations with a `CARRY4` configured to add one to the three-bit count, using its low three sum outputs as the inputs to three always-enabled `FDRE`s and clearing them synchronously when `rst` is high or `noisy` equals `clean`. Replace `clean_next` with a fourth `FDRE` that takes `noisy` on its data input, uses the carry out of the third bit as its enable, and gives synchronous `rst` priority, so a matching sample at count seven merely reloads the current value. Keep the exact interface and `// @latency 0`, and check all 64 combinations of count, `clean`, `noisy`, and `rst` against the typed transition rules, including both update directions and the eighth and ninth pre-edge observations. Use the frozen testbench and fixed flow, and promote only if all deterministic gates pass, verified logs contain standalone `TEST PASSED` and `SYNTH_COMPLETE`, and retained routed reports confirm fewer than 2 LUTs with `timing_met=true` and nonnegative WNS and WHS.