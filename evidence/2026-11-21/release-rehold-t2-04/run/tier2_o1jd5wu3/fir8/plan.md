# PLAN — iteration 5
## Current state assessment

Iteration 2 is the verified incumbent at 6.667 ns on `xc7a35tcpg236-1`. It uses eight DSP48E1s, zero slice LUTs and FFs, and zero BRAM, with +4.725 ns register-to-register WNS and +0.479 ns WHS. Iterations 3 and 4 tied its setup slack, so iteration 5 needs a strict timing gain. The routed evidence identifies DSP48E1 register endpoints, but the supplied excerpts do not establish how much of the incumbent path delay is recoverable through routing. `TIMING-18` reflects the fixed out-of-context I/O boundary, where the data ports are unconstrained.

## Hypothesis

A distinct harness-owned post-route `Explore` physical optimization pass could improve setup slack above +4.725 ns by reducing routing delay on the limiting DSP48E1 path, provided the path has recoverable routing delay and hold remains nonnegative.

## Instruction for generator

Reuse the seed’s signed `q` capture and `s7`–`s1`/`y_reg` multiply-add recurrence verbatim, preserving `// @latency 1`, synchronous reset priority, registered output, and every independent coefficient override. Use the harness-owned post-route physical optimization pass as the sole change, with the fixed device, clock and constraints, and confirm from retained scripts that the pass is distinct from iteration 4 before running the trial. Keep the frozen testbench and require successful tool exits, standalone `TEST PASSED`, `SYNTH_COMPLETE`, and independent edge-by-edge direct-form checks with distinct signed taps, full-width overflow and midstream reset, retaining failures and checking that the reference rejects tap-order, truncation and extra-cycle mutants. Promote only with final evaluator `ACCEPT` and zero failed criteria, valid routed metrics and receipts, `timing_met=true`, nonnegative setup and hold slack, and a strict gain over +4.725 ns using register-to-register WNS when both values are finite or full WNS for both otherwise.