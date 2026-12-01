"""Write the system simulation's stimulus and expected replies.

    python scripts/make_vectors.py <out-dir> [--commands 1500] [--seed 1] [--wrong]

stimulus.hex has one 12-bit word per line: 0x0XX sends byte XX, 0x100 waits
until every reply owed so far has arrived, 0x200 sends a UART break (always
right after a wait, so the restart point is unambiguous). expected.hex has
every reply byte in order. Commands go in chunks of at most 16 (48 bytes, so
the 64-byte command FIFO never overflows); a break follows about one chunk in
eight. --wrong writes the expected replies of the wrong model, which the
simulation must reject.
"""
from __future__ import annotations

import argparse
import random
from pathlib import Path

from accel_model import AccelModel, random_commands

WAIT, BREAK = 0x100, 0x200


def build(count: int, seed: int, wrong: bool = False):
    rng = random.Random(seed)
    model = AccelModel(wrong=wrong)
    stimulus, expected, breaks = [], [], 0
    cmds = random_commands(rng, count)
    i = 0
    while i < len(cmds):
        chunk = cmds[i:i + rng.randrange(1, 17)]
        i += len(chunk)
        for cmd in chunk:
            stimulus += list(cmd)
            expected += list(model.reply(cmd))
        stimulus.append(WAIT)
        if i < len(cmds) and rng.randrange(8) == 0:
            stimulus.append(BREAK)
            model.reset()
            breaks += 1
    return stimulus, expected, breaks


def main(argv=None):
    parser = argparse.ArgumentParser()
    parser.add_argument("out", type=Path)
    parser.add_argument("--commands", type=int, default=1500)
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--wrong", action="store_true")
    args = parser.parse_args(argv)
    stimulus, expected, breaks = build(args.commands, args.seed, args.wrong)
    args.out.mkdir(parents=True, exist_ok=True)
    (args.out / "stimulus.hex").write_text("".join(f"{w:03x}\n" for w in stimulus), newline="\n")
    (args.out / "expected.hex").write_text("".join(f"{b:02x}\n" for b in expected), newline="\n")
    print(f"{args.commands} commands, {breaks} breaks, {len(stimulus)} stimulus words, "
          f"{len(expected)} reply bytes")


if __name__ == "__main__":
    main()
