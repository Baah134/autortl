
<!-- event:61a042fe144d80ee6306d17ce22db1d9ef2632f16e782e2dd64341c7fa9087fa -->
## [2026-11-29 20:52:48] iter 001 | REJECT
- Remove `frame_crc` and its per-accept frame-end assignment, and feed the existing `crc_update` with `0xFFFF` when retained `slot_last` is set or with 

<!-- event:2ebc0c784024f78c800ae6d9e883eaf8d1ef64ada2b438c593b11e8668011d22 -->
## [2026-11-29 20:58:53] iter 002 | REJECT
- In `crc16_stream_core`, remove `frame_crc` and replace the loop-based `crc_update` and iteration 1’s full-width seed select with a factored byte updat

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-29 21:05:02] iter 003 | REJECT
- In `crc16_stream_core`, replace `frame_crc` and the loop-based `crc_update` with feedback from `slot_crc`, using retained `slot_last` to select the `0
