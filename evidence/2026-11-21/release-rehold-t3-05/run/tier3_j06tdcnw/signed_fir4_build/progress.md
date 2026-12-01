
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-29 15:48:16] iter 001 | ACCEPT [NEW BEST]
- In `signed_fir4_core`, replace the `in_ready` assignment from `r1` with a two-input function of a dedicated full-state FF and live `out_ready`, high w

<!-- event:2ebc0c784024f78c800ae6d9e883eaf8d1ef64ada2b438c593b11e8668011d22 -->
## [2026-11-29 15:50:36] iter 002 | REJECT
- In `signed_fir4_core`, replace the uniform 13-bit tap arithmetic with exact signed widths of 10, 11, 11, and 9 bits for `tap0` through `tap3`, respect

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-29 15:55:31] iter 003 | REJECT
- In `signed_fir4_core`, move only the `data2` and `data3` updates outside the synchronous reset branch and enable them on `r2` and `r3` respectively, r
