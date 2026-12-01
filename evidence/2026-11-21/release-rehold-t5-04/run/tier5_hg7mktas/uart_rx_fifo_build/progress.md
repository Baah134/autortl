
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-30 13:35:18] iter 001 | ACCEPT [NEW BEST]
- In `rx_fifo`, replace the `out_valid`-gated `mem[read_ptr]` output with a head register whose Q drives `out_data` directly, retaining the distributed-
