# PLAN — iteration 1
## Current state assessment

The supplied seed matches the retained baseline source. The baseline passed the frozen integration testbench and routed in Vivado 2025.2 on `xc7a35tcpg236-1` with 6 LUTs, 8 FFs, zero DSP48s and BRAMs, setup WNS of +0.424 ns and hold WHS of +0.226 ns under the 10 ns `clk` and fixed zero I/O delays. The incumbent is timing-feasible, so promotion requires a strict routed improvement over `(6 LUTs, 8 FFs)` and all deterministic gates: static interface and latency checks, successful tool exits, the exact standalone `TEST PASSED` verdict from the unchanged testbench, `SYNTH_COMPLETE`, intact routed reports and receipts, `timing_met=true`, nonnegative setup and hold slack, and evaluator ACCEPT with zero failed criteria. No candidate has been tried, and the retained excerpts do not establish the baseline’s exact LUT packing.

## Hypothesis

Packing adjacent increment functions into four `LUT6_2` primitives and sharing one lower-nibble carry decode should route at 5 LUTs and 8 FFs with zero DSP48s and BRAMs, with the upper bits traversing at most two LUT levels before their registers.

## Instruction for generator

Replace the `count_reg + 8'd1` expression in `counter8_core` with four `LUT6_2` primitives, one per adjacent bit pair, using O5 and O6 as independent functions of up to five shared inputs with I5 tied high. Each output XORs its current bit with the condition that every lower bit is high, with bit 0 always toggling on an enabled increment and bits 4–7 sharing one four-input lower-nibble AND. Feed the existing eight count registers with these functions, using `enable` as the register clock enable and synchronous active-high `rst` with priority, and preserve the registered top output, exact interface, and top `// @latency 1`. Independently check all 256 count states under all four reset/enable combinations against the modulo-256 transition model, including `0x7F` to `0x80` and `0xFF` to `0x00`, and qualify the check with a broken carry and an enable-over-reset mutant while retaining failing cases.