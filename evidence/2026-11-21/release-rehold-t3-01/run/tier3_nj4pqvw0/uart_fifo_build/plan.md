# PLAN — iteration 6

## Current state assessment

Iteration 4 remains the timing-feasible incumbent at 30 routed LUTs and 27 FFs, with setup WNS of +0.552 ns and hold WHS of +0.113 ns. Iteration 5’s FIFO readiness rewrite tied those results, so iteration 6 targets the UART serializer in the supplied generation seed. The top’s declared numeric latency is unknown, so leave `uart_fifo` unannotated and preserve its cycle behavior. Promotion requires the frozen independent checker’s standalone `TEST PASSED`, successful static checks and tool receipts including `SYNTH_COMPLETE`, valid routed reports under the fixed 10 ns chip-top constraints, `timing_met=true` with nonnegative setup and hold slack, and a routed `(LUTs, FFs)` pair strictly below `(30, 27)` with evaluator ACCEPT.

## Hypothesis

Shifting ones into the UART data register will let the same registered output path emit the data bits and stop bit, saving at least one routed LUT by removing the frame-index qualification from the serializer without adding FFs, DSPs, or BRAM.

## Instruction for generator

In the seed’s `uart_tx`, replace the `frame_bit < 8` branch inside the busy `last_phase` case with an unconditional right shift filled with one and a registered `tx` update from the pre-edge `data_shift[0]`. Keep the existing byte load, synchronous reset priority and reset values, frame index and phase counters, and final-stop-cycle readiness logic for every `CLKS_PER_BIT` from 2 through 255. Check that the first eight boundaries emit payload bits 0 through 7, the ninth emits the one shifted in at the first boundary, and the following acceptance edge can immediately start a new frame. Keep the FIFO and wrapper wiring as supplied, including registered `in_ready`, the one-edge minimum from empty enqueue to UART acceptance, and the live `uart_tx` instance.