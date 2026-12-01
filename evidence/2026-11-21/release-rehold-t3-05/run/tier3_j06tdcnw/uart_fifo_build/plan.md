# PLAN — iteration 6

## Current state assessment

Iteration 3 is the verified incumbent at 34 LUTs and 27 FFs, with routed setup WNS of +0.134 ns and hold WHS of +0.125 ns. Iteration 4’s pointer specialization tied its area, and iteration 5’s UART payload rewrite increased usage to 36 LUTs. The supplied generation seed already uses the raw FIFO head for valid UART transfers, and its routed metrics remain unverified. Top numeric latency is unknown, so `uart_fifo` requires no numeric annotation. Promotion requires fewer than 34 LUTs or 34 LUTs with fewer than 27 FFs, plus evaluator ACCEPT, all deterministic gates, and retained routed evidence of nonnegative setup and hold slack under the fixed 10 ns chip-top flow.

## Hypothesis

Replacing the FIFO’s separate increment and decrement expressions with one enabled, fixed-width carry-chain addition can remove enough arithmetic selection logic to save at least one routed LUT without adding registers.

## Instruction for generator

In the supplied seed’s `byte_fifo`, replace the occupancy `case` with a single unsigned `COUNT_WIDTH`-bit addition enabled only when exactly one of `enqueue` and `dequeue` is true. Use an addend whose low bit is one and whose remaining bits replicate `dequeue`, yielding +1 for enqueue-only and modular −1 for dequeue-only, including when `COUNT_WIDTH` is one. This targets a shared 7-series CARRY4 datapath and differs from iteration 1’s per-bit toggle equations. Keep synchronous reset dominant and preserve the pointer and LUTRAM logic, zero-on-empty `out_data`, full-cycle backpressure, next-edge minimum transfer age, and live `uart_tx` with its existing registered output and handoff timing.