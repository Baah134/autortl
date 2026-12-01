
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-30 11:15:17] iter 001 | ACCEPT [NEW BEST]
- In `rx_fifo`, replace the `storage[read_ptr]` output mux and empty mask with an 8-bit registered head that directly drives `out_data`, plus a circular

<!-- event:d42ec7c27d2155e42cf13b65059859c4a8c4206a8d590faa08a9985d755b7468 -->
## [2026-11-30 11:18:18] iter 002 | ACCEPT [NEW BEST]
- In `uart_rx_core`, replace the fixed 10-bit `phase` register, its fixed-width increment and clear values, and the four 10-bit phase constants with wid

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-30 13:00:23] iter 003 | REJECT
- In the seed’s `rx_fifo`, for `ADDR_BITS=2..4`, expand `tail` to `DEPTH` slots and replace both `TAIL_LAST` compare-and-clear updates with natural `ADD
