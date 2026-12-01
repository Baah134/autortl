# PLAN — iteration 3

## Current state assessment

Iteration 1 recovered setup timing by driving `out_data` directly from a registered FIFO head, removing the pointer-to-RAM-to-pad path that failed at −1.284 ns in the baseline. Iteration 2 narrowed the UART phase counter and is the verified incumbent at 57 LUTs, 59 FFs, +0.538 ns setup WNS, and +0.051 ns hold WHS. Those measurements establish the promotion target, and their provenance is separate from the generation seed. The top’s numeric latency is unknown, so the top stays unannotated and its observable cycles remain fixed.

## Hypothesis

Expanding the FIFO tail ring by one physical address should remove both explicit wrap checks while fitting the same 7-series distributed RAM depth, giving a testable chance of reducing routed LUTs with the registered output path intact and no DSP48 or BRAM use.

## Instruction for generator

In the seed’s `rx_fifo`, for `ADDR_BITS=2..4`, expand `tail` to `DEPTH` slots and replace both `TAIL_LAST` compare-and-clear updates with natural `ADDR_BITS`-wide modulo increments on their existing enables, retaining the single-slot tail for `ADDR_BITS=1`. Keep `count`, the registered head, valid and overflow, and the existing push, pop and head-selection rules, so the tail holds at most `DEPTH-1` bytes and a full simultaneous pop and push promotes the old tail head while writing the spare slot. Check wraparound and full replacement across the supported depths, empty writes, last-byte replacement, stalls, overflow timing and synchronous reset priority against the queue contract, then run the frozen independent integration checker and all deterministic gates. Promote as an objective gain only with evaluator ACCEPT and zero failed criteria, successful tool exits and the required `TEST PASSED` and `SYNTH_COMPLETE` markers, and valid retained routed reports under the fixed 10 ns chip-top constraints showing `timing_met=true`, WNS and WHS both at least zero, and fewer than 57 LUTs or exactly 57 LUTs with fewer than 59 FFs.