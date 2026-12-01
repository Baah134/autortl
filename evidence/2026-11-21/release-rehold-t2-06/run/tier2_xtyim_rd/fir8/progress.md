
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-28 15:02:06] iter 001 | ACCEPT [NEW BEST]
- Replace the eight-term expression feeding `y_out` with eight independent signed 16×16 products feeding a combinational 3:2 carry-save tree that reduce

<!-- event:d42ec7c27d2155e42cf13b65059859c4a8c4206a8d590faa08a9985d755b7468 -->
## [2026-11-28 15:06:31] iter 002 | ACCEPT [NEW BEST]
- Replace `p0`–`p7` and the four `compress3` layers with a single column-balanced 3:2 reduction of compile-time signed-digit partial products, using two

<!-- event:79d3316934e8191be36823a91635bdbf27a385745101937127e4aa8adf83f875 -->
## [2026-11-28 15:15:42] iter 003 | REJECT
- Replace the seed’s `result = row_a + row_b` with four 8-bit slice adders sized for two `CARRY4` cells each, computing each lower slice’s generate from

<!-- event:2d0a32e8b9932981346c42c3a3b7c3464c8d137e938fcb61f6c4314c7c419044 -->
## [2026-11-28 15:17:37] iter 004 | REJECT
- no candidate survived the ladder (standard: duplicate or scoped parameter 'SLOT_A' unsupported); tried: Replace the fixed slot-order operand selection in `reduce.full_adder`, `reduce.half_adder`, and `reduce.pass_bits` with 

<!-- event:20ae74168c1b400f9802e3784c1976a876bb06158d6d7ac441cccf3754c8cfd1 -->
## [2026-11-28 15:19:28] iter 005 | REJECT
- no candidate survived the ladder (standard: duplicate or scoped parameter 'HEIGHT' unsupported); tried: Insert one combinational precompression layer between `columns` heap population and `reduce`, grouping occupied slots in

<!-- event:f76bb65dfcaad86c411534efe1897efc64533efa691c1a6a511acc5744161954 -->
## [2026-11-28 15:24:12] iter 006 | REJECT
- In the editable `fir8` top, replace the target-63 and target-42 passes of `reduction_schedule` and their matching `reduce` logic with one combinationa
