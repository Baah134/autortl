# PLAN — iteration 1

## Current state assessment

The verified incumbent passed the frozen cycle-exact simulation and routes at 54 LUTs, 50 FFs, zero DSP48s and zero BRAM on the `xc7a35tcpg236-1`. At the fixed 10 ns `clk` period and zero I/O delays, setup WNS is −1.189 ns, hold WHS is +0.081 ns, and register-to-register WNS is +5.535 ns. The reported failing path runs from the FIFO read pointer through a RAMD32, LUT4 and OBUF to `out_data[7]`, making the FIFO output cone the first target. Top numeric latency is unknown, so the missing annotation is acceptable and every observable cycle remains binding. Require the static and interface checks, successful tool receipts, the unchanged independent testbench’s standalone `TEST PASSED` verdict, `SYNTH_COMPLETE`, valid retained routed metrics and evaluator `ACCEPT` with zero failures. Classify a passing candidate with `timing_met=true` and nonnegative routed WNS and WHS as timing recovery. A verified candidate that still misses timing qualifies only as timing progress if WNS strictly improves and WHS stays within the contract’s tolerance. Once timing is feasible, compare LUTs first and FFs second under matching constraints.

## Hypothesis

Making a registered byte the FIFO’s first storage slot should remove the RAMD32 and LUT4 from the output path and recover setup slack at the same transfer age, with an expected cost of eight head FFs and input selection logic.

## Instruction for generator

In `rx_fifo`, replace the `out_valid ? storage[read_ptr] : 8'b0` output mux with a head storage register that drives `out_data` directly, and use the circular LUTRAM for queued bytes behind that head while keeping total logical capacity at `2^ADDR_BITS` for `ADDR_BITS=1..4`. Load `wr_data` into the head on an accepted empty write or a simultaneous pop and push at occupancy one, promote the oldest tail byte on a pop at higher occupancy, clear the head on reset or a pop that empties the FIFO, and hold it otherwise. Preserve pre-edge push and pop decisions, full simultaneous replacement, tail pointer wrap, byte order, stall stability, the registered overflow pulse and synchronous reset priority, with the new head visible immediately after the same committing edge. Keep the UART and counter logic intact, keep all three testbench-instantiated children live under the top, and leave the top unannotated.