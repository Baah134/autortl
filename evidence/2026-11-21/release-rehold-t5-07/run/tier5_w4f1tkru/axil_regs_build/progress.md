
<!-- event:61a042fe144d80ee6306d17ce22db1d9ef2632f16e782e2dd64341c7fa9087fa -->
## [2026-11-30 19:38:45] iter 001 | REJECT
- In `axil_rd_if`, replace `word_offset`, the variable 32-bit slice of `regs_flat`, and the outer read-data range mux with eight shared one-hot selects 

<!-- event:2ebc0c784024f78c800ae6d9e883eaf8d1ef64ada2b438c593b11e8668011d22 -->
## [2026-11-30 19:44:42] iter 002 | REJECT
- In `axil_rd_if`, replace the `araddr[5]` ternary on the `rdata_q` update with a synchronous clear that takes priority over capture and asserts on `rst

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-30 19:50:55] iter 003 | REJECT
- In the supplied `axil_regbank`, replace the enabled 32-bit `write_count + 32'd1` with eight four-bit groups, each sharing a toggle enable formed from 
