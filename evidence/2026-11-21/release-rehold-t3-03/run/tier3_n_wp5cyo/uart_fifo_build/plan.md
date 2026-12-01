# PLAN — iteration 6

## Current state assessment

Iteration 5 is the timing-feasible incumbent at 33 routed LUTs, 29 FFs, +0.484 ns setup WNS and +0.058 ns hold WHS. These measurements establish the promotion target, while the supplied generation seed identifies the logic to edit. Authoritative numeric top latency is unknown, so `uart_fifo` needs no numeric annotation and its observable cycles remain fixed. Promotion requires zero failed evaluator criteria and final `ACCEPT`, successful tool exits, standalone `TEST PASSED` from the unchanged independent checker, `SYNTH_COMPLETE`, and valid retained routed evidence showing `timing_met=true`, nonnegative setup and hold slack, and a tuple strictly below `(33, 29)` under the fixed Vivado 2025.2 chip-top flow on `xc7a35tcpg236-1` with 10 ns `clk` and zero I/O delays.

## Hypothesis

Feeding the asynchronous FIFO head directly to the UART’s existing valid-qualified load can save at least one routed LUT with no added FFs, DSP48s or BRAMs if Vivado currently retains any per-bit empty-data masking.

## Instruction for generator

In the seed’s `byte_fifo`, expose the raw asynchronous `storage[read_ptr]` value on an additional internal output and keep the existing `out_data` zero-on-empty behavior through its `out_valid` mask. In `uart_fifo`, feed only the raw head to the unconditional live `uart_tx` instance’s `tx_data`, retain `out_valid` as `tx_valid`, and leave the masked output unused in the wrapper so synthesis can prune its logic. Preserve the UART’s reset-priority, ready-and-valid-qualified byte load, registered `tx`, and timing across `CLKS_PER_BIT` 2–255, along with the FIFO’s pointer and count updates, full-edge backpressure, and one-edge minimum wait before dequeue. Check that an empty FIFO with stale RAM data cannot start a frame, that the first accepted byte becomes eligible on the following edge, and that simultaneous transfers and reset preserve byte order and the specified outputs.