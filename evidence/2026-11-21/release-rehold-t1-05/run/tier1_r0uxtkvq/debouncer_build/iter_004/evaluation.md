# EVALUATION — iteration 4
## Contract check

- Interface and edit scope: PASS — `debouncer_top` preserves the exact ports, widths, signedness, and clock. The equivalent logic is inlined within the editable top, and the frozen child remains a separate companion.
- Reset and cycle behavior: PASS — Synchronous active-high reset clears both registers with priority. A matching sample clears the counter and preserves `clean`, including when it reloads the same value at count seven. The eighth consecutive mismatch updates the registered output and wraps the counter to zero.
- Declared latency: PASS — The top declares `// @latency 0` as required. The eighth pre-edge sample sees the old output, and the ninth sees the updated output.
- RTL and resource constraints: PASS — The RTL uses single drivers and nonblocking sequential assignments, with no synthesis initialization. The routed design uses four FFs, zero DSPs, and zero BRAM.
- Fixed flow and testbench: PASS — The retained run uses the frozen testbench, specified Vivado tools, `xc7a35tcpg236-1`, a 10 ns `clk`, and zero chip-top I/O delays.
- Verification and tool receipts: PASS — The authoritative five-rung ladder is ALIVE. All required tools have verified zero exits, simulation emits standalone `TEST PASSED`, and Vivado emits `SYNTH_COMPLETE`.
- Routed metric integrity: PASS — The structured candidate metrics come from the retained reports, with routed timing and utilization taking precedence.
- Setup and hold: PASS — `timing_met=true`, with routed WNS of +0.568 ns and WHS of +0.052 ns.
- Objective improvement: FAIL — Both designs are timing-feasible. The candidate’s `(3 LUTs, 4 FFs)` is worse than the previous best’s `(2 LUTs, 4 FFs)` under `minimize_luts`. The harness records `measured_improvement=false` and `improvement_kind=null`.

## Summary

- Passed: 8 of 9
- Failed: 1 of 9
- Improved over previous best: NO

## Recommendation

REJECT

## Reason

The candidate passes the behavioral and timing gates, but promotion requires a strict lexicographic improvement over the timing-feasible incumbent. Iteration 4 uses one more LUT with the same FF count, so the previous best remains in place.