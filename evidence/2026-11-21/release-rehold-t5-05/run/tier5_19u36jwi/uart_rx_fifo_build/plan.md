# PLAN — iteration 3

## Current state assessment

Iteration 1 closed the baseline’s −1.296 ns setup violation by registering the FIFO head. The verified incumbent uses 55 LUTs and 58 FFs, with +0.105 ns setup WNS and +0.091 ns hold WHS. Iteration 2’s shared FIFO count adder tied both resource counts, so iteration 3 targets the UART phase counter in the supplied generation seed. Numeric top latency remains unknown and requires no annotation. Promotion requires fewer than 55 routed LUTs or exactly 55 LUTs with fewer than 58 FFs, plus all deterministic gates, including static and interface checks, successful tool exits, the frozen independent testbench’s standalone `TEST PASSED` verdict, `SYNTH_COMPLETE`, valid routed reports, and nonnegative setup and hold slack under the fixed 10 ns `clk` constraints.

## Hypothesis

Sizing the UART phase counter to its actual modulus and using natural rollover at the synthesized divisor of 2 should remove at least one routed LUT from the phase update logic while preserving timing closure and using zero DSP48s and BRAMs.

## Instruction for generator

In `uart_rx_core`, replace the fixed 10-bit `phase` register and phase constants with widths derived from `$clog2(16 * OVERSAMPLE_DIV)`, preserving the phase range through 1023 at divisor 64. For power-of-two divisors, let the width-limited increment roll over naturally in `BUSY` and use the pre-edge `LAST_PHASE` match to advance `bit_index`. For other divisors, retain explicit wrap at `LAST_PHASE` and advance `bit_index` on that same edge. Preserve reset to phase zero, phase one on start detection, the pre-edge vote comparisons at `7D`, `8D` and `9D`, and the stop decision at `e0 + 153D` across divisors 1 through 64, keeping the seed’s registered FIFO head and existing count update.