
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-26 09:06:07] iter 001 | ACCEPT [NEW BEST]
- In `sync_fifo_core`, replace `storage[read_ptr]`, the circular write and both pointers with `DEPTH` fixed `WIDTH`-bit register slots, and drive `out_d

<!-- event:d42ec7c27d2155e42cf13b65059859c4a8c4206a8d590faa08a9985d755b7468 -->
## [2026-11-26 09:09:05] iter 002 | ACCEPT [NEW BEST]
- In `sync_fifo_core`, replace the `occupancy < CAPACITY` term of `in_ready` with the inverse of a registered `full` flag, keeping `out_ready` as the ot
