# PLAN — iteration 6

## Current state assessment

Iteration 4 is the verified incumbent at 31 LUTs and 27 FFs, with routed setup WNS of +0.261 ns and hold WHS of +0.086 ns. Iteration 5 improved slack but tied the resource count, so iteration 6 targets the UART serializer datapath. Use the supplied generation seed for edits and the verified incumbent for comparison. Top numeric latency is unknown, so no numeric annotation is required. Promote only with fewer than 31 routed LUTs or 31 LUTs and fewer than 27 FFs, nonnegative routed setup and hold slack under the fixed 10 ns chip-top constraints, and all static, frozen independent simulation, tool receipt, routed metric integrity, and final ACCEPT gates satisfied.

## Hypothesis

Filling the UART payload shifter with ones lets the registered `tx` use the same data path for data bits and stop-bit entry, which could save at least one routed LUT by removing the dedicated stop-entry decode and transmit-data selection.

## Instruction for generator

In `uart_tx`, change the payload shift fill from zero to one and replace the `bit_index == 8` stop-entry branch with the same `payload[0]` transmit assignment and shift used at the eight data-entry boundaries, so the ninth boundary emits the first inserted one. Preserve the payload reset to zero and full-byte load on acceptance, and keep synchronous reset and frame acceptance ahead of boundary updates so `tx` stays registered and a back-to-back frame starts on the exact final-stop edge. Retain the seed’s phase and ready logic for all `CLKS_PER_BIT` values from 2 through 255, the live `uart_tx` instance, and the FIFO’s existing handshakes and one-edge minimum transfer age. In the cycle review, trace `8'h00` and `8'h80` through the final data bit and stop entry, then check reset and immediate restart at the final stop boundary.