# PLAN — iteration 3

## Current state assessment

Iteration 1 remains the verified incumbent at 52 routed LUTs, 54 slice FFs, four DSP48E1s, and zero BRAM, with setup WNS of +0.165 ns and hold WHS of +0.208 ns. Iteration 2’s stage-two DSP adder tied the incumbent on area and missed setup by 0.017 ns on the `v2`-to-`in_ready` path. That path remains placement-sensitive, and when both slots are full, `in_ready` must follow `out_ready` between clock edges.

## Hypothesis

Fusing the lane 0 and lane 1 multipliers, their fabric pair adder, and the `partial01` register into a two-DSP48E1 cascade should remove one fabric carry chain and 17 slice FFs while keeping the DSP count at four, with the input-to-`partial01` and ready-to-pad paths determining whether the candidate closes timing.

## Instruction for generator

In `elastic_dot4_core`, replace `product0`, `product1`, and the fabric addition and register for `partial01` with two DSP48E1s: zero-extend both lanes’ unsigned operands, send lane 0’s unregistered product through `PCOUT` to lane 1’s `PCIN`, and use lane 1’s ALU to add its own product with only its `PREG` enabled, taking all 17 low bits as `partial01`. Enable that `PREG` only on a non-reset input handshake, keep the lane 2/3 path and registered fabric final sum from the seed, and retain the combinational ready equations and synchronous valid-slot reset so stalls, simultaneous retire/advance/replace, off-edge reset behavior, and minimum transfer age two are preserved. Keep the exact `elastic_dot4` interface and top `// @latency 2`, and use the frozen independent scoreboard to check unsigned extrema through 260100, ordering and cycle behavior, with invalid payload left unspecified. Promote only with evaluator ACCEPT, passing static, compile, elaboration and simulation gates, verified receipts and markers, and valid routed reports under the fixed 10 ns chip-top constraints showing `timing_met=true`, WNS and WHS both nonnegative, and either fewer than 52 LUTs or 52 LUTs with fewer than 54 FFs.