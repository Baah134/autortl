# PLAN — iteration 3

## Current state assessment

The verified incumbent closes timing at 95 LUTs and 254 FFs, with setup WNS of +5.716 ns and hold WHS of +0.168 ns. Iteration 1’s one-hot read mux increased usage to 136 LUTs, and iteration 2’s read-data clear refactor tied the incumbent. Use the frozen independent top-level testbench and require static/interface checks, successful `xvlog`, `xelab` and `xsim -runall` exits, standalone `TEST PASSED`, successful Vivado completion with `SYNTH_COMPLETE`, and valid retained routed metrics and receipts. Promotion requires evaluator ACCEPT with zero failed criteria, `timing_met=true`, nonnegative WNS and WHS, and a routed tuple below `(95, 254)`. The fixed Vivado 2025.2 flow uses a 10 ns `clk` on `xc7a35tcpg236-1`. The TIMING-18 advisory reflects unconstrained data I/O in this out-of-context flow, so routed slack covers internal clocked paths. The top’s numeric latency is unknown and its missing annotation passes the annotation check.

## Hypothesis

Recasting `WRITE_COUNT` as four-bit groups with shared toggle conditions can reduce routed usage below 95 LUTs by packing pairs of next-state functions into 7-series LUT6_2 resources, with the same counter state and no DSP48 or BRAM cost, if packing savings exceed the prefix logic overhead.

## Instruction for generator

In the supplied `axil_regbank`, replace the enabled 32-bit `write_count + 32'd1` with eight four-bit groups, each sharing a toggle enable formed from `wr_en` and the all-ones reduction of every lower group’s pre-edge bits, with group zero using `wr_en` directly. Compute each bit’s next value by XORing its current value with the group enable qualified by all lower bits within that group, expressing the paired functions with shared inputs to give Vivado a LUT6_2 packing opportunity. Preserve synchronous reset to zero, all 32 bits, same-edge modulo-\(2^{32}\) increment on every committed in-range write regardless of index or strobes, and hold otherwise, with reads still capturing the pre-edge count on a coincident commit. Keep the seed’s read selector and response logic, preserve exact handshake and payload cycles, and review group-boundary carries, full wrap, zero-strobe and read-only writes, rejected addresses, and reset with a pending write.