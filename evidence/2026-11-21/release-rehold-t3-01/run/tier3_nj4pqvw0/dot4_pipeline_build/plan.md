# PLAN — iteration 1

## Current state assessment

The supplied seed matches the retained baseline source and uses four fabric multipliers, two registered pair sums, and a registered merge. The verified incumbent passes simulation and routes at 100 MHz on `xc7a35tcpg236-1` with 325 LUTs, 52 FFs, zero DSPs or BRAM, +0.087 ns setup WNS, and +0.202 ns hold WHS. The +7.022 ns register-to-register WNS leaves the pad-inclusive paths as the timing risk for this iteration. Keep Vivado 2025.2, chip-top mode, and the fixed zero I/O delays. The top’s declared numeric latency is `UNKNOWN`, so its missing annotation does not block acceptance. Promotion requires evaluator `ACCEPT` with zero failed criteria, all deterministic gates, and either fewer than 325 routed LUTs or 325 LUTs with fewer than 52 FFs.

## Hypothesis

Mapping each pair’s multiply-add to a two-DSP48E1 cascade should reduce routed LUTs below 325 while preserving setup and hold closure at 100 MHz, with four DSP48E1s and zero BRAM expected.

## Instruction for generator

In `dot4_pair01` and `dot4_pair23`, replace the two 16-bit fabric products, the 17-bit fabric adder, and `sum_reg` with two cascaded DSP48E1s per pair, zero-extending every unsigned operand into the signed multiplier inputs and configuring the second slice to add its product to the first slice’s product via `PCOUT` to `PCIN`. Bypass the input and multiplier registers and the first slice’s P register, then use the second slice’s P register as the existing pair-stage register with an always-enabled clock enable and synchronous active-high `rst`, taking all 17 result bits. Preserve the exact top interface and leave its numeric annotation absent, retain `dot4_merge` as an unconditional live instance with its registered 18-bit sum over the full unsigned 17-bit input domain, and preserve one sample per edge, the first released edge’s zero result, and off-edge hold behavior. Run the frozen testbench through `xvlog`, `xelab`, and `xsim -runall` with successful exits and the exact standalone `TEST PASSED` verdict, and require independent reference checks for unsigned high bits, carry, lane order, and reset sequencing, plus static/interface checks, successful synthesis with `SYNTH_COMPLETE`, valid routed metric receipts, `timing_met=true`, and nonnegative full WNS and WHS.