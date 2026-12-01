# PLAN — iteration 5

## Current state assessment

The verified incumbent closes timing at 7 LUTs and 9 FFs, with routed setup WNS of +0.553 ns and hold WHS of +0.135 ns. Iteration 1 already tried natural 8-bit wraparound, and the comparator changes in iterations 2–4 routed at 10–12 LUTs, so this iteration targets the counter’s physical mapping. Top numeric latency is unknown and requires no annotation. Promote only with final evaluator ACCEPT, verified tool exits, standalone `TEST PASSED` from the frozen testbench, `SYNTH_COMPLETE`, and valid routed receipts showing `timing_met=true`, nonnegative setup and hold slack, and either fewer than 7 LUTs or 7 LUTs with fewer than 9 FFs in the fixed 10 ns `clk` chip-top flow.

## Hypothesis

Mapping the modulo-256 increment directly onto two cascaded CARRY4s can absorb the increment and rollover in dedicated carry logic and bring routed usage below 7 LUTs while retaining 9 FFs and using zero DSP48s or BRAMs.

## Instruction for generator

Replace the seed’s counter update with an 8-bit phase register whose next value comes from the XOR outputs of two cascaded CARRY4s, using the phase bits as propagate inputs, zero on the data inputs, an initial carry of one, and the low block’s final carry to feed the high block. Preserve the interface and active-high synchronous reset priority, clearing both registers on reset and otherwise loading `pwm_out` from the strict unsigned comparison of the pre-edge phase against the duty sampled on that edge. Check the narrowing against the frozen source by induction from reset, including that the source’s upper 24 bits stay zero through the 255-to-0 transition, and add no initialization or pipeline stage. Use an independent cycle-by-cycle reference for all 256 phase and duty values, duty changes across adjacent edges, and reset at rollover, qualifying the check against equality-inclusive and post-increment comparison mutants and retaining any counterexamples.