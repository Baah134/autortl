# PLAN — iteration 3

## Current state assessment

Iteration 2 is the verified incumbent at 19 routed LUTs and 26 FFs, with setup WNS of +0.316 ns and hold WHS of +0.163 ns. The supplied generation seed already contains the shared eight-bit shift register and modulo-eight bit counter. Promote iteration 3 only if the static and latency checks, frozen independent simulation, tool receipts, and routed metric checks pass, both slacks are nonnegative under the fixed 10 ns chip-top constraints, and the routed result uses fewer than 19 LUTs or uses 19 LUTs with fewer than 26 FFs.

## Hypothesis

Separating the shared shift register’s update enable from its load-versus-shift select may let Vivado pack pairs of data muxes into 7-series dual-output LUTs and reduce routed LUT count without adding FFs, DSP48s, or BRAM.

## Instruction for generator

In `spi_master_core`, replace the two assignments to `shift_reg` in the command-acceptance and rising-SCLK branches with one register update using a shared clock enable asserted on either event and a single shared select that chooses `cmd_data` on acceptance or the left-shifted byte with `miso` on a rising-SCLK sample. Keep synchronous zero reset above the enable and hold the register on all other edges, including throughout response backpressure, so each data bit presents a two-input mux that can share a LUT with another bit. Preserve the live core instance, the top’s `// @latency 33`, and the existing bus and handshake timing for every `HALF_PERIOD` from 1 through 8, including response assertion at `16H`, earliest retirement at `16H+1`, and reset priority over either shift-register update event.