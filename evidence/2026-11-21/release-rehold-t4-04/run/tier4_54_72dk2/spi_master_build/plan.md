# PLAN — iteration 3

## Current state assessment

Iteration 1 is the verified incumbent at 17 LUTs and 24 FFs, with routed setup WNS of +0.213 ns and hold WHS of +0.117 ns. Iteration 2 passed simulation and timing but was rejected at 21 LUTs and 26 FFs, so iteration 3 targets the half-period divider in the supplied seed. Promotion requires fewer than 17 LUTs or 17 LUTs with fewer than 24 FFs, plus evaluator ACCEPT with zero failed criteria. Require the unchanged independent testbench’s standalone `TEST PASSED` verdict, successful tool receipts and `SYNTH_COMPLETE`, and valid retained routed metrics with `timing_met=true` and nonnegative setup and hold slack under the fixed 10 ns chip-top flow.

## Hypothesis

A half-period countdown that reloads on every tick and holds its reload value between frames should remove the command-acceptance reload logic and let Vivado map the default divider to one toggling slice FF with a busy enable, yielding a routed `(LUTs, FFs)` tuple below `(17, 24)` without DSP48 or BRAM.

## Instruction for generator

In `spi_master_core`, replace the three-bit `half_count` up-counter with a countdown of `max(1, ceil(log2(HALF_PERIOD)))` bits, synchronously loaded with `HALF_PERIOD-1` on reset. On each busy edge, tick when the pre-edge count is zero and reload `HALF_PERIOD-1` on that same edge, including the final falling edge, otherwise decrement once, and hold the count outside busy so command acceptance needs no divider write. Specialize `HALF_PERIOD=1` to tick on every busy edge, and preserve the seed’s bit-counter update, shared shift register, SPI outputs, handshake and reset priority. Keep the live core instance and top `// @latency 33`, and check that for every supported `H=1..8` the first tick is at `k+H`, response valid asserts at `k+16H`, and the earliest response transfer remains at `k+16H+1` after both normal completion and a reset followed by a fresh command.