# PLAN — iteration 1

## Current state assessment

The verified incumbent passes integration simulation and routes with 6 LUTs, 8 FFs, no DSP48s or BRAM, +0.424 ns setup WNS and +0.226 ns hold WHS on the xc7a35tcpg236-1 at a 10 ns `clk` period. Register-to-register WNS is +7.413 ns, so the full chip-top timing check, which includes pad delays, has less margin than the internal feedback path. The frozen testbench checks wraparound, disabled hold, reset priority from a nonzero count, and output stability before the rising edge. Promote only with final `ACCEPT`, zero failed criteria, a strict routed improvement over `(6 LUTs, 8 FFs)`, and all static, simulation, independent reference, tool receipt and routed metric gates passing, including `timing_met=true` and nonnegative full setup and hold slack under the fixed constraints.

## Hypothesis

A shared low-nibble carry and four dual-output LUTs can reduce the incrementer to five routed LUTs while retaining eight FFs and closing setup and hold timing.

## Instruction for generator

In `counter8_core`, replace the `count_reg + 8'd1` increment with four `LUT6_2` bit pairs for bits 0–1, 2–3, 4–5 and 6–7, plus one LUT that detects when bits 0–3 are all ones. For each pair, compute each next bit by XORing the current bit with its carry-in, using constant one for bit 0, lower-bit ANDs for bits 1–3, and the shared low-nibble carry ANDed with any intervening upper bits for bits 4–7. Keep `counter8` and its `// @latency 1` annotation, and retain the eight rising-edge count registers with synchronous active-high reset to zero taking priority over enable, disabled hold, and modulo-256 wraparound. Independently check all 256 count states under all four reset and enable combinations against the typed transition, use qualified mutants for carry, hold and reset-priority faults, and retain any failing vectors.