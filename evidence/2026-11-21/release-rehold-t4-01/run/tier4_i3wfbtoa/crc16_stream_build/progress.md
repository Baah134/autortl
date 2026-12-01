
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-29 16:23:59] iter 001 | ACCEPT [NEW BEST]
- In `crc16_stream_core`, remove `frame_crc` and its reset and frame-end assignments, and feed the existing full-width, MSB-first `update_crc` from `0xF

<!-- event:2ebc0c784024f78c800ae6d9e883eaf8d1ef64ada2b438c593b11e8668011d22 -->
## [2026-11-29 16:26:17] iter 002 | REJECT
- In `crc16_stream_core`, replace the eight-step loop in `update_crc` with a combinational calculation that forms an eight-bit `x` by XORing the selecte

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-29 16:29:15] iter 003 | REJECT
- Replace `update_crc` and its 16-bit seed mux in `crc16_stream_core` with four `LUT6_2` instances that each produce a pair of terms from `t = x XOR (x 
