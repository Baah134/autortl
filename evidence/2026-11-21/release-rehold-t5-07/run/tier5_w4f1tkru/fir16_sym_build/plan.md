# PLAN — iteration 7
## Current state assessment

Iteration 3 remains the timing-feasible incumbent at 17 LUTs, 269 FFs, 10 DSP48E1s, zero BRAM and +0.358 ns setup WNS. Iterations 4–6 closed timing and tied the incumbent’s LUT and FF counts. Their results do not establish a separate measurement for the generation seed. Promotion requires static, interface and latency checks, independent verification with the frozen testbench, successful tool exits, standalone `TEST PASSED`, `SYNTH_COMPLETE`, valid routed reports and receipts, `timing_met=true`, nonnegative setup and hold slack, and a strict improvement over `(17, 269)` with evaluator ACCEPT and zero failed criteria. Compare under the fixed Vivado 2025.2 out-of-context flow on `xc7a35tcpg236-1` at 6.667 ns. TIMING-18 reflects the unconstrained block I/O, so routed slack covers internal timing only.

## Hypothesis

Moving slot 5’s saturation selection and output register into one additional DSP48E1 should reduce slice LUTs by replacing the per-bit muxes with shared overflow decode, with routed setup most sensitive to the new slot-4-to-DSP control path.

## Instruction for generator

Replace the `sample5` saturation ternary and fabric register in `fir16_sym_core` with one DSP48E1 whose P register implements the existing slot-5 data register, with its input and control registers disabled. With the ALU in add mode and Y and carry-in zero, use `overflow4` to select zero-extended `rounded4[15:0]` through Z from C with X zero, or the zero-extended rail through X from A:B with Z zero, using `rounded4[16]` to form `0x8000` or `0x7FFF`. Drive `out_sample` from P’s low 16 bits, enable P only when `!rst && ready5 && v4`, and preserve the existing ready and valid logic, synchronous history reset, accepted-sample arithmetic, and top `// @latency 5` declaration. Check both saturation boundaries and rounding ties against the frozen direct-form reference, including full stalls, bubble collapse, reset with pending samples, and off-edge reset pulses, then inspect routed utilization and the paths into the DSP’s select and clock-enable inputs.