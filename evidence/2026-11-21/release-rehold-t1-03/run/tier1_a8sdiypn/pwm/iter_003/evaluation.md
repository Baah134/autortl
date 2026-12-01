# EVALUATION — iteration 3
## Contract check

- Interface and parameters: PASS — `pwm` preserves port names, order, directions, widths, and signedness. Neither source declares parameters.
- Reset and cycle behavior: PASS — The synchronous active-high reset retains priority and clears the counter and output register. The counter transition is identical, and the registered output samples the comparison against the pre-edge counter on every non-reset edge.
- Arithmetic and high-bit semantics: PASS — Bit 32 of the 33-bit zero-extended subtraction is set exactly when the unsigned 32-bit counter is less than `duty`.
- Latency annotation: PASS — Authoritative top latency is unknown, so no numeric annotation is required.
- RTL implementation rules: PASS — Signals have single drivers, sequential assignments are nonblocking, and the source contains no synthesis initialization.
- Fixed testbench, tools, and constraints: PASS — The retained evidence identifies the frozen testbench, fixed Vivado tools, `xc7a35tcpg236-1`, and the 10 ns `clk` with zero I/O delays in chip-top mode.
- Deterministic verification: PASS — The standard ladder completed all five rungs alive. Required tool exits were verified as zero, and the candidate logs contain standalone `TEST PASSED` and `SYNTH_COMPLETE` markers.
- Routed metric integrity: PASS — The candidate manifest identifies retained routed timing and utilization reports, and the routed utilization excerpt corroborates the 12-LUT count.
- Timing closure: PASS — `timing_met=true`, setup WNS is +0.008 ns, and hold WHS is +0.303 ns.
- Objective improvement: FAIL — Both designs meet timing. The candidate’s `(12 LUTs, 8 FFs)` is worse than the previous best’s `(7 LUTs, 9 FFs)` under `minimize_luts`. The harness records `measured_improvement=false` and `improvement_kind=null`.

## Summary

- Passed: 9 of 10
- Failed: 1 of 10
- Improved over previous best: NO

## Recommendation

REJECT

## Reason

Iteration 3 passes verification and closes setup and hold timing. The previous best also closes timing, so promotion requires a strict improvement in the LUT-first objective. The candidate adds five LUTs, and its one-FF reduction applies only as a tie-break when LUT counts are equal.