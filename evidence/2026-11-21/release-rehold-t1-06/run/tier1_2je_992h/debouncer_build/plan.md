# PLAN — iteration 4

## Current state assessment

Iteration 3 is the timing-feasible incumbent at 2 LUTs and 4 FFs, with routed WNS of +0.580 ns and WHS of +0.116 ns. Both earlier binary-counter trials routed at 3 LUTs and 4 FFs, so another fabric-only rewrite offers little reason to expect a gain. Eight distinguishable mismatch ages for each `clean` value require 16 logical states, making a one-LUT implementation with four state FFs the practical target. The frozen testbench expects `clean` to stay low throughout, so independent checks must cover both output transitions.

## Hypothesis

A combinational DSP48E1 adder can update the packed count and output state using one dual-output LUT for control, targeting 1 routed LUT, 4 FFs, 1 DSP48 and 0 BRAM while closing setup and hold under the fixed 10 ns chip-top constraints.

## Instruction for generator

In `debouncer_top`, replace `gray_count`, `terminal_count`, `count_d`, and `clean_d` with a four-bit state whose MSB directly drives registered `clean` and whose low three bits hold the binary mismatch age, and use an unpipelined DSP48E1 to add the one-bit mismatch to that state. Use one `LUT6_2` to produce mismatch (`noisy` XOR `clean`) and the low-bit synchronous clear (`rst` OR match), and clear the MSB synchronously with `rst` alone so a match holds `clean` and the eighth mismatch wraps the age and toggles `clean` on the same rising edge. Preserve the exact interface, `clk`, `// @latency 0`, and frozen companion, and check all reachable state/input transitions against the typed reference, including reset at terminal age, interrupted runs, and seventh- and ninth-sample mutants. Require successful tool receipts, the unchanged bench’s standalone `TEST PASSED`, `SYNTH_COMPLETE`, valid retained routed reports, and final evaluator ACCEPT with zero failures, and promote only when `timing_met=true`, WNS and WHS are nonnegative, and the measured `(LUTs, FFs)` tuple is strictly below `(2, 4)`.