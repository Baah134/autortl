# PLAN — iteration 2

## Current state assessment

The generation seed is the verified iteration 0 incumbent. It uses 35 routed LUTs and 54 FFs, with zero DSP48s and BRAMs, setup WNS of +6.451 ns, and hold WHS of +0.185 ns at 10 ns on `xc7a35tcpg236-1`. Iteration 1 passed verification and timing but grew to 50 LUTs and 59 FFs after consolidating the reply writes. In the fixed Vivado 2025.2 out-of-context flow, `TIMING-18` reflects unconstrained data ports, so routed slack covers internal clocked paths. Promote only with final ACCEPT, zero failed criteria, the unchanged integration testbench and independent reference checks passing, successful tool exits and required verdict markers, and valid retained reports showing `timing_met=true`, nonnegative WNS and WHS, and either fewer than 35 LUTs or exactly 35 LUTs with fewer than 54 FFs.

## Hypothesis

Reusing `reply_bytes[15:8]` for opcode storage should eliminate eight dedicated opcode FFs and give the reply lane a chance to map at equal or lower LUT cost by eliminating the invalid-opcode copy on `READ_B`.

## Instruction for generator

In `cmd_router_core`, remove the standalone `opcode` register, capture all eight opcode bits into `reply_bytes[15:8]` on an accepted `READ_OP` byte, and use that lane for the exact `0x01` and `0x02` dispatch comparisons in `READ_B`. On an invalid command’s accepted B byte, write `0xEE` into `reply_bytes[7:0]` and retain the opcode in `reply_bytes[15:8]` so the first accepted reply byte shifts it into the registered output. Keep the branch-local CRC and FIR result loads and the existing reply shift and count behavior, preserving all result bits, the CRC last flag, and the exact stall, transfer, and synchronous reset behavior. Keep `cmd_router` last with `// @latency 1`, the fixed interface, and the existing `clk` timing and minimum accepted-transfer age.