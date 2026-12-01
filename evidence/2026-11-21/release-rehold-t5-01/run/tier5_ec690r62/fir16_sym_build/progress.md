
<!-- event:61a042fe144d80ee6306d17ce22db1d9ef2632f16e782e2dd64341c7fa9087fa -->
## [2026-11-29 22:09:18] iter 001 | REJECT
- In `fir16_sym_core`, replace the slot-4 `accumulator` expression with a biased reduction that registers the sum of the four signed subtotals plus 1024

<!-- event:d42ec7c27d2155e42cf13b65059859c4a8c4206a8d590faa08a9985d755b7468 -->
## [2026-11-29 22:12:31] iter 002 | ACCEPT [NEW BEST]
- In `fir16_sym_core`, replace the slot-5 `rounded > 32767` and `rounded < -32768` branches with explicit saturation logic, keeping the exact 28-bit sig

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-29 22:15:54] iter 003 | REJECT
- In `fir16_sym_core`, replace the `positive_saturation`, `negative_saturation` and `saturated_low` logic with seven LUT6_2 instances for `saturated_low

<!-- event:2d0a32e8b9932981346c42c3a3b7c3464c8d137e938fcb61f6c4314c7c419044 -->
## [2026-11-29 22:19:27] iter 004 | REJECT
- In `fir16_sym_core`, replace the `biased_accumulator` addition and shift with one combinational DSP48E1 that adds one to the sign-extended 18-bit `acc

<!-- event:20ae74168c1b400f9802e3784c1976a876bb06158d6d7ac441cccf3754c8cfd1 -->
## [2026-11-29 22:25:31] iter 005 | REJECT
- In `fir16_sym_core`, replace the slot-5 `biased_accumulator` addition and the `positive_saturation` and `negative_saturation` equations with one combi
