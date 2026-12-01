# PLAN — iteration 2

## Current state assessment

The generation seed matches the verified incumbent, which uses 32 routed LUTs and 21 FFs with setup WNS of +0.278 ns and hold WHS of +0.079 ns. Iteration 1’s depth-eight occupancy rewrite passed verification and closed timing but was rejected at 36 LUTs and 21 FFs. The incumbent already maps the FIFO storage to eight shift-register LUTs, so this iteration targets the logic between those taps and the UART load. Top latency is unknown, so no numeric annotation is required. Promotion requires static and interface checks, successful tool exits, the frozen independent checker’s standalone `TEST PASSED` verdict, `SYNTH_COMPLETE`, valid retained routed metrics and receipts, `timing_met=true`, nonnegative WNS and WHS, and evaluator ACCEPT with zero failures. Under the same device, 10 ns `clk`, and zero I/O delays, the candidate must use fewer than 32 LUTs or tie at 32 with fewer than 21 FFs.

## Hypothesis

Feeding the raw FIFO head tap to the UART’s valid-qualified load should eliminate the empty-data mask from the eight-bit load path, reducing routed utilization below 32 LUTs without adding FFs or cycles.

## Instruction for generator

In `byte_fifo`, expose the existing unmasked `head_data` on an internal child port while preserving the zero-when-empty behavior of `out_data`, then connect the raw port to the live `uart_tx` instance’s `tx_data` in `uart_fifo`. Keep the seed’s occupancy arithmetic, SRL tap selection, and enqueue gating, and preserve the UART’s reset-first priority and payload capture only on `tx_valid && tx_ready`, which makes the raw tap irrelevant while the FIFO is empty. Check that an enqueue into empty can start a frame only on the next edge, a full FIFO blocks enqueue on its dequeue edge, and a simultaneous transfer loads the pre-edge oldest byte, including at a back-to-back frame boundary. Use the unchanged integration checker to verify byte order, high bits, stalls, and reset behavior, and use routed utilization to determine whether Vivado removed the mask and retained the eight shift-register LUTs.