
<!-- event:61a042fe144d80ee6306d17ce22db1d9ef2632f16e782e2dd64341c7fa9087fa -->
## [2026-11-30 13:18:29] iter 001 | REJECT
- In `axil_rd_if`, replace the variable slice of `regs_flat` and its separate zero-data branch with eight shared, mutually exclusive word selects decode

<!-- event:2ebc0c784024f78c800ae6d9e883eaf8d1ef64ada2b438c593b11e8668011d22 -->
## [2026-11-30 13:21:37] iter 002 | REJECT
- In `axil_regbank`, replace the `write_count_reg` feedback increment and its fabric register with a single DSP48E1 accumulator configured for registere

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-30 13:24:30] iter 003 | REJECT
- In `axil_rd_if`, separate the `rdata_reg` update from the response control block and give it a shared synchronous clear asserted by `rst` or an accept
