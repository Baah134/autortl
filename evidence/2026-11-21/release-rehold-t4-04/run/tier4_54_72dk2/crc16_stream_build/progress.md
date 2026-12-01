
<!-- event:61a042fe144d80ee6306d17ce22db1d9ef2632f16e782e2dd64341c7fa9087fa -->
## [2026-11-29 21:35:47] iter 001 | REJECT
- Remove the separate `frame_crc` register and its accepted-last reload, and feed `update_crc` from `slot_crc` when `slot_last` is clear or from `0xFFFF

<!-- event:2ebc0c784024f78c800ae6d9e883eaf8d1ef64ada2b438c593b11e8668011d22 -->
## [2026-11-29 21:38:29] iter 002 | REJECT
- In `crc16_stream_core`, remove `frame_crc` and its accepted-last reload, and synchronously set `slot_last` on reset so the empty slot seeds the next a

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-29 21:41:31] iter 003 | REJECT
- In `crc16_stream_core`, remove `frame_crc` and replace the seed-select-plus-eight-step CRC pattern with explicit GF(2) XOR equations factored around t
