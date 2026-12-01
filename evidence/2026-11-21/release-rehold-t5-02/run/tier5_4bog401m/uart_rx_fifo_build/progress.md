
<!-- event:b506afc0511c9f12af719b004a257eaa4339ef00b7d9330ea28ddf1ef03efdb7 -->
## [2026-11-30 02:31:29] iter 001 | ACCEPT [NEW BEST]
- In `rx_fifo`, replace the `out_valid ? storage[read_ptr] : 8'b0` output mux with a head storage register that drives `out_data` directly, and use the 
