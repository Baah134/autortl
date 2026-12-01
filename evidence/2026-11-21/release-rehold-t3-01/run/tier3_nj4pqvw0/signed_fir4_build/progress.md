
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-28 20:48:14] iter 001 | ACCEPT [NEW BEST]
- In `signed_fir4_core`, replace the direct `in_ready = r1` connection with a two-input decode that asserts `in_ready` whenever the registered full flag

<!-- event:2ebc0c784024f78c800ae6d9e883eaf8d1ef64ada2b438c593b11e8668011d22 -->
## [2026-11-28 20:53:51] iter 002 | REJECT
- In `signed_fir4_core`, replace the uniform 13-bit extensions and tap expressions with signed taps sized to 10, 11, 11, and 9 bits for the existing ter

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-28 20:59:24] iter 003 | REJECT
- In `signed_fir4_core`, split `(tap0 - tap1) + (tap2 - tap3)` into two signed 13-bit fabric differences and implement only their final sum in one DSP48
