# Tier 7 — Optimisation entries

Four `optimize`-mode entries (v1.2 plan, P3). Each one is a working first
design with a fixed interface and latency, plus a known-better reference in
`qualification/reference.v` showing that a clear improvement exists. The
harness has to find that improvement without breaking the optimisation
contract: same ports, same parameters, same cycle behaviour, no new pipeline
stages.

| Entry | Top | Clock | Question | First design | Reference | Pass criteria |
|---|---|---|---|---|---|---|
| `dot4_retime_opt` | `dot4_retime` | 200 MHz | Retiming within a fixed latency (4) | WNS −4.105 ns, 4 DSP | WNS +0.998 ns, 5 DSP | timing met |
| `mac_dsp_opt` | `mac_dsp` | 100 MHz | DSP inference | 313 LUT, 0 DSP | 0 LUT, 1 DSP | timing met, ≤ 100 LUT |
| `delay512_opt` | `delay512` | 100 MHz | BRAM inference | 256 LUT (SRL), 0 BRAM | 7 LUT, 0.5 BRAM | timing met, ≤ 64 LUT |
| `bin2bcd14_opt` | `bin2bcd14` | 100 MHz | Minimum area at a fixed clock | 133 LUT | 43 LUT | timing met, ≤ 80 LUT |

The figures are routed results from the harness's own out-of-context flow
(`autortl.vivado.run_synthesis`, xc7a35tcpg236-1, Vivado 2025.2), recorded in
each entry's `qualification/ppa.json`. Every pass criterion rejects the first
design and accepts the reference, so a pass means the harness found an
improvement of that size, by whatever route.

Every entry is implemented out of context. The dot-product entry has 166 port
bits, more than the package's 106 user I/O. For the other three, the question is
the core's own resources and register-to-register timing, not pad delay.

How the first designs fall short:

- `dot4_retime`: the operands are registered, the full dot product is computed
  in one stage, and the last two stages only delay the result. Balancing the
  same four stages (operands, products, pair sums, total) fits the DSP48E1
  registers.
- `mac_dsp`: the product is built from sixteen shifted partial products in
  fabric. Written as `*`, the multiply-add maps into one DSP48E1.
- `delay512`: a 512-stage shift register maps to SRL LUTs. A read-first
  circular buffer in one RAMB18 gives the same 512-cycle delay.
- `bin2bcd14`: the digits come from `/` and `%`. Shift-and-add-3 (double
  dabble) produces the same registered digits in about a third of the LUTs.

The entry for a RAM read port was dropped while it was being built. Vivado
already maps the registered-address first design to block RAM, so there was
nothing to optimise.

## Qualification

```powershell
python curriculum/tier7/qualify_tier7.py curriculum/tier7/<entry> runs/tier7-qual/<entry>
```

The testbench must pass the first design and the reference, and fail every
mutant in `qualification/mutants.json` with a raw `FAIL` line and
`TEST FAILED`. The mutants are single-site faults in the first design. The
judge is tier 4's (`qualify_tier7.py` reuses `qualify_tier4.py`'s `simulate`
and `judge`). All four entries qualified on Vivado 2025.2 with 27 mutants in
total; the record is each entry's `qualification/qualification.json`.

`tests/test_tier7_fixtures.py` checks the parts that need no tools:

- the metadata;
- matching ports and `@latency` between design and reference;
- the mutant sites;
- that the recorded qualification still matches the current files;
- that each pass criterion separates the recorded design and reference figures.

The tier has not been held yet: no harness campaign has run on it. Hold it
once with `python run.py bench --tier 7`, under the plan's budget rules.
