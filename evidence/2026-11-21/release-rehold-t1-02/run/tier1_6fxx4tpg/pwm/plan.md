# PLAN — iteration 5

## Current state assessment

Iteration 4 is the verified incumbent at 4 LUTs, 1 slice FF, 1 DSP48E1, and 0 BRAM, with routed WNS of +0.414 ns and WHS of +0.273 ns under the fixed 10 ns `clk` chip-top constraints. The seed exposes a single output register, making 4 LUTs and 0 slice FFs a viable objective target if the output register can move into a second DSP48E1 and routed timing still closes. Iteration 2’s DSP subtractor closed timing but used 12 LUTs. The top’s numeric latency remains unknown, and promotion requires the frozen simulation, independent reference, tool exit and receipt checks, valid routed metrics, and nonnegative setup and hold slack.

## Hypothesis

Moving only the output register into a second DSP48E1’s P register should retain the four comparator LUTs and eliminate the last slice FF, with the added DSP routing as the main setup risk.

## Instruction for generator

Replace `pwm_out_reg` with a second DSP48E1 configured to pass its C input through the ALU into `PREG=1`, with all input and control registers bypassed, the P clock enable asserted, the existing `clk` and synchronous active-high `rst` connected to `CLK` and `RSTP`, and `P[0]` driving `pwm_out`. Feed `less[4]` into `C[0]`, tie the remaining C bits low, select C on the Z mux with X and Y zero and arithmetic in add mode, and retain the seed’s accumulator and four `LESS_TABLE` stages so the DSP samples the unsigned comparison of the pre-edge phase and current duty on the original edge. Independently check all 65,536 phase/duty pairs and edge-by-edge traces across reset, release, duty changes, and 255-to-0 wrap, qualifying the checks against equality, extra-cycle, and reset-priority mutants. Leave the numeric top latency unannotated and verify from the retained routed reports that the DSP register survives mapping, the design strictly improves on `(4, 1)`, and `timing_met=true` with WNS and WHS both nonnegative.