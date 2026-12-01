# PLAN — iteration 3

## Current state assessment

Iteration 1 is the verified incumbent at 17 routed LUTs and 29 FFs, with setup WNS of +0.299 ns and hold WHS of +0.124 ns. The supplied seed contains the modulo-eight `bit_index` change, but its routed metrics are unconfirmed. Iteration 2 closed timing and reduced FFs to 26, but its shared TX/RX register increased LUTs to 19. Promotion requires fewer than 17 routed LUTs, or 17 with fewer than 29 FFs, plus final ACCEPT and all fixed gates, including independent simulation, tool receipts, routed metric integrity, and nonnegative setup and hold slack under the same 10 ns chip-top constraints.

## Hypothesis

Replacing the half-period count-up and clear logic with a parameter-sized countdown will simplify the default divider to a busy-enabled one-bit toggle and may reduce routed LUTs while preserving timing closure.

## Instruction for generator

In `spi_master_core`, derive the half-period tick directly for `HALF_PERIOD=1` with no divider storage, and for `HALF_PERIOD=2..8` replace `half_count` with a countdown of width `ceil(log2(HALF_PERIOD))` that resets synchronously to `HALF_PERIOD-1`, decrements each busy edge, and issues a tick and reloads when its pre-edge value is zero. For power-of-two periods, use natural wrap on the tick edge, and hold the countdown while idle so the final tick leaves it ready for the next command without an acceptance-time load. Keep the seed’s separate TX/RX registers and modulo-eight `bit_index`, and preserve the registered bus behavior, reset priority, response hold and retirement, and minimum transfer age of `16H+1` for every supported `H`. Keep `spi_master_core` unconditionally instantiated under `spi_master` and retain the top’s `// @latency 33` annotation.