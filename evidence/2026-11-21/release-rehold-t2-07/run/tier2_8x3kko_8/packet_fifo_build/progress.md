
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-28 15:44:10] iter 001 | ACCEPT [NEW BEST]
- In `packet_fifo_core`, replace `entries[read_ptr]` and its read/write pointer logic with exactly `DEPTH` fixed `WIDTH+1`-bit tuple registers, packed o

<!-- event:d42ec7c27d2155e42cf13b65059859c4a8c4206a8d590faa08a9985d755b7468 -->
## [2026-11-28 15:46:41] iter 002 | ACCEPT [NEW BEST]
- In `packet_fifo_core`, replace `count_width`, the binary `occupancy` register, and `out_valid_reg` with `DEPTH` registered occupied bits that form a c
