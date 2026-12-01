# PLAN — iteration 1

## Current state assessment

The supplied seed matches the retained incumbent source text. The incumbent passed the frozen integration testbench and closed timing in Vivado 2025.2 on `xc7a35tcpg236-1` at 10 ns, with 6 LUTs, 8 FFs, 0 DSP48s, 0 BRAMs, +0.424 ns routed setup WNS and +0.226 ns routed hold WHS. The chip-top timing gates include pad delay, and the advisory XDCH-2 warning reflects the fixed zero min/max I/O delays. Before promotion, independently check all 256 reachable count values under all four reset/enable combinations against the modulo-256 recurrence, check between-edge stability, and qualify the checks with reset-priority, hold, and upper-carry mutants while retaining failing cases. Require static and interface checks, the top latency check, successful tool exits and receipts, the unchanged testbench’s standalone `TEST PASSED` verdict, `SYNTH_COMPLETE`, and valid retained routed metrics under matching constraints. Promote only with evaluator `ACCEPT`, zero failed criteria, `timing_met=true`, nonnegative routed WNS and WHS, and a strict improvement over `(6 LUTs, 8 FFs)` by LUT count first and FF count second.

## Hypothesis

Mapping the constant increment directly onto two cascaded `CARRY4` primitives can produce five or fewer routed slice LUTs with eight FFs, zero DSP48s and BRAMs, and timing closure at 10 ns.

## Instruction for generator

In `counter8_core`, replace `count_reg + 8'd1` with the XOR outputs of two cascaded 7-series `CARRY4` primitives, feeding each nibble of `count_reg` to the corresponding `S` inputs and tying both `DI` buses low. Set the lower primitive’s `CI` low and `CYINIT` high, connect its final carry output to the upper primitive’s `CI`, and tie the upper `CYINIT` low so the eight XOR outputs implement increment modulo 256. Feed that result into the existing eight-bit register on enabled rising `clk` edges, preserving synchronous active-high reset to zero with priority over enable and holding the state when disabled. Keep the exact `counter8` interface, direct registered output, and top `// @latency 1` annotation, and supply the complete editable unit with the child first and top last.