
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-26 14:27:16] iter 001 | ACCEPT [NEW BEST]
- In `packet_fifo_core`, replace `storage[read_ptr]` and both wrap pointers with `DEPTH` compacted, edge-enabled `WIDTH+1`-bit tuple registers, wire slo

<!-- event:d42ec7c27d2155e42cf13b65059859c4a8c4206a8d590faa08a9985d755b7468 -->
## [2026-11-26 14:32:48] iter 002 | ACCEPT [NEW BEST]
- In `packet_fifo_core`, replace `occupancy`, `out_valid_reg`, and the occupancy comparisons in `g_slot` with `DEPTH` registered valid bits that form a 

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-26 14:38:15] iter 003 | REJECT
- In `packet_fifo_core`, replace `valid_after_pop`, `predecessor_valid`, and the `append_here` and `shift_here` decode in `g_slot` with local control us
