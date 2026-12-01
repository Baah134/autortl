# PLAN — iteration 3

## Current state assessment

The verified incumbent closes timing at 95 LUTs and 254 FFs, with WNS of +5.716 ns and WHS of +0.168 ns. Both read-path trials passed verification and timing, but the one-hot mux raised utilization to 136 LUTs and the shared clear tied the incumbent at 95. In Vivado 2025.2 on the `xc7a35tcpg236-1`, the fixed 10 ns out-of-context flow checks internal clocked paths, and TIMING-18 reflects the unconstrained data ports. Promote only with evaluator ACCEPT and zero failed criteria, verified tool exits, standalone `TEST PASSED` from the frozen independent integration checker, `SYNTH_COMPLETE`, valid routed reports and metric receipts, and `timing_met=true` with nonnegative WNS and WHS. The routed result must use fewer than 95 LUTs, or exactly 95 LUTs with fewer than 254 FFs. The top’s declared numeric latency is unknown, so its missing annotation does not affect acceptance.

## Hypothesis

Mapping `WRITE_COUNT` to a single DSP48E1 accumulator can replace the fabric incrementer and its storage, yielding fewer than 95 routed LUTs while preserving cycle behavior and closing setup and hold.

## Instruction for generator

In `axil_regbank`, target only the `write_count_reg` update currently written as a `wr_en`-guarded 32-bit increment, and request Vivado DSP inference locally with `use_dsp` so the DSP48E1 P register implements the existing counter stage. Use feedback plus one, with `wr_en` as the accumulator enable and active-high synchronous `rst` clearing the accumulator with priority over enable, and expose the low 32 registered bits at index 7 to preserve modulo-\(2^{32}\) behavior and pre-edge snapshots on simultaneous reads and writes. Preserve the original `wr_en` qualification so every committed in-range write counts, including zero-strobe writes and writes to read-only indices, and keep the seed’s read mux, handshakes, response holds and unannotated `axil_regs` interface. Check the counter recurrence across hold, reset coincident with a write, and `0xFFFFFFFF` rollover, then confirm from retained implementation evidence that the counter mapped to one DSP48E1 and test the LUT hypothesis against routed utilization.