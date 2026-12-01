"""Python model of the UART command accelerator, shared by the simulation
vector generator and the board test.

The core models are the independent ones in ../../harness_winners/hwsuite
(written from the frozen curriculum specifications, not from harness output).
This module adds only the command protocol from ../spec/design_spec.json:

    01 A B -> 01 crc_lo crc_hi last   (CRC byte A; B != 0 ends the frame)
    02 A B -> 02 y_lo y_hi            (FIR sample {B, A}, signed)
    other  -> EE OP
"""
from __future__ import annotations

import random
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / "harness_winners"))
from hwsuite.models import Crc16Stream, Fir16Sym  # noqa: E402

OP_CRC, OP_FIR, OP_BAD = 0x01, 0x02, 0xEE


def reply_length(op: int) -> int:
    return {OP_CRC: 4, OP_FIR: 3}.get(op, 2)


class AccelModel:
    """Replies to 3-byte commands; reset() matches a UART break on the board."""

    def __init__(self, wrong: bool = False):
        # The wrong twin uses the CRC model's wrong variant (frames start at 0x0000).
        self.crc = Crc16Stream(wrong=wrong)
        self.fir = Fir16Sym()

    def reset(self):
        self.crc.reset()
        self.fir.reset()

    def reply(self, cmd: bytes) -> bytes:
        op, a, b = cmd
        if op == OP_CRC:
            return bytes([OP_CRC]) + self.crc.step(bytes([a, b]))
        if op == OP_FIR:
            return bytes([OP_FIR]) + self.fir.step(bytes([a, b]))
        return bytes([OP_BAD, op])


def random_commands(rng: random.Random, count: int) -> list[bytes]:
    """CRC and FIR commands with the cores' own edge cases first, then random
    ones, mixed with about 5% unknown opcodes."""
    crc_lead = Crc16Stream().leading()
    fir_lead = Fir16Sym().leading()
    cmds = [bytes([OP_CRC]) + tx for tx in crc_lead] + [bytes([OP_FIR]) + tx for tx in fir_lead]
    cmds += [bytes([op, 0x00, 0x00]) for op in (0x00, 0x03, 0x7F, 0x80, 0xEE, 0xFF)]
    crc, fir = Crc16Stream(), Fir16Sym()
    while len(cmds) < count:
        pick = rng.randrange(20)
        if pick == 0:
            op = rng.choice([x for x in range(256) if x not in (OP_CRC, OP_FIR)])
            cmds.append(bytes([op, rng.randrange(256), rng.randrange(256)]))
        elif pick < 10:
            cmds.append(bytes([OP_CRC]) + crc.random_tx(rng))
        else:
            cmds.append(bytes([OP_FIR]) + fir.random_tx(rng))
    return cmds[:count]
