
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-29 10:37:07] iter 001 | ACCEPT [NEW BEST]
- In `signed_fir4_core`, replace the `in_ready` assignment from `r1` with a dedicated two-input OR of live `out_ready` and the inverse of a registered f

<!-- event:2ebc0c784024f78c800ae6d9e883eaf8d1ef64ada2b438c593b11e8668011d22 -->
## [2026-11-29 10:39:49] iter 002 | REJECT
- In `signed_fir4_core`, replace the uniformly signed-13-bit `sample0`–`sample3` and `tap0`–`tap3` arithmetic with signed tap widths of 10, 11, 11 and 9

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-29 10:44:41] iter 003 | REJECT
- In the supplied `signed_fir4_core`, keep the signed 13-bit taps and form `tap0 - tap1` and `tap2 - tap3` as signed 13-bit fabric differences. Sign-ext
