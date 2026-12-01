# P1: UART command accelerator on the Basys 3 (December 1, 2026)

The owner authorised this run in the session that built P1. The board ran
the bitstream archived in
[p1-uart-accel-01](../p1-uart-accel-01/README.md)
(`implementation/uart_accel.bit`, SHA-256 prefix `54d39e31`): the
harness-built `cmd_router` and the unedited CRC-16 and FIR16 winners. The
host script is `hardware/basys3/projects/uart_accel/scripts/accel_test.py`.
It checks every reply byte against the Python model, which is built on the
independent `hwsuite` core models. Serial port COM10, 115200 baud, seed 2026.

| Run | File | Result |
|---|---|---|
| Programming | `program.log` | `programmed xc7a35t_0` |
| Smoke | `smoke_2000.json` | 2,000 commands, 0 mismatches: PASS |
| Main | `run_50000.json` | **50,000 commands, 0 mismatches**, 32 restarts (a UART break every 100 chunks of 16), 51.2 s: PASS |
| Wrong-model control | `wrong_model_2000.json` | FAIL as required: 893 of 2,000 commands differ |

The command mix is about 45% CRC, 45% FIR and 5% unknown opcodes. The CRC
and FIR edge cases come first: CRC check frames, and FIR impulses,
saturation and alternating extremes.

**Why the wrong-model control matters.** The wrong model's CRC frames start
at 0x0000 instead of 0xFFFF. Its failure shows that the host check really
compares the board's bytes with the model. A loopback, an empty read or the
model compared with itself would also "pass". Its first mismatch shows the
board returning `01 b1 29 01` for the last byte of "123456789": the
standard CRC-16/CCITT-FALSE check value 0x29B1, with the frame-end flag set.
