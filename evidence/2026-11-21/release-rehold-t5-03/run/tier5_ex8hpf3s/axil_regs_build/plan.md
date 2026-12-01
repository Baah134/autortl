# PLAN — iteration 3

## Current state assessment

The supplied seed matches iteration 0, the verified incumbent at 96 routed LUTs and 254 FFs, with setup WNS of +6.230 ns and hold WHS of +0.121 ns. Both prior candidates closed timing, but the one-hot read selector rose to 137 LUTs and the DSP48E1 counter rose to 98 LUTs despite saving 32 FFs. Top numeric latency is UNKNOWN, so leave `axil_regs` unannotated and preserve its observable cycles. Vivado 2025.2 measures internal clocked paths on `xc7a35tcpg236-1` with a 10 ns `clk` in the fixed out-of-context flow. TIMING-18 reflects the unconstrained data ports and is relevant when integrating the block. Promote only with final ACCEPT, zero failed criteria, valid routed reports and tool receipts, successful static/interface checks, standalone `TEST PASSED` from the frozen independent checker, `SYNTH_COMPLETE`, and `timing_met=true` with WNS and WHS both nonnegative. The routed result must use fewer than 96 LUTs, or exactly 96 LUTs with fewer than 254 FFs.

## Hypothesis

Sharing one synchronous clear across the 32 read-data FFs for reset and accepted out-of-range reads can remove per-bit zero-selection logic and bring routed LUT use below 96 without adding FFs, DSP48s, BRAM, or cycles.

## Instruction for generator

In `axil_rd_if`, replace the `rdata_q` update nested under `if (araddr[5])` with a separate update for that register using a shared synchronous clear asserted by `rst` or an accepted AR with `araddr[5]` high, and clock-enable the indexed bank word only for an accepted in-range AR. Keep `regs_flat[reg_base +: 32]` as the data input so Vivado can map the clear and enable to the FDRE control pins while retaining the binary selector, and inspect the mapped cone to see whether the per-bit zero selection was eliminated. Keep the existing handshake and response logic, including the pre-edge bank snapshot, zero data with SLVERR on an accepted out-of-range read, and data and response hold through stalls and after retirement. Use the unchanged integration checker and verify that a qualified mutant dropping AR acceptance from the error clear is rejected when an out-of-range address is offered during a stalled response, retaining the failing trace.