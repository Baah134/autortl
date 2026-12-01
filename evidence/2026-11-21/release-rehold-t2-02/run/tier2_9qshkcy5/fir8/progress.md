
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-26 09:05:19] iter 001 | ACCEPT [NEW BEST]
- Replace the eight-term multiply-add expression driving `y_out` with eight independent signed 16×16 products, each explicitly 32 bits, and reduce them 

<!-- event:d42ec7c27d2155e42cf13b65059859c4a8c4206a8d590faa08a9985d755b7468 -->
## [2026-11-26 09:09:18] iter 002 | ACCEPT [NEW BEST]
- Replace the seed’s `p0`–`p7` product inputs and `sum_10`–`fir_sum` reduction in a compile-time branch selected only when all eight coefficient values 

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-26 09:16:36] iter 003 | REJECT
- In `default_coefficients`, replace only the final `exact_sum` addition of `sum_row` and `carry` with three blocks covering bits 7–0, 15–8, and 22–16, 

<!-- event:2d0a32e8b9932981346c42c3a3b7c3464c8d137e938fcb61f6c4314c7c419044 -->
## [2026-11-26 09:20:37] iter 004 | REJECT
- In the seed’s `default_coefficients` branch, replace `sample`, `row`, and the `compress23` reduction through `sum_row` and `carry` with a 23-column Da

<!-- event:76cad1b1a61611b20401ea55df715d8708bc989248b0431ee19b5a282dc27bbd -->
## [2026-11-26 09:24:24] iter 005 | ACCEPT [NEW BEST]
- Inside `default_coefficients`, replace `sample`, `row`, and the `compress23` tree through `sum_row` and `carry` with a 23-column Dadda bit heap built 

<!-- event:f76bb65dfcaad86c411534efe1897efc64533efa691c1a6a511acc5744161954 -->
## [2026-11-26 09:28:57] iter 006 | REJECT
- In `default_coefficients.reduce_stage.reduce_column`, replace the fixed first-slot operand selection with a compile-time permutation of live prior-sta
