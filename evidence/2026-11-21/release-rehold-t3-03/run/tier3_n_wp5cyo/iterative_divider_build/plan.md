# PLAN — iteration 3

## Current state assessment

The verified iteration 2 incumbent uses 25 routed LUTs and 37 FFs, with setup WNS of +0.205 ns and hold WHS of +0.043 ns. The generation seed already includes the narrower borrow-preserving subtraction and right-sized countdown. The incumbent measurements are the promotion benchmark, and the supplied evidence does not independently tie them to this seed. Under the same Vivado 2025.2 chip-top flow on `xc7a35tcpg236-1`, with a 10 ns `clk` and fixed zero I/O delays, promote only with `timing_met=true`, nonnegative routed setup and hold slack, and fewer than 25 LUTs or 25 LUTs with fewer than 37 FFs. Require static/interface and top annotation checks, successful tool exits, the frozen independent arithmetic and temporal testbench’s standalone `TEST PASSED` verdict, `SYNTH_COMPLETE`, valid retained routed reports and metric receipts, and evaluator `ACCEPT` with zero failed criteria.

## Hypothesis

An up-counter that wraps to zero on the final compute edge can eliminate the default-width capture load and terminal-count write inhibit, reducing routed LUTs while preserving setup and hold closure.

## Instruction for generator

In `iterative_divider_core`, replace the `iterations_after_this` down-counter and its zero-gated decrement with a `COUNT_WIDTH`-bit unsigned up-counter initialized to zero on synchronous reset and incremented modulo `2^COUNT_WIDTH` on every busy edge, including the final edge. For non-power-of-two widths, load `2^COUNT_WIDTH - WIDTH` on capture, where `2^COUNT_WIDTH` is the counter modulus, and finish when the pre-edge count is all ones. For power-of-two widths of at least two, omit the capture write because reset and the preceding terminal wrap both leave the count at zero, and for `WIDTH=1` finish on the first busy edge without a counter. Preserve the existing restoring datapath, reset priority, registered result, stalls and retirement bubble for `WIDTH=1..16`, and retain the live core instance and top `// @latency 9` so a capture at edge `k` still publishes after edge `k+WIDTH` and can retire no earlier than `k+WIDTH+1`.