
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-28 19:37:06] iter 001 | ACCEPT [NEW BEST]
- Replace the eight-term sum feeding `y_out` with eight independent signed 16×16 products, using signed 32-bit product words and allowing Vivado to map 

<!-- event:d42ec7c27d2155e42cf13b65059859c4a8c4206a8d590faa08a9985d755b7468 -->
## [2026-11-28 19:42:24] iter 002 | ACCEPT [NEW BEST]
- Keep `d[0]` as the signed input capture register and replace `d[1:7]`, `p0` through `p7`, and the compressor tree through `fir_sum` with transposed ta

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-28 19:47:44] iter 003 | REJECT
- Replace `d[0]` and the inferred `d[0] * COEFFICIENT + next_tap` register pattern with eight DSP48E1s, each multiplying the sign-extended `x_in` and it

<!-- event:2d0a32e8b9932981346c42c3a3b7c3464c8d137e938fcb61f6c4314c7c419044 -->
## [2026-11-28 19:51:42] iter 004 | REJECT
- Replace `d[0]` and the inferred `d[0] * COEFFICIENT + next_tap` registers with eight DSP48E1s that multiply the current signed `x_in` by each independ

<!-- event:20ae74168c1b400f9802e3784c1976a876bb06158d6d7ac441cccf3754c8cfd1 -->
## [2026-11-28 19:55:02] iter 005 | REJECT
- Replace `d[0]` and each inferred `d[0] * COEFFICIENT + next_tap` register with a fabric signed 16×16 constant product of `x_in` captured at the origin

<!-- event:f76bb65dfcaad86c411534efe1897efc64533efa691c1a6a511acc5744161954 -->
## [2026-11-28 19:58:39] iter 006 | REJECT
- Replace `d[0]` with synchronously reset fabric registers that capture each signed constant product of `x_in` on the original input-capture edge, and r
