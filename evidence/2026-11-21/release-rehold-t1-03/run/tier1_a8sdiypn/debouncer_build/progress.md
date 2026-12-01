
<!-- event:61a042fe144d80ee6306d17ce22db1d9ef2632f16e782e2dd64341c7fa9087fa -->
## [2026-11-26 00:48:53] iter 001 | REJECT
- Replace the direct `u_debouncer` instantiation with a four-register implementation inside `debouncer_top`, preserving its ports, `clk`, and `// @laten

<!-- event:2ebc0c784024f78c800ae6d9e883eaf8d1ef64ada2b438c593b11e8668011d22 -->
## [2026-11-26 00:52:23] iter 002 | REJECT
- Replace the direct `u_debouncer` instantiation in `debouncer_top` with four always-enabled `FDRE` registers and two explicit `LUT6_2` primitives, keep

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-26 00:55:40] iter 003 | REJECT
- Replace `u_debouncer` inside `debouncer_top` with three always-enabled `FDRE` state bits that follow `000 → 001 → 011 → 111 → 110 → 101 → 010 → 100 → 

<!-- event:63ce19e07823e315e8501a7bcac7fc46b9310a5a9bcecf053b8f5995c10102c7 -->
## [2026-11-26 00:58:48] iter 004 | ACCEPT [NEW BEST]
- Replace `u_debouncer` inside `debouncer_top` with three binary count `FDRE`s and one `clean` `FDRE`, all clocked by `clk`, always enabled and wired di
