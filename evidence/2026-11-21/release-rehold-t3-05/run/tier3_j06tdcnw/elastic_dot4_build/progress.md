
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-29 15:34:42] iter 001 | ACCEPT [NEW BEST]
- In `elastic_dot4_core`, replace the four `product0` through `product3` fabric multiply assignments with one combinational DSP48E1 multiplier per lane,

<!-- event:2ebc0c784024f78c800ae6d9e883eaf8d1ef64ada2b438c593b11e8668011d22 -->
## [2026-11-29 15:39:49] iter 002 | REJECT
- In `elastic_dot4_core`, replace the fabric addition and `result` register with one DSP48E1 in ALU-only add mode, feeding zero-extended `partial01` thr

<!-- event:a8c8c027131044d657e8acc6a3c226aa901f204dd870a44c1cd4c1250c70d21a -->
## [2026-11-29 15:42:39] iter 003 | ACCEPT [NEW BEST]
- In `elastic_dot4_core`, replace `product0`, `product1`, and the fabric addition and register for `partial01` with two DSP48E1s: zero-extend both lanes
