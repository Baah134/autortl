# PLAN — iteration 2

## Current state assessment

Iteration 1 recovered timing by driving `out_data` directly from a registered FIFO head, removing the baseline RAM-read and empty-mask logic from the path to the output pad. The verified incumbent uses 52 LUTs and 58 FFs, with routed setup WNS of +0.033 ns and hold WHS of +0.060 ns at the fixed 10 ns `clk` period on the `xc7a35tcpg236-1`. Use those figures as the promotion benchmark and the supplied seed as the edit target. Promote only with fewer than 52 LUTs, or 52 LUTs and fewer than 58 FFs, after static and interface checks, verified tool exits, the unchanged independent testbench’s standalone `TEST PASSED` verdict, the qualified-mutant gate, `SYNTH_COMPLETE`, valid routed metrics and receipts, nonnegative setup and hold slack with `timing_met=true`, and evaluator ACCEPT with zero failed criteria. The top’s numeric latency is unknown and requires no annotation.

## Hypothesis

Replacing the FIFO’s separate occupancy increment and decrement paths with per-bit toggle logic should reduce LUT use by folding direction selection into the shallow default-depth counter’s LUT equations while preserving the registered data path to the output pads.

## Instruction for generator

In `rx_fifo`, replace the `count + 1` and `count - 1` update branches with one next-state equation per bit that XORs the current bit with its toggle condition: toggle bit zero on exactly one accepted push or pop, and toggle each higher bit on a push-only edge when all lower bits are one or on a pop-only edge when all lower bits are zero. Keep the full `ADDR_BITS+1` count width and synchronous reset priority, and preserve the seed’s push and pop equations, registered head, pointers, distributed RAM, and overflow register. Check the occupancy transitions for `ADDR_BITS=1..4`, including the first write to empty, the last pop to zero, a stalled full write, and a full simultaneous pop and push that holds occupancy while advancing the queue. Keep all three required children live and testbench-compatible, and preserve the UART sampling cycles, counter pulse timing, and unannotated top interface.