
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-26 10:02:17] iter 001 | ACCEPT [NEW BEST]
- In `packet_fifo_core`, replace the direct `storage[read_ptr]` output with a `WIDTH+1`-bit head register that drives `out_data` and `out_last`, backed 

<!-- event:d42ec7c27d2155e42cf13b65059859c4a8c4206a8d590faa08a9985d755b7468 -->
## [2026-11-26 10:04:48] iter 002 | ACCEPT [NEW BEST]
- In `packet_fifo_core.g_head_and_tail`, replace the binary `occupancy` counter and its decodes with `DEPTH` threshold bits, where bit `k` means occupan
