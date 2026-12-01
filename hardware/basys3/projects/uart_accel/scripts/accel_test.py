"""Drive the UART command accelerator on the Basys 3 and check every reply.

The PC sends a UART break (restarting the router, the CRC frame and the FIR
history), then sends 3-byte commands in chunks of at most 16 and checks each
chunk's replies byte for byte against the Python model (accel_model.py,
built on the independent hwsuite core models). --restart-every sends extra
breaks between chunks. --wrong-model checks against a model whose CRC frames
start at 0x0000 and must FAIL, which shows the check can tell the difference.

    python scripts/accel_test.py --commands 50000
    python scripts/accel_test.py --commands 2000 --wrong-model     # must FAIL
"""
from __future__ import annotations

import argparse
import json
import random
import sys
import time

import serial

from accel_model import AccelModel, random_commands, reply_length

sys.path.insert(0, str(__import__("pathlib").Path(__file__).resolve().parents[3] / "fir4_on_board" / "scripts"))
from fir_test import find_port  # noqa: E402  (FTDI port discovery shared with the FIR4 board test)


def restart(ser, model):
    ser.send_break(duration=0.01)
    time.sleep(0.02)
    ser.reset_input_buffer()
    model.reset()


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--port")
    parser.add_argument("--commands", type=int, default=50000)
    parser.add_argument("--chunk", type=int, default=16, help="commands per chunk (at most 16)")
    parser.add_argument("--restart-every", type=int, default=500, help="chunks between extra breaks (0 = none)")
    parser.add_argument("--seed", type=int, default=2026)
    parser.add_argument("--wrong-model", action="store_true")
    parser.add_argument("--json", help="write the result record here")
    args = parser.parse_args(argv)
    if not 1 <= args.chunk <= 16:
        parser.error("--chunk must be 1..16 (the command FIFO holds 64 bytes)")

    rng = random.Random(args.seed)
    model = AccelModel(wrong=args.wrong_model)
    cmds = random_commands(rng, args.commands)
    port = args.port or find_port()
    mismatches, restarts, done, first_bad = 0, 1, 0, None
    start = time.time()
    with serial.Serial(port, 115200, timeout=2) as ser:
        restart(ser, model)
        for c0 in range(0, len(cmds), args.chunk):
            chunk = cmds[c0:c0 + args.chunk]
            want = b"".join(model.reply(cmd) for cmd in chunk)
            ser.write(b"".join(chunk))
            got = ser.read(len(want))
            if got != want:
                offset = 0
                for cmd in chunk:                 # count commands whose reply differs
                    n = reply_length(cmd[0])
                    mismatches += got[offset:offset + n] != want[offset:offset + n]
                    offset += n
                if first_bad is None:
                    first_bad = {"command_index": c0, "sent": b"".join(chunk).hex(), "expected": want.hex(), "got": got.hex()}
                restart(ser, model)          # resynchronise; the model restarts too
                restarts += 1
            done += len(chunk)
            if args.restart_every and (c0 // args.chunk + 1) % args.restart_every == 0:
                restart(ser, model)
                restarts += 1
            if done % 5000 < args.chunk:
                print(f"{done} commands, {mismatches} mismatches", flush=True)
    record = {"port": port, "commands": done, "mismatches": mismatches, "restarts": restarts,
              "seed": args.seed, "wrong_model": args.wrong_model, "seconds": round(time.time() - start, 1),
              "first_mismatch": first_bad}
    print(json.dumps(record))
    if args.json:
        with open(args.json, "w", encoding="utf-8", newline="\n") as out:
            out.write(json.dumps(record, indent=2) + "\n")
    passed = mismatches == 0
    print("PASS" if passed else "FAIL")
    return 0 if passed else 1


if __name__ == "__main__":
    sys.exit(main())
