
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-28 19:54:59] iter 001 | ACCEPT [NEW BEST]
- In `skid_buffer_core`, replace the nested `head_data` writes with one shared clock enable that fires outside reset when a pop promotes the tail or whe

<!-- event:2ebc0c784024f78c800ae6d9e883eaf8d1ef64ada2b438c593b11e8668011d22 -->
## [2026-11-28 20:00:19] iter 002 | REJECT
- In `skid_buffer_core`, replace the nested `tail_data` and `tail_valid` updates with a shared `in_ready` clock enable: sample `in_data` into the tail p
