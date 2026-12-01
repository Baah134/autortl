# PLAN — iteration 3
## Current state assessment

Iteration 2 is the verified incumbent at 17 routed LUTs and 30 FFs, with setup WNS of +0.160 ns and hold WHS of +0.098 ns. The generation seed already has compacted tuple slots, a registered head, and thermometer-coded occupancy, so this trial targets the slot controls that still multiplex the occupancy vector before decoding the append position. The seed has no independently established utilization measurement. Promote only with final ACCEPT, passing frozen independent simulation and tool receipts, valid routed metrics, nonnegative setup and hold slack under the fixed chip-top constraints, and a routed `(LUTs, FFs)` pair strictly below `(17, 30)`.

## Hypothesis

Decoding each slot’s write enable directly from neighboring occupancy bits and sharing its shift select across all tuple bits can save at least one routed LUT through 7-series LUT6 packing while preserving timing closure.

## Instruction for generator

In `packet_fifo_core`, replace `append_boundary`, `append_here`, and the append-priority payload updates with a shared write enable per slot and a shared two-input payload mux for each non-tail slot, keeping `occupied_after_pop` for the occupancy update. For slot `i`, select the successor tuple when `out_ready` is high and the successor is occupied, treating the successor beyond the tail as vacant. Otherwise select the input tuple and enable its capture when `in_valid` is high and either the FIFO already has exactly `i` tuples with no retirement or it has exactly `i+1` tuples with `out_ready` high, decoding those counts from adjacent occupancy bits and allowing an empty head to capture regardless of `out_ready`. Gate every slot write with `!rst`, preserve the occupancy update and handshake equations, and keep the live core instance and top `// @latency 1` so depth-one replacement, full simultaneous pop/push, valid stall stability, and full-width tuple order retain their exact cycles.