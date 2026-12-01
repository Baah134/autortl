# P1: UART command accelerator, simulation and bitstream (December 1, 2026)

The v1.2 plan's P1 board project, up to the bitstream. AutoRTL built the
command router from a spec. The system around it (UART, the CRC-16 and FIR16
harness winners, the router) matches an independent Python model in
simulation, and it implements at 100 MHz with timing met. **The board run has
not been done; it needs the owner's go-ahead.** Project:
[`hardware/basys3/projects/uart_accel`](../../../hardware/basys3/projects/uart_accel/README.md).
Branch `claude/p1-uart-accel`.

| Step | Folder | Result |
|---|---|---|
| Testbench qualification | `qualification/` | QUALIFIED: the reference passes and 13/13 mutants fail. Testbench SHA-256 prefix `f2ac74ed`. |
| Harness build | `harness-run/` (`console.txt`) | `done`. Baseline won: 35 LUTs / 54 FFs, WNS +6.451 ns out of context. Iterations 1 and 2 were rejected at 50 and 45 LUTs. 7 model calls, 298 Vivado-seconds, 487 s wall. Winner `cmd_router_best.v`, SHA-256 prefix `372bb2db`. Spec prefix `5a08f3f7`. |
| Winner alone, qualified testbench | `winner-only/sim.log` | TEST PASSED. 3,933 commands (1,708 CRC, 1,758 FIR, 467 unknown), 72 resets (12 partial command, 25 core pending, 55 reply pending), 19,071 reply stalls. |
| System sim, harness router | `system-sim/` | PASS. 1,500 commands, 14 breaks, 5,103/5,103 reply bytes match the model. |
| System sim, wrong model | `system-sim-wrong-model/` | FAIL as required: 1,332 errors. |
| System sim, reference router | `system-sim-reference-router/` | PASS. 600 commands, 9 breaks, 1,994/1,994 bytes. This checked the glue before the harness ran. |
| Implementation | `implementation/` | 0 warnings, 0 critical warnings. Setup +2.832 ns, hold +0.083 ns. In total: 297 LUTs, 464 FFs, 9 DSPs. Router 38/54, CRC 15/34, FIR 148/277. Bitstream `uart_accel.bit`, SHA-256 prefix `54d39e31`. |
| Board | — | Not run (owner-gated). |

## Notes

- **A lint refusal cost no model calls** (`harness-run-lint-refusal-console.txt`). The first spec used the top's own name for its module, marked the latency unknown, and left the protocol off the external ports. The harness refused it at structural lint before any model call. The fix changed only names and metadata; the behaviour text did not change.
- **The testbench was qualified twice.** The first pass (not archived) was also QUALIFIED, but only 4 resets landed with a core request pending, against a coverage floor of 3. The reset rate was doubled, and this archive holds the second qualification, the one the harness used.
- Raw tool logs are kept byte-for-byte and so contain the local run paths, as all earlier evidence does.
- The cores are read in place from their archived winners and were not copied. `harness-run/` omits the simulator scratch folders (`xsim.dir`, `.Xil`) and binary waveform and database files.
