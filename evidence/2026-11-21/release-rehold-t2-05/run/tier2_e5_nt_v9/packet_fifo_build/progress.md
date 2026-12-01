
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-28 14:14:07] iter 001 | ACCEPT [NEW BEST]
- Replace the direct `entries[read_ptr]` output in `packet_fifo_core` with a `WIDTH+1`-bit head register that drives `out_data` and `out_last`, backed b

<!-- event:d42ec7c27d2155e42cf13b65059859c4a8c4206a8d590faa08a9985d755b7468 -->
## [2026-11-28 14:17:15] iter 002 | ACCEPT [NEW BEST]
- In the supplied `packet_fifo_core`, replace the binary occupancy register, increment/decrement logic, and occupancy comparisons with `DEPTH` registere

<!-- event:a8c8c027131044d657e8acc6a3c226aa901f204dd870a44c1cd4c1250c70d21a -->
## [2026-11-28 14:21:35] iter 003 | ACCEPT [NEW BEST]
- In `packet_fifo_core`, replace the registered head’s `promote_tail`-then-`load_input` update with one shared clock enable and a two-input tuple mux se
