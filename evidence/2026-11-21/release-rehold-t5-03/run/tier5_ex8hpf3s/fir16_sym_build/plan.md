# PLAN — iteration 7

## Current state assessment

The verified incumbent closes timing at 17 LUTs, 245 FFs, 11 DSP48s and 0 BRAMs, with setup WNS of +1.265 ns. Those measurements belong to the incumbent. Iterations 4–6 passed verification and timing, but iteration 4 added two LUTs and iterations 5 and 6 tied the incumbent. The seed still stores 240 bits of sample history in resettable registers, making the history tail a concrete target for the FF tie-break. TIMING-18 reflects the unconstrained data ports in the fixed 6.667 ns out-of-context flow, where routed setup and hold cover internal clocked paths. Promotion requires the frozen independent checker, all static, tool-exit, verdict and routed-report integrity gates, `timing_met=true` with nonnegative WNS and WHS, and final `ACCEPT` with zero failed criteria and a routed tuple strictly below `(17 LUTs, 245 FFs)`.

## Hypothesis

Moving the last 16-bit history word into one DSP48E1 P register can remove 16 slice FFs without adding a LUT, with a routed target of at most 17 LUTs and 229 FFs and the main timing risk on the path from the DSP P output to tap 0’s pre-adder.

## Instruction for generator

In `fir16_sym_core`, replace only the reset and shift assignments for `history[14]` with a DSP48E1 that passes sign-extended `history[13]` from the unregistered C input through the ALU into `PREG=1`, and feed the signed low 16 bits of P to tap 0. Drive `RSTP` directly with synchronous active-high `rst` and reuse the history advance enable for `CEP` so the tail clears on reset, captures the old `history[13]` on acceptance, and holds through bubbles and stalls. Preserve the signed FIR arithmetic, rounding and saturation, all five elastic slots, the registered stalled output, the five-cycle minimum transfer age, and the top `// @latency 5` annotation. Use the unchanged frozen direct-form checker to verify the candidate and qualify a separate mutant that feeds the tail from `history[12]`, retaining its valid-payload failure evidence.