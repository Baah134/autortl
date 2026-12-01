# PLAN — iteration 1

## Current state assessment

The verified `mux4` incumbent passed simulation and routed at 8 LUTs, 8 FFs, and zero DSP48s and BRAMs on `xc7a35tcpg236-1`, with setup WNS of +0.579 ns and hold WHS of +0.052 ns under the fixed 10 ns `clk` chip-top constraints. A 4:1 mux fits in one 7-series LUT6 per output bit, so the incumbent is already at the expected area for a direct mapping, and all eight output bits carry independent registered state. Numeric top latency is unknown, so preserve the source’s edge-by-edge behavior and leave it unannotated. Promote only with evaluator ACCEPT, zero failed criteria, passing static and independent reference checks, successful `xvlog`, `xelab`, and `xsim -runall` with the frozen bench’s exact standalone `TEST PASSED` verdict, successful Vivado exit with `SYNTH_COMPLETE`, and valid retained routed reports showing `timing_met=true`, WNS and WHS both nonnegative, and a strict area gain over `(8 LUTs, 8 FFs)` in lexicographic order.

## Hypothesis

Sharing selector decode across all eight lanes is a low-probability area experiment, since the extra decode logic and fanout can outweigh any packing benefit, and the routed result must beat `(8 LUTs, 8 FFs)` while closing setup and hold.

## Instruction for generator

Replace the selector `case` inside the clocked block with a shared combinational decode that asserts one of three flags for exact matches to `00`, `01`, or `10`, with all flags clear for every other selector value. Use those flags to select the full `a`, `b`, or `c` bus directly, falling through to `d`, and capture the selected bus in the existing `y` register with the same active-high synchronous reset priority. Independently compare against the frozen source at and between rising edges using back-to-back selector changes, distinct full-width data patterns, reset assertion and release, and X/Z selector and selected-data cases. Qualify the reference check with wrong-selection and extra-cycle mutants, and retain any failing traces.