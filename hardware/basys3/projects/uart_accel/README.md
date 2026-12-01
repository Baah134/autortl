# UART command accelerator (v1.2 P1)

The PC sends 3-byte commands over the Basys 3's USB UART. The FPGA routes
each command to a harness-built compute core and sends the result back, and
a Python model checks every reply byte. The protocol block, a command
router, was built by AutoRTL from a spec. The two cores are earlier harness
winners, unedited. Only the board wiring is hand-written.

```
PC ──UART──> uart_rx ─> 64-byte FIFO ─> cmd_router ─┬─> crc16_stream ─┐
PC <─UART─── uart_tx <───────────────── (replies) <─┴─> fir16_sym ────┘
```

| Block | Origin | File |
|---|---|---|
| `cmd_router` | **harness-built for P1** from [`spec/design_spec.json`](spec/design_spec.json) (7 model calls) | [`rtl/cmd_router.v`](rtl/cmd_router.v), byte-identical to the run's `cmd_router_best.v` |
| `crc16_stream` | harness winner, CRC-16/CCITT-FALSE | `evidence/2026-10-30/explore-tier4-02/run/crc16_stream_build/crc16_stream_best.v` (read in place) |
| `fir16_sym` | harness winner, 16-tap symmetric FIR | `evidence/2026-11-02/fir16-ooc-02/run/fir16_sym_best.v` (read in place) |
| `uart_accel_top` | hand-written glue: wiring, reset, LEDs | [`rtl/uart_accel_top.v`](rtl/uart_accel_top.v) |
| UART, FIFO | hand-written, shared | `../../uart_echo/rtl`, `../../harness_winners/rtl/shell_fifo.v` |

## Protocol

Each command is exactly 3 bytes `OP A B`:

| Command | Reply | Meaning |
|---|---|---|
| `01 A B` | `01 crc_lo crc_hi last` | Feed data byte A to the CRC. B ≠ 0 ends the frame. The reply is the CRC of the frame so far. |
| `02 A B` | `02 y_lo y_hi` | One signed 16-bit FIR sample `{B, A}`. The reply is the filter output. |
| anything else | `EE OP` | Unknown opcode. The framing still holds. |

A UART break restarts the router, the CRC frame and the FIR history. The PC
keeps at most 16 commands outstanding (the FIFO holds 64 bytes). LD0–LD7
count reply bytes, LD14 latches on a break, and LD15 latches if the command
FIFO ever overflows.

## How it was verified

The full record, with a hashed manifest, is in
[evidence/2026-12-01/p1-uart-accel-01](../../../../evidence/2026-12-01/p1-uart-accel-01/README.md).

1. **The contract came first.**
   - [`spec/cmd_router_tb.v`](spec/cmd_router_tb.v) was written from the spec alone. It drives random commands, randomly stalled replies, core models with random latency and backpressure, and random resets.
   - It checks every reply byte, every core request, the one-command-at-a-time rule and the valid/ready hold rules.
   - It was qualified before the harness ran: it passes the hand reference ([`spec/qualification`](spec/qualification)) and fails all 13 mutants.
2. **Harness build.**
   - Out of context at 100 MHz, minimising LUTs.
   - The baseline was 35 LUTs / 54 FFs with setup slack +6.451 ns, and it won. Both optimisation attempts were larger (50 and 45 LUTs) and were rejected.
   - The run took 7 model calls and 8 minutes.
3. **Independent check.** The qualified testbench, run outside the harness on the winner file alone, passes. That run had 3,933 commands and 72 resets: 12 with a command half received, 25 with a core request pending and 55 with a reply pending.
4. **System simulation** ([`sim/tb_uart_accel_top.v`](sim/tb_uart_accel_top.v)): the whole top with real UART frames.
   - The expected replies come from [`scripts/accel_model.py`](scripts/accel_model.py), which is built on the independent `hwsuite` core models.
   - 1,500 commands and 14 breaks: 5,103 of 5,103 reply bytes match.
   - The wrong-model control, whose CRC frames start at 0x0000, must fail and does, with 1,332 errors.
5. **Implementation.**
   - 0 warnings, 0 critical warnings; setup +2.832 ns, hold +0.083 ns at 100 MHz.
   - The whole design uses 297 LUTs, 464 FFs, 9 DSPs and no BRAM. The router takes 38 LUTs / 54 FFs, the CRC 15 / 34 and the FIR 148 / 277.
   - The bitstream is archived with the evidence.
6. **On the Basys 3** ([evidence](../../../../evidence/2026-12-01/p1-uart-accel-board-01/README.md), run with the owner's go-ahead):
   - **50,000 of 50,000 commands with 0 mismatches**, through 32 restarts, in 51 s.
   - The wrong-model control fails as required: 893 of 2,000 commands differ.

## Run it

From this folder:

```powershell
$vivado = "C:\AMDDesignTools\2025.2\Vivado\bin"
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/run_sim.ps1             # must PASS
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/run_sim.ps1 -Wrong      # must FAIL
New-Item -ItemType Directory -Force build | Out-Null
& "$vivado\vivado.bat" -mode batch -nojournal -log build/vivado_build.log -source scripts/build.tcl
```

On the board (owner-authorised runs only):

```powershell
& "$vivado\vivado.bat" -mode batch -nojournal -log build/program.log -source scripts/program.tcl -tclargs build/uart_accel.bit
python scripts/accel_test.py --commands 50000
python scripts/accel_test.py --commands 2000 --wrong-model     # must FAIL
```

To requalify the testbench, run `python spec/qualification/qualify_tb.py <absolute new dir>`.
