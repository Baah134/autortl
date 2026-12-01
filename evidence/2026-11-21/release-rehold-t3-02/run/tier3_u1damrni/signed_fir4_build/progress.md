
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-29 01:06:58] iter 001 | ACCEPT [NEW BEST]
- In `signed_fir4_core`, replace the `in_ready` assignment from `ready1` with the OR of current `out_ready` and the inverse of a registered `full` bit, 

<!-- event:2ebc0c784024f78c800ae6d9e883eaf8d1ef64ada2b438c593b11e8668011d22 -->
## [2026-11-29 01:12:15] iter 002 | REJECT
- In `signed_fir4_core`, replace the common 13-bit sizing of `sample0`–`sample3` and `term0`–`term3` with signed arithmetic sized to 10, 11, 11, and 9 b

<!-- event:a8c8c027131044d657e8acc6a3c226aa901f204dd870a44c1cd4c1250c70d21a -->
## [2026-11-29 01:17:53] iter 003 | ACCEPT [NEW BEST]
- In `signed_fir4_core`, keep the seed’s signed 13-bit `term0` through `term3` arithmetic and pair differences, then replace the final addition in `fir_
