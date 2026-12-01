
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-28 19:35:46] iter 001 | ACCEPT [NEW BEST]
- In `packet_fifo_core`, replace `storage[read_ptr]` and both circular pointers with `DEPTH` compacted slots, each holding a `WIDTH+1`-bit tuple, and dr

<!-- event:d42ec7c27d2155e42cf13b65059859c4a8c4206a8d590faa08a9985d755b7468 -->
## [2026-11-28 19:41:31] iter 002 | ACCEPT [NEW BEST]
- In `packet_fifo_core`, replace `occupancy` and the separate `out_valid` update with `DEPTH` registered bits, where bit `i` means at least `i+1` tuples

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-28 19:47:10] iter 003 | REJECT
- In `packet_fifo_core`, replace `append_boundary`, `append_here`, and the append-priority payload updates with a shared write enable per slot and a sha
