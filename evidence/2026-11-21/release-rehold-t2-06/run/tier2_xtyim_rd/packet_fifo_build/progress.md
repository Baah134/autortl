
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-28 15:01:14] iter 001 | ACCEPT [NEW BEST]
- Replace `storage[read_ptr]`, the indexed write, and both wrapping pointers in `packet_fifo_core` with `DEPTH` fixed register slots of `WIDTH+1` bits, 

<!-- event:d42ec7c27d2155e42cf13b65059859c4a8c4206a8d590faa08a9985d755b7468 -->
## [2026-11-28 15:03:44] iter 002 | ACCEPT [NEW BEST]
- In `packet_fifo_core`, replace the binary occupancy counter and its comparisons with `DEPTH` registered occupied bits representing a contiguous prefix

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-28 15:06:44] iter 003 | REJECT
- In `packet_fifo_core`, replace the global push/pop occupancy update and per-slot `load_input` decode with a slot-local next-occupancy function driven 
