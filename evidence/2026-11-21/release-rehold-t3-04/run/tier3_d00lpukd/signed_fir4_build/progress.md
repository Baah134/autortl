
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-29 11:26:50] iter 001 | ACCEPT [NEW BEST]
- In `signed_fir4_core`, replace the top-facing `in_ready = ready1` connection with a dedicated LUT2 that asserts `in_ready` whenever the registered ful

<!-- event:2ebc0c784024f78c800ae6d9e883eaf8d1ef64ada2b438c593b11e8668011d22 -->
## [2026-11-29 11:29:43] iter 002 | REJECT
- In `signed_fir4_core`, replace the uniform 13-bit `sample*` and `tap*` arithmetic with signed tap widths of 10, 11, 11 and 9 bits for `3*x`, `5*prev1`

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-29 11:32:28] iter 003 | REJECT
- In `signed_fir4_core`, replace the default-and-override mux pattern for `next_valid1`, `next_valid2` and `next_valid3` with the OR of each slot’s inco
