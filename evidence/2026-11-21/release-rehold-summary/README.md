# Release re-hold of curriculum tiers 0–5

AGENTS.md says that the final release identity is re-held once at the end. This pass re-held every completed
curriculum tier on the release runtime: branch `codex/contract-context`, commit `1c341f798`, run from branch
`claude/release-rehold`, which points at the same commit. It ran from 2026-11-21 to 2026-12-01 UTC with the routed
default model (Codex CLI, binary `codex-cli 0.167.0-alpha.4.1`) and Vivado 2025.2 in batch mode. The Basys 3
board was not used.

Tier 6 was never held before this pass (signoff4-t6: two campaigns, the AES entry failed), so it was not re-held.

## Outcome: tiers 0–5 held, all on one runtime

All 21 history records carry the same runtime identity:

- `runtime_sha256` is `ae00b18e7fcb6a1a485551972236a0249d3699dd50e7673cecf05d3848a6950b`.
- `governance_sha256` is `a524c64be3b7fde3310a24ecacbba10bb3c8793447b7be07aaf06b82c3252519`.

Every campaign's gate also reported `source_unchanged: true`.

| Tier | Held by | Verdict campaigns | No-verdict campaigns (infrastructure) |
|---|---|---|---|
| 0 | t0-01, t0-02, t0-03 (2/2 each) | 3 | none |
| 1 | t1-03, t1-05, t1-06 (4/4 each) | 5: t1-01 4/4, t1-02 3/4, t1-03, t1-05, t1-06 | t1-04 (Codex quota) |
| 2 | t2-05, t2-06, t2-08 (4/4 each) | 4: t2-02 2/4, t2-05, t2-06, t2-08 | t2-01, t2-03, t2-04, t2-07 (Codex quota) |
| 3 | t3-02, t3-03, t3-05 (5/5 each) | 3 | t3-01, t3-04 (Codex quota) |
| 4 | t4-01, t4-03, t4-04 (3/3 each) | 3 | t4-02 (Codex quota) |
| 5 | t5-03, t5-05, t5-07 (3/3 each) | 3 | t5-01, t5-02, t5-04, t5-06 (Codex quota) |

"Held" uses the unchanged rule in `curriculum/runner.py`: three consecutive qualifying full-tier records on one
cohort, where qualifying means at least 80% passed and no regressions. A no-verdict campaign (gate exit 3) writes
no history record, so it neither counts nor breaks a streak.

Each campaign folder `release-rehold-t<tier>-<NN>/` holds:

- the role report;
- the history at that campaign (`history-at-*.jsonl`; the one in t5-07 holds all 21 records);
- the gate receipts: prelaunch, source freeze, test receipt (full pytest suite, 2385 passed, 1 skipped) and
  launch result;
- the console;
- the `run/` artefacts;
- a hashed `archive-manifest.json`, written by `tools/signoff.py`.

## Failures with a verdict, and their causes

**t1-02, tier 1, 3/4: debouncer_build `module_failed`. Recorded as a real result; tier 1 held later.**

- The planner wrote examples (`noisy=1` for `after_cycles 8` → `clean=1`) that are one cycle off from its own
  stated rule that fixed-latency-0 outputs are observed before the next rising edge.
  - The register updates at edge 8 and is visible only on step 9.
  - `autortl/golden.py: qualify_against_examples` checks the output of step 8.
- The golden-model attempts went: example mismatch, then malformed (no `init()`/`step()`), then example
  mismatch again.
- The dispute rule in `autortl/fsm.py` sends a planner-written spec back to the planner only when the last two
  oracle attempts were both example-only mismatches. The malformed attempt in between stopped the dispute, so the
  module failed.
- In t1-01 the planner wrote the same examples, and the entry passed only because its golden model returned the
  post-edge value against its instructions.
- This is a spec error that the harness correctly rejects; it is not infrastructure. Proposed post-release fixes:
  - count the last two *runnable* oracle attempts for the dispute;
  - state the off-by-one in the planner prompt.

**t2-02, tier 2, 2/4: packet_fifo_build and skid_buffer_build `module_failed`. Kept in the record as the
non-qualifying campaign it was. Cause: the Windows MAX_PATH limit.**

- Both entries failed in xelab while building the supplied independent testbench:
  - `ERROR: [XSIM 43-3409] Failed to compile generated C file xsim.dir/<top>_tb_snap/obj/xsim_N.c`;
  - followed by `[XSIM 43-3915]`.
- The harness recorded this as `failure_kind: design`.
- From the first run root (below), the absolute path of
  `.../tbqual/control/xsim.dir/<top>_tb_snap/obj/xsim_1.win64.obj` is exactly 260 characters for both entries.
  That is the Windows MAX_PATH limit: 259 characters plus the terminating NUL.
