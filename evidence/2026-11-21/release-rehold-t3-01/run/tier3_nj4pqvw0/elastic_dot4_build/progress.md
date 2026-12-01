
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-28 20:26:23] iter 001 | ACCEPT [NEW BEST]
- In `elastic_dot4_core`, replace `product0` through `product3` and the additions feeding `partial01` and `partial23` with two DSP48E1 cascades, one per

<!-- event:2ebc0c784024f78c800ae6d9e883eaf8d1ef64ada2b438c593b11e8668011d22 -->
## [2026-11-28 20:30:02] iter 002 | REJECT
- In `elastic_dot4_core`, replace the conditional `result` register assignment with an add-only DSP48E1 that sums the zero-extended 17-bit `partial01` a

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-28 20:35:51] iter 003 | REJECT
- In `elastic_dot4_core`, replace the separate ready and capture expressions with two `LUT6_2` instances, using one for `stage2_ready` and `in_ready` an
