# PLAN — iteration 4

## Current state assessment

The incumbent closes timing at 3 LUTs and 4 FFs, with routed WNS of +0.570 ns and WHS of +0.057 ns. All three trials tied its resource count, including the explicit `LUT6_2` trial, so iteration 4 needs a different packing mechanism. The frozen testbench expects `clean` to stay low throughout its stimulus, so an independent transition check should cover both output directions, interrupted runs and reset on the would-be eighth mismatch. Promotion requires a strict routed `(LUTs, FFs)` improvement, nonnegative setup and hold slack, all fixed verification and receipt gates, and evaluator `ACCEPT` with zero failed criteria.

## Hypothesis

Moving `rst` from the next-state truth tables to a common dedicated `FDRE` synchronous reset will let two `LUT6_2` sites drive all four register inputs with one LUT level and yield a routed `(2 LUTs, 4 FFs)` result.

## Instruction for generator

Replace `u_debouncer` inside `debouncer_top` with three binary count `FDRE`s and one `clean` `FDRE`, all clocked by `clk`, always enabled and wired directly to the same active-high synchronous `rst`; preserve the ports and authoritative `// @latency 0` annotation. Use one `LUT6_2` for the low and middle counter D inputs and a second for the high counter D input and `clean` D input, tying each `I5` high so `O5` and `O6` use independent truth tables over the same five inputs (`noisy`, registered `clean` and the three count bits). Encode zero count on a match and modulo-eight increment on a mismatch, with `clean` holding except when a mismatch at count seven loads `noisy`. Check all 64 combinations of count, `clean`, `noisy` and `rst` against the typed transition rule, and use the unchanged harness to verify that both dual-output LUTs remain packed after routing.