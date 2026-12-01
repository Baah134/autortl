# PLAN — iteration 3

## Current state assessment

Iteration 0 remains the verified incumbent at 95 LUTs and 254 FFs, with +5.716 ns setup WNS and +0.168 ns hold WHS. Both trials passed integration and timing, but the one-hot read mux used 136 LUTs and the DSP48E1 counter used 102 LUTs despite reducing FFs to 222. Vivado 2025.2 measures internal clocked paths on `xc7a35tcpg236-1` with a 10 ns `clk` in the fixed out-of-context flow. TIMING-18 reflects the unconstrained data ports, whose timing must be assessed in the parent design. Top numeric latency is unknown, so leave `axil_regs` unannotated. Promotion requires static and interface checks, successful tool exits, the frozen independent testbench’s standalone `TEST PASSED`, `SYNTH_COMPLETE`, valid retained routed reports and receipts, `timing_met=true`, nonnegative WNS and WHS, and final evaluator `ACCEPT` with zero failed criteria. The routed result must use fewer than 95 LUTs, or exactly 95 LUTs and fewer than 254 FFs.

## Hypothesis

Moving the out-of-range read zeroing from the 32-bit data path to the shared synchronous reset of the existing `rdata_reg` flip-flops can reduce routed LUTs below 95 while preserving timing closure and using the same storage.

## Instruction for generator

In `axil_rd_if`, separate the `rdata_reg` update from the response control block and give it a shared synchronous clear asserted by `rst` or an accepted read with `araddr[5]` high. Otherwise, load the existing binary-indexed `regs_flat` slice on read acceptance and hold on all other edges, so Vivado can map the clear and enable to the FDRE control pins. Preserve pre-edge sampling on same-edge bank updates, zero data with SLVERR on invalid reads, and payload hold through stalls and after transfer. Use the frozen top-level checker, retain any failing cases, and inspect the mapped reset and enable logic and routed slack to determine whether the shared control actually saved LUTs.