
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-28 14:14:55] iter 001 | ACCEPT [NEW BEST]
- In `fir8`, replace the left-associated eight-term expression feeding `y_out` with eight independent signed 16×16 products feeding a fabric carry-save 

<!-- event:d42ec7c27d2155e42cf13b65059859c4a8c4206a8d590faa08a9985d755b7468 -->
## [2026-11-28 14:18:14] iter 002 | ACCEPT [NEW BEST]
- Keep `d[0]` as the input capture register and replace `d[1]` through `d[7]`, the eight tap-specific products, the `compress3` tree and the final `tota

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-28 14:21:52] iter 003 | REJECT
- Replace `d[0]` and the eight inferred multiply/add assignments with eight DSP48E1 tap stages that capture signed `x_in × Ck` in `MREG` on the original

<!-- event:2d0a32e8b9932981346c42c3a3b7c3464c8d137e938fcb61f6c4314c7c419044 -->
## [2026-11-28 14:25:42] iter 004 | REJECT
- Replace the seed’s `d[0]` capture and eight inferred multiply/add assignments with signed per-tap products of `x_in` and `C0` through `C7`, captured i

<!-- event:20ae74168c1b400f9802e3784c1976a876bb06158d6d7ac441cccf3754c8cfd1 -->
## [2026-11-28 14:28:48] iter 005 | REJECT
- In `fir8`, replace `d[0]` and the eight inferred multiply/add assignments with signed 16×16 constant products of `x_in` and `C0` through `C7` in fabri

<!-- event:f76bb65dfcaad86c411534efe1897efc64533efa691c1a6a511acc5744161954 -->
## [2026-11-28 14:32:34] iter 006 | REJECT
- Replace `d[0]` with eight signed 32-bit products captured from `x_in` on the original sample edge, and replace `sum1` through `sum7` with registered c
