
<!-- event:61a042fe144d80ee6306d17ce22db1d9ef2632f16e782e2dd64341c7fa9087fa -->
## [2026-11-25 23:32:50] iter 001 | REJECT
- Replace the direct `u_debouncer` instance inside `debouncer_top` with four `FDRE` registers and two `LUT6_2` primitives, preserving the exact ports an

<!-- event:2ebc0c784024f78c800ae6d9e883eaf8d1ef64ada2b438c593b11e8668011d22 -->
## [2026-11-25 23:38:42] iter 002 | REJECT
- Replace `u_debouncer` inside `debouncer_top` with three FDRE state bits that advance on mismatches through `000 → 001 → 010 → 101 → 011 → 111 → 110 → 

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-25 23:44:19] iter 003 | REJECT
- Replace `u_debouncer` inside `debouncer_top` with three shift-state `FDRE`s and one `clean` `FDRE`, preserving the exact interface and `// @latency 0`

<!-- event:2d0a32e8b9932981346c42c3a3b7c3464c8d137e938fcb61f6c4314c7c419044 -->
## [2026-11-25 23:48:55] iter 004 | REJECT
- Replace `u_debouncer` only inside `debouncer_top` with three `FDRE` shift-state bits and one `FDRE` driving registered `clean`, preserving the scalar 
