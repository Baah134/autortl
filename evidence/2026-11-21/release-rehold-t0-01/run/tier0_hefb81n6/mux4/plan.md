# PLAN — iteration 1

## Current state assessment

The verified `mux4` incumbent passes simulation and closes timing on `xc7a35tcpg236-1` in the 10 ns `clk` chip-top flow, with +0.579 ns setup WNS, +0.052 ns hold WHS, 8 LUTs, 8 FFs, and zero DSP48s or BRAMs. Its area already matches the direct mapping of one six-input LUT and one synchronous-reset FF per output bit, so the expected result is an area tie. Top numeric latency is unknown and requires no annotation. The frozen testbench checks four fixed values after two edges per selection, so independently check all eight bits on consecutive edges, including reset assertion and release, output stability between edges, and the plain `case` default. Qualify the reference check with swapped-input and extra-cycle mutants and retain any failing traces. Promote only with evaluator ACCEPT, zero failed criteria, successful tool receipts and static/interface checks, the exact standalone `TEST PASSED` verdict, `SYNTH_COMPLETE`, and valid retained routed metrics under the same constraints showing `timing_met=true`, nonnegative WNS and WHS, and fewer than 8 LUTs or 8 LUTs with fewer than 8 FFs. The baseline Vivado run took about 453 seconds.

## Hypothesis

A balanced two-level 2:1 mux expression should collapse into one LUT6 per output bit and retain eight FFs with no DSP48 or BRAM use, so an 8-LUT routed result would confirm the expected mapping and leave the incumbent in place.

## Instruction for generator

Replace the four-way data selection inside the non-reset branch with a balanced selection that uses `sel[0]` within the `a`/`b` and `c`/`d` pairs and `sel[1]` between pairs. Use exact matching and route any selector containing X or Z to `d`, preserving the original plain `case` behavior. Keep the module interface and existing eight-bit `y` register, with the active-high synchronous reset taking priority on each rising edge of `clk` and the selected byte captured on that same edge. Leave the top latency unannotated and use the existing register stage.