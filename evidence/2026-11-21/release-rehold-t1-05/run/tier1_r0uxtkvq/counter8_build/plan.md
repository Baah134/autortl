# PLAN — iteration 1

## Current state assessment

The retained baseline matches the supplied `counter8` seed and passed the frozen integration simulation. In Vivado 2025.2 on `xc7a35tcpg236-1` at 100 MHz, it routes at 6 LUTs, 8 FFs, zero DSP48s and zero BRAMs, with +0.424 ns setup WNS and +0.226 ns hold WHS including the fixed chip-top I/O delays. Register-to-register setup slack is +7.413 ns. No prior candidate has been evaluated, and the retained excerpts leave the exact incrementer mapping unconfirmed. Promote only with final `ACCEPT`, zero failed criteria, passing static/interface and top latency checks, successful tool exits, the exact standalone `TEST PASSED` verdict from the unchanged testbench, `SYNTH_COMPLETE`, and valid routed report and receipt evidence showing `timing_met=true`, nonnegative WNS and WHS, and fewer than 6 LUTs or 6 LUTs with fewer than 8 FFs under matching constraints.

## Hypothesis

Driving `enable` into an explicit two-`CARRY4` incrementer should reduce routed LUT use below 6 with 8 FFs and zero DSP48s or BRAMs, because the dedicated carry and XOR logic can implement both increment and hold while the FFs handle synchronous reset.

## Instruction for generator

In `counter8_core`, replace the conditional `count_reg + 8'd1` update with two cascaded `CARRY4` primitives, driving each `S` input from its corresponding current count bit and tying each `DI` input low. Feed `enable` into the low block's `CYINIT` with its `CI` low, connect the low block's final carry to the high block's `CI` with high-block `CYINIT` low, and drive eight `FDRE` data inputs directly from the eight XOR outputs. Tie each `FDRE` clock enable high, connect `rst` to its synchronous reset, and drive `count` directly from the registered outputs, preserving reset priority, modulo-256 wrap, disabled hold, one update per rising `clk` edge, and the exact `counter8` interface and `// @latency 1` annotation. Independently check all 256 current states against all four reset/enable combinations and check output stability between edges, qualify the checks with reset-priority, disabled-hold and broken-cascade mutants, and retain any failing cases.