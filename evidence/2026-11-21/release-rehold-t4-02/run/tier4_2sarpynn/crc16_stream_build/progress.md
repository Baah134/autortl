
<!-- event:61a042fe144d80ee6306d17ce22db1d9ef2632f16e782e2dd64341c7fa9087fa -->
## [2026-11-29 16:52:12] iter 001 | REJECT
- Remove `frame_crc` and its sequential assignments in `crc16_stream_core`, and feed `update_crc` from `slot_crc` when `slot_last` is clear and from `0x
