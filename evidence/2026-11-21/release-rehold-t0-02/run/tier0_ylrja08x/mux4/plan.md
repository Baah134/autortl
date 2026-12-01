# PLAN — iteration 1
## Current state assessment

The supplied `mux4` seed matches the measured baseline. It passes the frozen testbench and closes timing in Vivado 2025.2 on `xc7a35tcpg236-1` at a 10 ns `clk` period, with routed WNS of +0.579 ns and WHS of +0.052 ns, using 8 LUTs, 8 FFs, and zero DSP48s or BRAMs. Numeric top latency is unknown, so the top remains unannotated while `y` continues to update on each rising edge with synchronous reset taking priority. The frozen testbench checks all four binary selections after two edges, leaving same-edge capture, reset priority, and high-bit behavior to independent checks.

## Hypothesis

A shared select decode driving three dedicated CARRY4 mux stages per output bit can trade eight carry chains for fewer than eight routed LUTs while retaining eight output FFs and nonnegative setup and hold slack.

## Instruction for generator

Replace the clocked data-selection `case` with a shared plain `case` decode and one CARRY4 per output bit, seeding each chain with the corresponding `d` bit, using `a`, `b`, and `c` on the first three data inputs, and taking the third carry output. Configure the shared controls to replace the incoming carry only at the stage matching an exact `sel` value of 0, 1, or 2, so all stages pass `d` for the original default, including X/Z selectors in simulation. Feed the result into the existing `y` register with its reset branch intact, and independently compare edge-by-edge behavior against the frozen source for back-to-back selections, all eight data bits, reset assertion and release, and X/Z propagation through the primitive model. Promote only with evaluator ACCEPT and all deterministic gates passing, including successful tool receipts, the frozen bench’s standalone `TEST PASSED`, `SYNTH_COMPLETE`, and valid matched chip-top routed reports with `timing_met=true`, WNS and WHS both nonnegative, and a lexicographic improvement over `(8 LUTs, 8 FFs)`.