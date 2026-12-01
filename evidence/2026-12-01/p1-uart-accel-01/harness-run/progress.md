
<!-- event:61a042fe144d80ee6306d17ce22db1d9ef2632f16e782e2dd64341c7fa9087fa -->
## [2026-12-01 03:26:45] iter 001 | REJECT
- In `cmd_router_core`, replace the branch-local `reply_bytes` assignments in `READ_B`, `WAIT_CRC`, `WAIT_FIR`, and `SEND_REPLY` with one synchronously 

<!-- event:2ebc0c784024f78c800ae6d9e883eaf8d1ef64ada2b438c593b11e8668011d22 -->
## [2026-12-01 03:29:19] iter 002 | REJECT
- In `cmd_router_core`, remove the standalone `opcode` register, capture all eight opcode bits into `reply_bytes[15:8]` on an accepted `READ_OP` byte, a
