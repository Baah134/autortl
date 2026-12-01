# PLAN — iteration 2

## Current state assessment

Iteration 1 is the verified incumbent at 46 LUTs and 34 FFs, including six LUTRAM LUTs, with routed setup WNS of +0.195 ns and hold WHS of +0.131 ns. The supplied generation seed already contains the distributed RAM and validity mask, but the retained results do not independently establish its exact source identity. Top numeric latency is unknown and the missing annotation passes the annotation check. Promote iteration 2 only with fewer than 46 routed LUTs or 46 LUTs and fewer than 34 FFs, after static and interface checks, successful tool exits, the frozen independent integration testbench’s standalone `TEST PASSED`, `SYNTH_COMPLETE`, valid routed reports and receipts, and evaluator `ACCEPT` with zero failed criteria. Both full chip-top slacks must be nonnegative with `timing_met=true` under the same Vivado flow, part, 10 ns `clk`, and zero I/O delays.

## Hypothesis

Replacing the one-hot address and data selection with a binary-indexed mux should reduce routed LUT count below 46 by letting each of the 11 payload bits map to a single LUT6, with the shared winner-select fanout as the main setup risk.

## Instruction for generator

In `rr_arbiter4`, replace the four masked terms and OR tree feeding each bit of `wr_addr_reg` and `wr_data_reg` with a balanced 4-to-1 mux controlled by the existing two-bit `winner`, using that same encoding for the `last` update. Keep synchronous reset and idle zeroing on the pending address and data registers through a shared clear condition, and preserve registered one-hot grants, idle priority hold, and one accepted request per active edge. Keep the seed’s LUTRAM and validity mask so a request sampled at one edge writes at the following edge, a same-edge read returns the old value, and synchronous reset cancels pending writes and clears logical contents and both registered outputs. Check all 16 request patterns from each reachable priority state, full-width payload selection, idle immediately after a grant, first-write and overwrite collisions, and reset with a pending write against the independent top-level model.