- Reproduced by hand with the same sources and the same xelab command, changing only the name of one directory:
  - a copy whose directory name has the same length (`contro1`, 260 characters) fails with 43-3409;
  - a copy one character shorter (`contr1`, 259 characters) builds the snapshot.
- So the failure is deterministic and caused by the run path. t2-01 had hit the same failure but had no verdict
  because of the quota.
- The earlier tier-2 holds (signoff3/4, 2026-11-02) passed this step from the main checkout, whose path is shorter.
- After the move to the short root, none of the 22 campaigns (t2-03 to t5-07) logged 43-3409 anywhere. packet_fifo_build and
  skid_buffer_build passed in t2-05, t2-06 and t2-08.
- Tier 2's streak restarted after t2-02, and t2-02 counts as one of the verdict campaigns.
- Post-release fix: a path-length check before xelab, plus a taxonomy correction (43-3409 is not transient). Both
  are being made on `claude/post-release-fixes`; they are not part of this runtime.

## Deviations from one plain `tools/signoff.py` run (infrastructure only)

1. **Driver script** (`scripts/rehold_driver.sh`, archived with home paths replaced by `<user>`).
   - It calls `tools/signoff.py` unchanged, one new campaign per call (`--max-campaigns` = archived campaigns + 1),
     so signoff's gate, archive and hold rule apply as written.
   - Before each campaign it waits until a one-line Codex probe no longer reports the usage limit.
   - The per-tier cap of 6 campaigns counts only campaigns that produced a verdict. A campaign that ended in an
     infrastructure no-verdict is archived but not counted, per the rule that infrastructure failures never count
     as attempts.
   - The owner approved this ("continue") on 2026-11-26.
   - `scripts/rehold_keepawake.ps1` holds a per-process "system required" request while the driver runs; no power
     settings were changed.
   - The highest verdict-campaign count was 5, for tier 1, so no tier came near the cap.
2. **Run root moved on 2026-11-26.** The coordinator approved the move because of the MAX_PATH failure above.
   - Old root: `C:/Users/<user>/Downloads/autortl-work/.claude/worktrees/funny-cohen-818d66`, 82 characters. It
     ran tier 0, tier 1, t2-01 and t2-02.
   - New root: `C:/Users/<user>/ar`, 23 characters, a detached git worktree at the same commit `1c341f798`. It ran
     t2-03 to t5-07 with the same venv, Codex binary and Vivado. The history file and the t2-01/t2-02 archives
     were copied over unchanged.
   - Before t2-03, the runtime identity computed in the new root was checked against t2-02's `runtime.json`: the
     implementation hashes, Python version and tools were equal, and so was the digest (`ae00b18e…`).
   - The tier-2 cohort hash is the same before and after the move (`1a48955a…`).
   - A `subst` drive was tried first and rejected, because the harness calls `Path.resolve()`, which maps a
     substituted drive back to the long path.
   - The campaign archives were then copied back to this branch for commit.

## Interrupted attempts (no bench verdict; files in `operator-logs/`)

- `release-rehold-signoff-attempt0-importerror.txt`: the first signoff launch failed with
  `ModuleNotFoundError: autortl` before any gate ran. It was fixed by setting `PYTHONPATH` to the run root.
- `interrupted-t0-02-host-restart/`: a host restart on 2026-11-22 killed t0-02 during its pytest receipt, before
  any bench. The partial files were moved aside and t0-02 was rerun from the start.
- `interrupted-t1-05-quota-stop/`: t1-05 was stopped by the operator during its pytest receipt while the Codex
  quota was exhausted. This avoided an all-quota no-verdict, and the driver was introduced at this point.
- `interrupted-t2-03-maxpath-stop/`: the first t2-03, in the old root, was stopped during its pytest receipt once
  the MAX_PATH cause was proven, before any bench ran. The archived `release-rehold-t2-03` is the campaign that
  was later run from the new root (no verdict: Codex quota).
- On 2026-11-30 the driver process was killed from outside during a quota wait, so its EXIT trap did not run.
  The owner reset the quota; the driver was restarted unchanged for tier 5 and started t5-03. This is recorded in
  `operator-logs/release-rehold-driver.txt`.

`operator-logs/release-rehold-driver.txt` is the complete driver log, both roots, with the operator's stop,
resume and restart lines. The other signoff logs cover the runs before the driver.

## Notes on archived bytes

The campaign archives and raw consoles are archived as the gate wrote them. Like all earlier signoff evidence,
they contain absolute tool and run paths. The README and the scripts use `<user>` in place of the home directory.
