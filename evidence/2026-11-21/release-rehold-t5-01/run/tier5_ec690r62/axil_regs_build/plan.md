# PLAN — iteration 3

## Current state assessment

The verified incumbent closes timing at 10 ns on `xc7a35tcpg236-1` with 95 LUTs, 254 FFs, setup WNS of +5.559 ns, and hold WHS of +0.154 ns. Iteration 1 traded 32 FFs for seven additional LUTs, and iteration 2’s read-data clear refactor tied the incumbent. The retained setup path ends at a SCRATCH byte-enable pin and spends 82% of its data delay in routing, so check routed slack after changing the enable logic. The out-of-context timing gates cover internal clocked paths, and `TIMING-18` identifies the unconstrained data I/O. Top latency metadata is UNKNOWN, so the top stays unannotated and its cycle behavior remains fixed. Promote only with successful tool exits, the frozen independent checker’s standalone `TEST PASSED` verdict, `SYNTH_COMPLETE`, valid routed metrics and receipts, `timing_met=true` with nonnegative WNS and WHS, and final `ACCEPT` with zero failed criteria. The routed result must use fewer than 95 LUTs or tie at 95 with fewer than 254 FFs.

## Hypothesis

Packing the register-bank byte enables into eight 7-series `LUT6_2` sites should reduce routed LUT use below 95 while preserving the FF count and closing setup and hold without DSP or BRAM.

## Instruction for generator

In `axil_regbank`, replace the `write_ctrl`, `write_scratch`, `write_config`, and `write_irq_mask` decode-and-strobe network with two `LUT6_2` cells per byte lane, using `wr_en`, all three `wr_idx` bits, and that lane’s `wr_strb` bit as the five shared inputs and tying `I5` high for independent five-input truth tables. Pair the CTRL and SCRATCH enables on `O5` and `O6`, respectively, of the first cell, use the second cell for CONFIG, and use its other output in lane 0 for IRQ_MASK. Drive the existing register enables with these outputs, preserving synchronous reset priority and values, disabled-byte hold, the separate IRQ clear path with set priority, and the full 32-bit modulo write counter enabled by `wr_en` even for zero-strobe and read-only writes. Keep the seed’s write commit and response edges, independent AW/W capture, and registered read sampling and payload hold through stalls and after transfer.