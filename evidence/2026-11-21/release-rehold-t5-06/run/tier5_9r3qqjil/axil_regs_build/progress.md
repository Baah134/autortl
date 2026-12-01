
<!-- event:61a042fe144d80ee6306d17ce22db1d9ef2632f16e782e2dd64341c7fa9087fa -->
## [2026-11-30 15:05:37] iter 001 | REJECT
- In `axil_rd_if`, replace `reg_offset`, the variable `regs_flat` slice and its outer zeroing mux with eight shared one-hot selects decoded from `araddr

<!-- event:2ebc0c784024f78c800ae6d9e883eaf8d1ef64ada2b438c593b11e8668011d22 -->
## [2026-11-30 15:09:00] iter 002 | REJECT
- In `axil_regbank`, replace the `write_count_reg + 32'd1` next-value expression with eight cascaded CARRY4 blocks, using each four-bit count slice dire

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-30 15:12:14] iter 003 | REJECT
- In `axil_rd_if`, replace the `araddr[5]` zeroing ternary on `rdata_reg` with a shared synchronous clear that asserts on `rst` or on an accepted AR wit
