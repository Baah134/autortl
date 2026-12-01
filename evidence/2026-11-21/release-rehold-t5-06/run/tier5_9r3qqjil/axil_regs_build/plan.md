# PLAN — iteration 3

## Current state assessment

The verified incumbent uses 96 LUTs, 254 FFs, zero DSP48s and zero BRAM, with routed WNS of +6.189 ns and WHS of +0.132 ns. Iterations 1 and 2 passed verification and timing but were rejected at 137 and 120 LUTs, respectively. The incumbent’s worst setup path runs from `aw_full` to a SCRATCH clock enable through two logic levels and is routing-dominated. Vivado 2025.2 out-of-context timing on `xc7a35tcpg236-1` at a 10 ns `clk` period covers internal clocked paths, so the advisory TIMING-18 reflects the intentionally unconstrained data ports. Promote only with final evaluator ACCEPT, zero failed criteria, valid tool exit receipts, the frozen independent top-level checker’s standalone `TEST PASSED`, `SYNTH_COMPLETE`, and retained routed reports confirming metric integrity, `timing_met=true`, nonnegative WNS and WHS, and either fewer than 96 LUTs or exactly 96 LUTs with fewer than 254 FFs.

## Hypothesis

Using the read-data flip-flops’ native synchronous reset to zero an accepted out-of-range read can remove LUT logic from the 32-bit data path while preserving FF count and timing feasibility.

## Instruction for generator

In `axil_rd_if`, replace the `araddr[5]` zeroing ternary on `rdata_reg` with a shared synchronous clear that asserts on `rst` or on an accepted AR with `araddr[5]` high, and feed the existing binary `regs_flat` slice directly to the data inputs of the 32 read-data FFs. Give the clear priority over the AR acceptance enable and target the 7-series FDRE reset and CE pins, preserving pre-edge data on a legal read, zero data with SLVERR on an accepted illegal read, and data and response hold through stalls and after retirement. Keep the seed’s binary read selection and inferred counter increment, preserve the exact top interface and observable cycles, and leave the unknown top numeric latency unannotated. Check the mapped reset and CE pins and routed LUT count, and use the frozen checker to verify legal reads, illegal reads, stalled responses, same-edge writes and synchronous reset, with zeroing from an unaccepted AR as a targeted mutant if mutation checking is available.