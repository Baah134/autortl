# PLAN — iteration 1

## Current state assessment

The verified incumbent passes simulation and closes timing in Vivado 2025.2 on `xc7a35tcpg236-1` with a 10 ns `clk`, using 6 LUTs, 8 FFs, and zero DSP48s and BRAMs. Routed WNS is +0.424 ns and WHS is +0.226 ns under the fixed chip-top I/O constraints, so promotion requires a strict lexicographic improvement over (6 LUTs, 8 FFs). Run the unchanged integration testbench and require successful tool exits, standalone `TEST PASSED`, `SYNTH_COMPLETE`, valid routed reports and receipts, and final `ACCEPT` with zero failed criteria. Independently compare all 256 states under all four reset/enable combinations against the modulo-256 transition rule, qualify the check with reset-priority and carry-boundary mutants, and retain failing cases. Require `timing_met=true` with nonnegative routed WNS and WHS.

## Hypothesis

Sharing the carry into bit 4 and packing adjacent next-state functions into four `LUT6_2` primitives can reduce routed usage to 5 LUTs with 8 FFs, zero DSP48s and BRAMs, and setup and hold closure.

## Instruction for generator

In `counter8_core`, replace the eight-bit `+ 1` expression with per-bit toggle logic that inverts bit 0 and XORs each higher bit with the AND of all lower bits. Compute the AND of bits 0–3 once and reuse it for bits 4–7, packing next-state pairs 0/1, 2/3, 4/5 and 6/7 into four `LUT6_2` primitives with `I5` tied high so each pair can use independent functions of up to five shared inputs. Keep the eight output bits registered on rising `clk` edges with synchronous active-high `rst` clearing all bits even when `enable` is high, and preserve hold when both controls are low. Preserve the exact `counter8` interface and top `// @latency 1` annotation.