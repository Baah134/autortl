
<!-- event:61a042fe144d80ee6306d17ce22db1d9ef2632f16e782e2dd64341c7fa9087fa -->
## [2026-11-30 02:04:01] iter 001 | REJECT
- In `axil_rd_if`, replace `reg_offset`, the variable part-select of `regs_flat`, and the separate out-of-range `rdata_reg` branch with eight shared one

<!-- event:2ebc0c784024f78c800ae6d9e883eaf8d1ef64ada2b438c593b11e8668011d22 -->
## [2026-11-30 02:10:10] iter 002 | REJECT
- In `axil_rd_if`, keep `reg_offset` and the indexed `regs_flat` slice, and replace the out-of-range data branch with a shared synchronous clear for all

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-30 02:16:28] iter 003 | REJECT
- In `axil_regbank`, target only the `write_count_reg` update currently written as a `wr_en`-guarded 32-bit increment, and request Vivado DSP inference 
