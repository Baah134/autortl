
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-30 20:05:54] iter 001 | ACCEPT [NEW BEST]
- In the complete source unit, replace `rx_fifo`’s `out_valid ? storage[read_ptr] : 8'h00` output mux with a synchronous eight-bit head register that dr

<!-- event:d42ec7c27d2155e42cf13b65059859c4a8c4206a8d590faa08a9985d755b7468 -->
## [2026-11-30 20:17:18] iter 002 | ACCEPT [NEW BEST]
- In `uart_rx_core`, replace the fixed 10-bit `phase_count`, vote and terminal constants, and increment with widths derived from `$clog2(16 * OVERSAMPLE

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-30 20:23:31] iter 003 | REJECT
- In `rx_fifo`, replace the separate `count + 1` and `count - 1` branches with one `ADDR_BITS+1`-bit occupancy update enabled only when `push` and `pop`
