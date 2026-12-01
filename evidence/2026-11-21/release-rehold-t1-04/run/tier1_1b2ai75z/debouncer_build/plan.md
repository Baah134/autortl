# PLAN — iteration 2

## Current state assessment

The verified incumbent uses 3 LUTs and 4 FFs, with routed setup WNS of +0.570 ns and hold WHS of +0.057 ns. Iteration 1 passed verification and timing but tied the incumbent on both resource counts. Iteration 2 targets 2 routed LUTs and 4 FFs under the fixed 10 ns chip-top flow. The frozen testbench expects `clean` to stay low throughout, so an independent state-transition check is needed to verify the eighth-sample update in both directions.

## Hypothesis

Moving synchronous reset to the four FDRE reset pins leaves at most five shared inputs per pair of next-state functions, so two 7-series LUT6_2 primitives can implement the debouncer in 2 LUTs with 4 FFs.

## Instruction for generator

In `debouncer_top`, replace `u_debouncer` with four always-enabled FDREs clocked by `clk` and synchronously cleared by `rst`, preserving the interface, the direct registered `clean` output, and `// @latency 0`; leave the frozen `debouncer` source intact. Use one LUT6_2 for the low and middle counter next-state bits with `noisy`, `clean`, and the low two counter bits as inputs, and a second LUT6_2 for the high counter bit and `clean` next state with `noisy`, `clean`, and all three counter bits as inputs, tying I5 high on both to select independent O5 and O6 truth tables. Program the counter outputs to clear on a matching sample and increment modulo eight on a differing sample, and program `clean` to change only when that differing sample arrives at count seven. Check all 64 combinations of logical state, `noisy`, and `rst` against the typed transition rules, including reset at count seven, then require the unchanged harness to pass compilation and primitive elaboration, emit standalone `TEST PASSED` and `SYNTH_COMPLETE` with successful exits, and retain valid routed evidence with `timing_met=true`, nonnegative WNS and WHS, and a resource tuple strictly below `(3, 4)` before promotion.