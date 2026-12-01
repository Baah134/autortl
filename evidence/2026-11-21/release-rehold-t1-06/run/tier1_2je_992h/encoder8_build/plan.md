# PLAN — iteration 1

## Current state assessment

The verified incumbent passed simulation and routed at 6 LUTs, 4 FFs, zero DSP48s and zero BRAM on the `xc7a35tcpg236-1` with a 10.000 ns `clk` in Vivado 2025.2. Full routed WNS is +0.528 ns and WHS is +0.009 ns under the fixed chip-top I/O constraints. The frozen bench checks all 256 requests in both orders, synchronous reset priority and between-edge output hold. Promote only with a lexicographic improvement over `(6 LUTs, 4 FFs)`, nonnegative routed setup and hold slack, `timing_met=true`, valid routed metrics and tool receipts, and evaluator ACCEPT with zero failed criteria. The unchanged bench must produce the standalone `TEST PASSED` verdict after successful compile, elaboration and simulation, synthesis must emit `SYNTH_COMPLETE`, and the independent reference gate still applies.

## Hypothesis

Sharing upper- and lower-nibble summaries in two 7-series `LUT6_2` sites should reduce routed use to five LUTs or fewer with four FFs and at most two LUT levels before the registers, subject to routed setup and hold verification.

## Instruction for generator

Replace the descending `if`/`else` encoder and separate eight-bit `valid` reduction in `priority_encoder8_core` with two nibble summaries, each using one `LUT6_2` to produce an any-request flag and a flag indicating that the highest asserted bit within that nibble has an odd index, with the odd flag clear for an empty nibble. Drive `index[2]` from the upper any flag, drive `index[1]` when either request bit 7 or 6 is set or when the upper nibble is empty and either bit 3 or 2 is set, select the upper odd flag for `index[0]` when the upper nibble is nonempty and the lower odd flag otherwise, and derive `valid` by ORing the two any flags. Feed these functions into the existing four output registers, preserving rising-edge `clk` sampling every cycle, synchronous active-high `rst` priority, both outputs zero on reset or an empty request, between-edge hold, the exact top interface and top `// @latency 1` annotation.