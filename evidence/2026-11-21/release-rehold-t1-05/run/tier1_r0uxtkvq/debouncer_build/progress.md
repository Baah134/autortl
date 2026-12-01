
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-26 03:54:44] iter 001 | ACCEPT [NEW BEST]
- In `debouncer_top`, replace the direct `u_debouncer` instance with four always-enabled `FDRE` registers on `clk`, using `rst` on their dedicated synch

<!-- event:2ebc0c784024f78c800ae6d9e883eaf8d1ef64ada2b438c593b11e8668011d22 -->
## [2026-11-26 03:57:21] iter 002 | REJECT
- In `debouncer_top`, replace the seed’s `count_next` and `clean_next` equations and reset process with four always-enabled `FDRE`s on `clk`, one `LUT6_

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-26 04:00:21] iter 003 | REJECT
- In the seed’s `debouncer_top`, replace `mismatch`, `count_next`, `clean_next`, and the reset process with four always-enabled `FDRE`s on `clk`, one `L

<!-- event:2d0a32e8b9932981346c42c3a3b7c3464c8d137e938fcb61f6c4314c7c419044 -->
## [2026-11-26 04:03:02] iter 004 | REJECT
- In `debouncer_top`, replace the seed’s `count_next` equations with a `CARRY4` configured to add one to the three-bit count, using its low three sum ou
