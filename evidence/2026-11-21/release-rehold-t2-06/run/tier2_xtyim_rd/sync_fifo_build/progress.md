
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-28 15:23:44] iter 001 | ACCEPT [NEW BEST]
- In `sync_fifo_core`, replace `out_data = storage[read_ptr]` with a `WIDTH`-bit head register that directly drives `out_data`, and retain the circular 

<!-- event:d42ec7c27d2155e42cf13b65059859c4a8c4206a8d590faa08a9985d755b7468 -->
## [2026-11-28 15:26:03] iter 002 | ACCEPT [NEW BEST]
- In `sync_fifo_core`, replace `storage[0:DEPTH-1]`, the all-push storage write and the `storage[read_successor]` refill with a `DEPTH-1`-entry tail rin
