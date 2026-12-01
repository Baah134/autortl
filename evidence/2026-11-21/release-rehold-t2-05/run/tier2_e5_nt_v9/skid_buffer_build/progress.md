
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-28 14:28:10] iter 001 | ACCEPT [NEW BEST]
- In `skid_buffer_core`, replace the two-bit `occupancy` increment/decrement and equality decoders with two synchronously cleared flags: `head_valid` fo

<!-- event:d42ec7c27d2155e42cf13b65059859c4a8c4206a8d590faa08a9985d755b7468 -->
## [2026-11-28 14:31:06] iter 002 | ACCEPT [NEW BEST]
- In `skid_buffer_core`, replace the priority assignments to `head_data` with an explicit shared clock enable using the union of the existing two head-w
