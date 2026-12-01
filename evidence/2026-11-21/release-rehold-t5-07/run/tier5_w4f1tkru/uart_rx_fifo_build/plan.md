# PLAN — iteration 3

## Current state assessment

Iteration 2 is the verified incumbent at 51 LUTs and 59 FFs, with routed setup WNS of +0.452 ns and hold WHS of +0.045 ns under the fixed 10 ns `clk` and zero I/O delays on `xc7a35tcpg236-1`. Use those figures as the promotion benchmark and the supplied generation seed as the edit target. The seed already includes the registered FIFO head and divider-dependent UART phase width. Top numeric latency is unknown, so leave the top unannotated and preserve its observable cycle behavior.

## Hypothesis

Replacing the FIFO occupancy increment/decrement mux with per-bit toggle logic should reduce routed LUTs by mapping the default three-bit update into LUT6 logic with a shared clock enable, with no added FFs, DSP48s, BRAMs or cycles.

## Instruction for generator

In `rx_fifo`, replace the separate `count + 1` and `count - 1` branches with one `ADDR_BITS+1`-bit occupancy update enabled only when `push` and `pop` differ, with synchronous reset taking priority. On an enabled edge, toggle bit 0 and toggle each higher bit only when all lower bits are ones for a push or all are zeros for a pop, using the pre-edge count for every bit. Preserve the seed’s registered head and valid logic, empty output of zero, enqueue visibility, stalled output, full simultaneous pop and push, and overflow pulse timing, and review the full count range and simultaneous transfers for every `ADDR_BITS` value from 1 through 4. Keep all three children live under `uart_rx_fifo` and promote only with evaluator ACCEPT and zero failed criteria, successful tool exits, the unchanged independent integration bench’s standalone `TEST PASSED` verdict, `SYNTH_COMPLETE`, and valid retained routed reports showing `timing_met=true`, WNS and WHS both nonnegative, and either fewer than 51 LUTs or exactly 51 LUTs with fewer than 59 FFs.