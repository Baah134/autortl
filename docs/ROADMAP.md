# AutoRTL roadmap — the working plan for any agent

Written November 15, 2026 from `docs/REVIEW_2026-11-15.md`. This file replaces
`docs/archive/ACTION_PLAN.md` as the plan of record (that file stays as history). Update
task status here when a task's acceptance criteria are met; put history in
`docs/PROGRESS.md`, never here.

**Goal.** A public, reproducible FPGA/EDA portfolio project whose front page
makes three claims and proves each one: (1) generated cores work on real
hardware, (2) its verifiers are themselves tested, (3) a registered comparison
shows what the harness does and does not add over a single model call.

**Definition of done.** A stranger can clone the repository, read a README of
about 150 lines, run the offline demo and the test suite, open a benchmark
report with intervals, and find every number bound to committed evidence. A
tagged release exists on `main` with a licence.

## 1. How to work here (read once)

1. Arrival: `git status`, `git log --oneline -5`, `python scripts/session.py status`,
   `python coordination/mail.py inbox --for <codex|claude>`. If another
   coordinator is active, stay read-only. Otherwise `python scripts/session.py
   start --owner "<you>"`, claim exact file scopes with `claim-task`, and keep
   the lease alive with `python scripts/lease_keeper.py --token-file <file>`
   (section 3).
2. Hard rules (from CLAUDE.md and DESIGN.md): the spec is law; model output
   lands only in `.v`/`.py`/spec JSON; Vivado severities are promoted only;
   infrastructure failures never count as design verdicts; every parser has a
   pytest with a fixture; **every new failure mode gets a `data/taxonomy.yaml`
   entry before its fix**.
3. Never weaken a contract, verifier, metric gate or test to make something
   pass. A result you do not like is still the result.
4. **While a benchmark campaign is running, do not edit `autortl/`, `llm/`,
   `data/`, `.claude/skills/`, `run.py`, `benchmark/pilot.py` or
   `benchmark/verilogeval.py`.** Each cell launches the checkout's code and
   records its runtime identity. New files elsewhere are safe. Code changes go
   in a git worktree created with `git worktree add .claude/worktrees/<name>
   -b <name> <commit>` and are merged after the campaign.
5. A spent attempt is never rerun or edited. Fix, commit, freeze a new
   manifest, start a new attempt directory, and record the old one as aborted.
6. Before committing: focused tests for what you touched, then the full suites
   (section 3). Stage explicit paths, never `git add .`. Commit only what you
   verified. Push and merges to `main` need the owner's approval.
7. Evidence: one folder per result under `evidence/<date>/<name>/` with a
   README, the raw data and `archive-manifest.json` (file name to SHA-256 of
   LF-normalised bytes). No home-directory paths or personal data in committed
   files. `python tools/evidence_audit.py --rev HEAD` must pass.

## 2. Current state (November 28, 2026)

- Release PR Baah134/autortl#1 merged into `main` on November 28 as
  `b5017b43e` (merge commit, so the commits evidence cites stay in `main`'s
  history). **`v1.0.0` released December 1** on it, after the release re-hold
  held every tier (0 to 5) on the release runtime; evidence in
  `evidence/2026-11-21/release-rehold-summary` (PR Baah134/autortl#7, audit
  PASS).
- Post-release work (`claude/v1.1-integration`) merged into `main` on
  November 28 as `85b939a31` (PR Baah134/autortl#2, CI green). It does not
  change the runtime the re-hold uses.
- Benchmark machinery is complete and tested: `benchmark/verilogeval.py`
  (dataset, selection, grader), `pilot.py` (arms A/B/C), `registration.py`
  (final selection), `campaign.py` (runner), `report.py` (grading gate and
  statistics), `archive.py` (evidence folder). Runbook: `docs/BENCHMARK_PILOT.md`.
- Pilot gate passed (pilot-06: 6/6 in all three arms). Final registration
  frozen: 40 tasks, `evidence/2026-11-14/final-registration-01`.
- `final-01` was aborted after 5 cells (`empty_netlist_unplaceable`, fixed).
  **Final comparison `final-02` is done and graded** (360 cells, runtime
  `7731a66d2`): single call 94.1%, full harness 86.1%, verdict
  `single_call_better` (`evidence/2026-11-21/final-02-results`). See task B1.

## 3. Environment facts (this machine)

| Thing | Value |
|---|---|
| Python with pytest/pyyaml | a venv; create with `python -m venv <dir>` and `pip install -r requirements.txt` (no system interpreter has pytest) |
| Vivado | `C:/AMDDesignTools/2025.2/Vivado/bin` (2025.2); `run.py doctor` resolves `.bat` paths |
| Codex CLI | set `AUTORTL_CODEX_BIN` to `%LOCALAPPDATA%/OpenAI/Codex/bin/<hash>/codex.exe`; `python run.py doctor` must print "ready" |
| Icarus Verilog 12.0 | `C:/msys64/ucrt64/bin/{iverilog,vvp}.exe`; or set `AUTORTL_IVERILOG`/`AUTORTL_VVP` |
| VerilogEval | `C:/Users/<user>/autortl-private/verilog-eval` at `c498220d0a52248f8e3fdffe279075215bde2da6`, folder `dataset_spec-to-rtl` |
| Benchmark attempts | `C:/Users/<user>/autortl-private/<attempt>/` (outside the repository, never model-visible) |

Commands:

```bash
python -m pytest tests/ -q -p no:cacheprovider                      # harness, about 15 min
python -m pytest coordination hardware/basys3/harness_winners/tests hardware/basys3/fmax/tests tools/tests -q -p no:cacheprovider
python tools/evidence_audit.py --rev HEAD                           # committed evidence hashes
python run.py doctor                                                # environment check
python scripts/demo.py                                              # offline walkthrough, no model or Vivado
python scripts/lease_keeper.py --token-file <file> [--stop-file <file>]   # renew the lease every 10 min
```

The machine must not sleep during a campaign (lid open, mains power). Sleep
stalls Vivado and model calls; the harness recovers, but hours are lost.

## 4. Tasks

Status: `todo`, `doing`, `done`, `blocked(<by>)`. Do them in the order of
section 5 unless the owner says otherwise. Each task lists its acceptance
criteria; a task is not done until all are met and committed.

### Track B — the registered comparison

**B1. Finish, grade and report `final-02`** — `done` November 21 (verdict `single_call_better`)
- Watch: `tail final-02/campaign.log`. A `stop` event with reason `model blocked`
  means Codex quota or login: wait for quota, then restart the same command
  (cells with an output directory are skipped; the one blocked cell stays
  sealed `model_blocked` and is reported as missing). `3 consecutive
  interrupted cells` means infrastructure: diagnose before restarting.
- Restart command (skips existing cells):
  `python -m benchmark.campaign --manifest <final-02>/manifest.json --dataset <D> --attempt <final-02> --wait-minutes 20 --max-wait-hours 12`.
  With `--wait-minutes` the campaign probes the model before spending a cell and
  waits out quota blocks itself. Measured on November 15: one Codex usage window
  covers about 58 cells (2.6 hours), so 360 cells need about seven windows.
- When the log's last event has reason `all cells attempted`, one command
  grades, reports, applies the registered claim rule, archives, writes the
  README, seals and audits (`benchmark/finish.py`):
  `python -m benchmark.finish --manifest <final-02>/manifest.json --dataset <D> --attempt <final-02> --out evidence/<date>/final-02-results --catalog benchmark/catalogs/verilogeval-c498220.json --title "VerilogEval spec-to-RTL: single call vs AutoRTL (40 tasks x 3 trials)" --forbid <user name> --iverilog C:/msys64/ucrt64/bin/iverilog.exe --vvp C:/msys64/ucrt64/bin/vvp.exe --links "[results](evidence/<date>/final-02-results/README.md)"`
  It prints the README table row (task P3). The steps it runs are
  `benchmark.report grade`/`render`, `benchmark.claim`, `benchmark.archive`
  and `tools/evidence_audit.py --worktree`; each also runs alone.
- Then read every false acceptance and every harness-fail/single-pass task;
  add a taxonomy entry for each new cause (after the campaign, rule 4), note
  findings in the README and re-seal (`python -m benchmark.archive --out <folder> --seal`).
- Acceptance: all 360 cells sealed and graded once; report committed with
  intervals, paired differences, false-acceptance rate and cost; audit passes;
  no cell rerun; README (task P3) quotes only numbers from this report.

**B2. Decide the claim from the data** — `done` November 21 (`claim.json` quoted in README and `docs/RESULTS.md`; recurring planner failure opened as V1)
- The rule was registered November 20 before grading (`docs/DECISIONS.md`,
  `benchmark/claim.py`): verdict from the C-minus-A paired interval
  (above 0, below 0, inside ±10 pp, or inconclusive), downgraded if more than
  10% of an arm's cells were stopped by infrastructure, false acceptances named.
  B2 is now: quote `claim.json` from B1, and if it shows a recurring planner
  failure, open the follow-up (former C4). No post-hoc task removal.

**B3. Optimisation benchmark (where the harness should differ)** — `doing` (machinery and DRAFT registration ready, awaiting the owner: `docs/B3_REGISTRATION_DRAFT.md`)
- Question: on designs that are functionally correct in both arms, does the
  harness produce smaller or faster routed designs than a single call?
- Design: take tasks from B1 where arm A and arm C both pass in at least one
  trial and the design has at least 20 LUTs after synthesis (so there is
  something to optimise); add 8 to 12 larger public designs (RTLLM v2.1 with a
  pinned commit; check each licence and that its reference passes its own
  test, as in `evidence/2026-11-14/pilot-grader-controls-01`).
  Arms: A = single call; C-opt = `run.py build` with `--iterations 5
  --best-of-n 4`. Both graded for function first; then both synthesised with
  the same out-of-context flow, part and period (`autortl.vivado.run_synthesis`),
  recording LUT, FF, WNS, WHS. Report paired LUT ratio and timing closure only
  for pairs where both are functionally correct. Pin the model with `--model`.
- Needs: `benchmark/ppa.py` (synthesise a sealed submission, parse metrics,
  refuse a failing design) with tests on fixture reports; a registration file;
  the same campaign/report flow.
- Acceptance: registered before any trial; report with paired ratios and
  intervals; evidence folder; taxonomy entries for new failures.

**B4. External-task tier in the curriculum** — `dropped` (November 20; replaced by section 5 R1)
- Add `curriculum/tier_ext/` with the six pilot tasks as build entries (prompt
  as the spec request, the official test only as the held-out grader through
  `benchmark.pilot`). Purpose: regressions like F4 are caught by the normal
  gate. Acceptance: documented entry format, a runner test with doubles, and
  one recorded live pass of the tier.

### Track V — verification research

**V1. Measure and reduce false acceptance** — `todo` (mitigation implemented
on `claude/v1.1-integration`, not yet measured; DRAFT registration
`docs/V1_REGISTRATION_DRAFT.md` awaits the owner)
- Baseline: the same run's `spec_cross_check=off` arm on the same tasks (B1's
  rate is context only: different harness prompt since November 21).
- Mitigation to test (one, measured): *independent example derivation*. A
  second planner call, given only the original request (not the first spec),
  produces input/output examples; the build fails spec lint with a dispute if
  the golden model built from the first spec disagrees with them. The existing
  dispute path (`spec_disputes`, DESIGN.md "Disputed examples") is the hook.
  Implement behind a recorded config field (like `verification_policy`), off
  by default until measured.
  *Implemented (November 21):* `spec_cross_check=request_traces`
  (`run.py build --spec-cross-check request_traces`; DESIGN.md "Request
  cross-check"). It writes cycle traces rather than constant-input examples,
  and a disagreement replans once instead of failing lint (a second
  disagreement is recorded and the build continues), so the experiment also
  reports `disagreement_kept` cells. The benchmark runner does not set the
  field yet; the registration for this experiment must.
- Experiment: fresh VerilogEval tasks only (DECISIONS 2026-11-21: final-02
  tasks are tuned), with and without the mitigation; report false acceptances,
  added calls and any true designs wrongly blocked. The B1 false-acceptance
  tasks plus Prob135_m2014_q6b run only as a labelled, descriptive "tuned"
  set. Task rule, arms, decision rule, power and budget:
  `docs/V1_REGISTRATION_DRAFT.md`.
- Acceptance: taxonomy entry updated from "open" to the measured outcome;
  default changed only if false acceptances fall without blocking correct
  designs.

### Track P — publication

**P1. Licence** — `done` (November 15): MIT, owner-approved; `LICENSE`, README
section, VerilogEval attribution kept in `tests/fixtures/verilogeval/README.md`.

**P2. Push and integrate** — `done` (November 28): PR Baah134/autortl#1 merged as
`b5017b43e` and the v1.1 work as PR Baah134/autortl#2 (`85b939a31`), both with CI
green and as merge commits. The release gate in START_HERE still applies to the
tag: the re-hold must hold every tier.

**P3. README rewrite** — `done` (structure November 15; numbers November 21 from `benchmark.finish`)
- Target about 150 lines: one-sentence pitch; a results table with three rows
  (hardware, verifier qualification, benchmark) each linking to evidence; the
  loop diagram; 10-line quick start (`doctor`, `demo.py`, one `build`); what
  the harness guarantees; honest limits; links to DESIGN, BENCHMARK_PILOT,
  the report and case studies. Move the long tables to `docs/RESULTS.md`.
- Acceptance: every number has an evidence link; no claim the report does not
  support; the offline demo command in the README runs.

**P4. Demo recording** — `blocked(owner)`: a two-minute screen and board
recording of one build and the UART echo. Board access needs the owner's
explicit authorisation (no JTAG/programming by agents without it).

**P5. Release** — `done` (December 1): `v1.0.0` tagged on the PR #1 merge commit
`b5017b43e` after the re-hold held every tier; notes from `docs/RELEASE.md`
published as the GitHub release.

### Track D — documentation and process

**D1. One agent guide** — `done` (November 15): merge START_HERE, AGENTS, CLAUDE, GEMINI and
AGENT_HANDOFF into `AGENTS.md` (rules, arrival, lease, departure) of at most
150 lines. Keep `CLAUDE.md` and `GEMINI.md` as three-line pointers so each
tool still finds its file. `START_HERE.md` becomes a pointer to AGENTS.md,
this roadmap and SESSION_HANDOFF. Acceptance: no rule lost (check each hard
rule and lease rule survives), no duplicated paragraph across the files.

**D2. Single current checkpoint** — `done` (November 15): rewrite `docs/SESSION_HANDOFF.md`
to one current section of at most 60 lines; move the stacked "Earlier" and
"Paused" sections to PROGRESS (the Codex candidate-export stage stays recorded
as parked, with its path). Acceptance: one `## Current` heading.

**D3. DESIGN.md without dated notes** — `dropped` (November 20; cosmetic): move the dated sections
("November7 ...", "November8 ...") into `docs/DECISIONS.md`, leaving DESIGN as
the timeless architecture. Add the benchmark architecture (arms, sealing,
grading gate) as a section. Acceptance: no month names in DESIGN headings.

**D4. TASKS.md archive** — `done` (November 15; the whole file is archived, this roadmap is the task board): move completed acceptance records to
`docs/archive/TASKS-2026.md`; TASKS keeps only open items and points here.

**D5. Lease ergonomics** — `done` (keeper script; 4-hour default November 20): the
lease lapsed five times on November 14. `scripts/lease_keeper.py` renews it.
Still to do: make the default lease 4 hours in `scripts/session.py`
(`coordination` tests must cover it) so a sleeping machine does not drop it.

### Track C — code health (after B1; these touch the harness)

**C1. Split `_run_optimize`** — `merged into C6` (finish phase extracted November 20): extract baseline, iteration, selection,
doctor and finish phases into methods or a small `optimize/` package, with no
behaviour change. Acceptance: full suites unchanged, byte-identical run
summaries on the recorded FSM tests, no function over 120 lines in `fsm.py`.

**C2. Public interfaces** — `merged into C6`: export `doctor.resolve_tool` and
`artifacts.validate_manifest`; stop importing private names in `benchmark/`.

**C3. Tooling** — `done`, merged with `c6-dedupe` (November 20: ruff F rules in CI, pinned requirements, `-n auto`; 2,345 tests in 4 m 43 s): `pyproject.toml` (ruff with a small rule set, no
reformat of history), pinned `requirements.txt`, CI Python matched to
development (3.12 or 3.14, one of them), a `ruff check` CI job. Acceptance:
CI green, no behaviour change.

**C4. Planner prompt for external requests** — `folded into B2`: from B1 failures, add
only general guidance (never task-specific). Each change needs the failing
run as a fixture and a taxonomy entry.

**C5. Evidence weight** — `merged into C3`: document `git sparse-checkout` for a
code-only clone in the README; measure checkout time before and after. Do not
rewrite history.

**C6. Remove repetition** — `doing` (items 1, 2, 3, 5, 8 and the `_finish_optimize` split merged with `c6-dedupe`, `1d841a53e`; item 6 done November 27; items 4 and 7 remain)
Literal copy-paste is rare (a 6-line-window scan of `autortl/`, `llm/`, `run.py`
and `curriculum/` finds only the two synthesis templates). The repetition is in
idioms and parallel paths:
1. `autortl/vivado.py`: `SYNTH_TCL` and `OOC_SYNTH_TCL` share 24 of 31 lines and
   every fix must be made twice (three times this week). Build both from one
   list of named blocks (preamble, clock, synth, constraints, implement,
   reports, completion). Acceptance: the two generated scripts are
   byte-identical to today's (golden tests unchanged).
2. File hashing: `hashlib.sha256(path.read_bytes()).hexdigest()` appears 30
   times in `fsm.py` and in 17 other files. Add `autortl/hashing.py`
   (`file_sha256`, `text_sha256`) and use it everywhere.
3. JSON file reads: `json.loads(path.read_text(encoding="utf-8"))` 12 times in
   `fsm.py`, 6 in `benchmark/pilot.py`; one `read_json` helper next to
   `atomic_write_text`.
4. Evidence retention in `fsm.py`: about 25 `retain_identity`/`identity(...)`
   call sites and hand-written loops at DONE. Collect them in one
   `EvidenceRegister` object (add, verify unchanged, export) used by build,
   optimize and Doctor paths. Do this together with C1. *Deferred:* it
   rewrites the evidence bookkeeping of the verifier itself; do it only with
   a byte-identical replay of recorded runs as the acceptance test, not
   beside a running re-hold or benchmark. The acceptance test now exists
   (November 28): `tools/replay_run.py` replays a recorded run offline and
   compares every rebuilt file (see [USAGE](USAGE.md)). The release re-hold
   run and 13 runs recorded since October 30 replay byte-identical on their
   own code, so the refactor can be checked by replaying the re-hold's runs
   on the old and the new code. The re-hold and the v1.0.0 tag are done
   (December 1), so it is no longer blocked by them.
5. `scripts/check_*.py`: five scripts that each parse Vivado paths, build a
   RunConfig and hash outputs. Fold the shared part into one module or into
   `run.py doctor --live`.
6. Tests: 16 test files define their own spec/config builders. Move the common
   ones to `tests/conftest.py` fixtures; no assertion changes. *Done November
   27:* the spec/config builders all differ, so they stay; the real copies
   (module file loaders, tier entry loaders, a text-oracle builder; 28 copies
   in 16 files) moved to `tests/helpers.py`. Same 2,472 tests collected, same
   results.
7. `data/taxonomy.yaml` has about 200 `harness_failures` entries; many are
   one-incident records. Keep entries that code or tests reference by name in
   the taxonomy and move the rest, verbatim, to `docs/archive/INCIDENTS.md`
   with a pointer. Check references with a search before moving any entry.
   *Dropped November 27:* `harness_failures` is never loaded by code (the
   `Taxonomy` class reads only `messages` and `methodology`), so its size
   costs nothing at run time. 94 of its 209 entries are cited by name in
   code, tests or DESIGN.md, 6 more only in other docs, and 109 are
   one-incident records cited nowhere else. Moving those to an archive file is cosmetic and would split
   one searchable incident log in two.
8. `benchmark/pilot.py`: a harness cell stopped by model quota is sealed
   `interrupted` because the generic infra check runs before the status map.
   Map `status == "model_blocked"` first. (Both labels are already excluded
   from report rates; the campaign probes after either.)
Rule for all of C6: no behaviour change; full suites and golden outputs
identical before and after; one item per commit.

### Track H — hardware (owner-gated)

**H1.** Run two B1/B3 winners on the Basys 3 through the existing board shell
flow (`hardware/basys3/harness_winners`), 50,000 transactions against an
independent model. Needs explicit owner authorisation for board access.

## 5. Order of work (revised November 20, 2026)

The project is **finished** when the registered comparison is reported and a
tagged release on `main` shows it. Everything else is either on that path, a
fast quality item that can run beside it, or post-release work.

### Plan review: what was cut or merged, and why

| Task | Decision | Reason |
|---|---|---|
| C1 split `_run_optimize` | merged into C6 | Same code as C6.4 (evidence bookkeeping); first step done (finish phase extracted) |
| C2 public interfaces | merged into C6 | Two renames; belongs with the other repetition fixes |
| C5 sparse-checkout docs | merged into C3 | One README line; the worktree recipe is already in AGENTS.md |
| B4 curriculum external tier | **dropped** | Redundant: the six pilot tasks with `benchmark.campaign` already are an external regression run (R1 below makes it one command) |
| D3 DESIGN.md dated notes | **dropped** | Cosmetic; the dated sections are correct and linked |
| C4 planner prompt fixes | folded into B2 | Only if B1 shows a recurring planner failure; otherwise no change |
| B3 PPA benchmark, V1 false acceptance | moved after release | Each is a new multi-day campaign; neither is needed to finish |
| H1 board run, P4 demo video | optional, owner-gated | Hardware evidence already exists (12 cores) |

### Critical path (finish)

1. **B1** finish, grade, report, archive `final-02` (done November 21).
2. **B2** quote the claim the registered rule produced (done).
3. **P3** paste the README row `benchmark.finish` prints (done); release text
   is drafted in `docs/RELEASE.md`.
4. **Merge** `c6-dedupe` (done, `1d841a53e`), **P2** PRs to `main` (done,
   `b5017b43e` and `85b939a31`), the release re-hold (done, every tier held),
   then **P5** tag `v1.0.0` (done December 1).

### Beside the critical path (safe while B1 runs)

- **C6** remove repetition: items 1, 2, 3, 5, 8 and the finish-phase split
  merged with `c6-dedupe` (`1d841a53e`); item 6 done; items 4 and 7 remain.
- **C3** tooling: merged with `c6-dedupe` (ruff, pinned requirements,
  parallel tests: 4 m 43 s instead of 15 to 22 min).
- **D5** lease default 4 hours: done November 20 (`scripts/session.py`).

### Scaling testing

- **R1. One-command external regression.** `pilot-06`'s manifest (six
  VerilogEval tasks, three arms) reruns with `python -m benchmark.campaign`
  against any harness change, then `benchmark.report`; about 30 minutes and
  about 90 model calls. Use it before merging harness changes that touch
  generation, verification or synthesis. This replaces B4.
- **R2. Parallel unit tests.** The 2,300-test harness suite runs serially in
  15 to 22 minutes on this 12-core machine; with pytest-xdist (`-n 6`) it runs
  in 4 m 43 s, all passing. CI uses `-n auto` (on `c6-dedupe`).
- **R3. Benchmark throughput.** The binding limit is the Codex usage window,
  not CPU: about 58 cells per window. Running cells in parallel would only
  reach the limit sooner. Options that do raise throughput, in order:
  (a) a second model backend for a separately registered run (`--model
  openai.<name>` or a local endpoint; never mixed into final-02);
  (b) a higher Codex plan; (c) fewer harness calls per cell (already at the
  minimum: one candidate, one iteration).

### After release (v1.1)

B3 optimisation benchmark (where the harness should differ), V1 false
acceptance mitigation, then the remaining C6 items if any. Superseded by the
v1.2 plan below, which narrows B3 and puts a working board project first.

### v1.2 plan: FPGA projects and optimisation (December 2026)

**Aim.** Use the harness for what it is for: building FPGA projects and
optimising them. Something that works and can be shown beats a perfect
benchmark. Every phase ends in something usable.

**Rules for this plan (learned from the release re-hold).** That pass took
ten days. 12 of its 33 campaigns ended with no verdict because the Codex
window ran out mid-campaign. Each one threw away the entries it had already
finished, and each needed a full rerun.

1. *Budget first.* Every run states its model calls, wall time and a stop
   rule before it starts, and stops and reports when it hits them. The unit
   is a Codex window: about 58 single calls, or one tier-5 campaign.
2. *Smallest test that answers the question.* Model-free checks first:
   pytest, offline replay of recorded runs, Vivado-only synthesis. Model runs
   only for the question at hand. A registered campaign only for a number
   that will be published.
3. *Never redo finished work.* A quota stop resumes the blocked entries or
   cells; it never reruns the whole campaign (P0.2, P0.3).
4. *One heavy campaign per fresh window.* Of the re-hold campaigns, those
   launched right after a quota reset gave a verdict 9 times out of 11.
   Those launched straight after another campaign gave one 6 times out of
   15.
5. *No curriculum re-holds inside the plan.* The tiers are re-held once at
   its end, as for v1.0.
6. *Report at milestones.* Do not post an update for every campaign or
   wait.

**P0. Throughput and robustness.** About 3 days, at most 1 window. No new
features. Status: P0.1, P0.2 and P0.3 are implemented with tests on
`claude/phase0-resume`. Live check (December 1): a tier-0 gate on this
branch held 2/2; resuming a copy of it marked no-verdict re-scored both
entries from their stored, digest-checked summaries with no model or tool
call (journals unchanged). Not yet seen live: an entry continuing from a
quota checkpoint (covered by the orchestrator's resume tests); the next real
quota stop exercises it.
- **P0.1** `run.py doctor` warns when the run root leaves no room under
  Windows MAX_PATH for the deepest simulation path. The re-hold hit this
  with an 82-character root. `xsim_run` already reports it as
  infrastructure, but only after model calls have been spent.
- **P0.2** `run.py bench --tier N --resume <campaign dir>` resumes a
  no-verdict campaign in place:
  - finished entries return their stored summaries (the orchestrator
    already does this for a completed run_dir);
  - blocked entries continue from their checkpoints;
  - the record is scored once all entries have a verdict;
  - a changed harness is refused (`runtime.json`), as for any resume.
- **P0.3** The gate (`tools/tier0_gate.py`) and `tools/signoff.py` use
  P0.2. On a quota no-verdict they wait for the window and resume the same
  campaign, instead of starting a new one.
- *Done when* the unit tests pass, plus one live check costing at most one
  tier-0 campaign: interrupt it, resume it, and get a verdict with no entry
  rerun.

**P1. First board project end to end.** About 1 week, at most 3 windows.
Status (December 1): **done.** On the board, 50,000/50,000 commands
returned with 0 mismatches through 32 restarts, and the wrong-model control
failed (`evidence/2026-12-01/p1-uart-accel-board-01`). The work is on
`claude/p1-uart-accel` and cost 7 model calls (a small part of one window).
- The harness built `cmd_router` from a spec, verified by a qualified
  testbench that fails all 13 mutants.
- The system simulation matches the Python model on 5,103/5,103 reply bytes,
  and the wrong-model control fails.
- Timing is met at 100 MHz (+2.832 ns).
- Record: `evidence/2026-12-01/p1-uart-accel-01`.
- A UART command accelerator on the Basys 3. A host script sends commands
  over serial. The FPGA runs harness-built cores (start with CRC-16 and
  FIR16; both have already passed 50,000 board transactions) and returns
  the results. The host checks every reply against a Python model.
- New work: a multi-core board top and a command protocol, which the
  harness builds from a spec where it can; hand-written board glue is
  allowed and labelled. Simulation proof first, then a bitstream.
- The board run needs the owner's go-ahead (H1).
- *Done when* the project folder (`hardware/basys3/projects/uart_accel/`)
  has a spec, simulation evidence, a bitstream and a README, plus board
  evidence if authorised.

**P2. Does the optimiser beat one call? (B3-lite.)** About 1 to 2 weeks,
at most 4 windows.
Status (December 1): **pilot done; the decision is the owner's.**
- *Correctness:* all finished cells pass upstream: single call 8/8, harness 6/6.
- *Lost cells:* 2 harness cells ended `model_blocked` because Codex calls
  exceeded the 180 s client timeout. They were not rerun.
- *Area:* the harness LUT ratio is 0.741 (95% CI 0.588 to 0.917) over 6
  paired tasks.
  - Smaller in 4, equal in 2, larger in none.
  - Timing closes everywhere.
- *Cost:* 103 calls and 3.3 hours across the harness cells.
- By the rule below, this points to the slim registration.
- Record: `evidence/2026-12-01/p2-b3-lite-pilot-01`.
- Prerequisites:
  - per-cell `settings` in the manifest;
  - NA timing measured, not refused.
- Unregistered pilot on the 8 VerilogEval candidates already chosen in
  `evidence/2026-11-21/b3-candidates-01`. These need no new adapter.
- One trial per arm. The harness uses `--iterations 3 --best-of-n 2`, about
  24 calls per cell. Measure with `benchmark.ppa` and report with
  `benchmark.ppa_report`.
- Needed first: per-arm settings in the campaign manifest, and the B3
  prerequisite for designs with no timed register.
- *Then decide.* If the pilot shows a clear area or timing difference,
  freeze a slim registration (about 12 tasks × 2 trials; RTLLM only if the
  VerilogEval tasks prove too small). If not, publish the negative result
  and put the effort into P3.
- The full 20 × 3 B3 registration is deferred: at up to 64 calls per
  harness cell it costs dozens of windows.

**P3. Optimisation depth.** Ongoing; scoped by what P2 shows.
Status (December 2): **first tier-7 campaign done, 2/4, not held.**
- *Passes:* `bin2bcd14` went from 133 to 43 LUT, and `mac_dsp` from 313 LUT to
  0 LUT with 1 DSP. Both match their references.
- *`delay512`:* the circular buffer the generator wrote lacked a pointer initial
  value, and the repair step reverted it to the shift register.
- *`dot4_retime`:* verified timing progress (−4.105 → −0.591 ns) was vetoed by
  the evaluator's "timing closure" check.
- Cost: 60 calls.
- Record: `evidence/2026-12-02/p3-tier7-hold-01`. Its two follow-up fixes are
  in (`timing_progress_vetoed_by_checklist`,
  `unknown_value_repair_reverts_optimisation`), and the gate now accepts tier
  7. Campaigns 2 and 3 run on that runtime, through `tools/signoff.py --tiers 7`.
Status (December 1): the tier is built and qualified; it has not been held
yet. Branch `claude/p3-opt-tier`, `curriculum/tier7/`, no model calls. Each
entry's testbench passes the first design and the reference and fails every
mutant (27 in all), and the pass criteria sit between the two measured
results:
  - `dot4_retime_opt`, 200 MHz: WNS −4.105 ns, against +0.998 ns.
  - `mac_dsp_opt`: 313 LUTs, against 0 LUTs and 1 DSP.
  - `delay512_opt`: 256 LUTs, against 7 LUTs and half a BRAM.
  - `bin2bcd14_opt`: 133 LUTs, against 43.

  The optimisation contract allows no new pipeline stages, so the 200 MHz
  entry has a fixed latency: the harness has to rebalance the existing four
  stages, not add one. The hold (`run.py bench --tier 7`) comes after P2's
  pilot, in its own fresh window.
- A small optimisation tier of 4 entries, each with a known-better
  reference to beat:
  - pipelining to 200 MHz under a stated latency budget;
  - DSP inference;
  - BRAM inference;
  - minimum area with timing held at a fixed clock.
- Each entry gets a qualified testbench and mutants, and the tier is held
  once.
- *Done when* the harness beats a naive first design on each entry, or the
  shortfall is recorded with its cause.

**P4. Show it.** About 3 days.
- A demo video of P1 on the board.
- README and RESULTS updated with the P2 verdict.
- A one-command project flow documented in USAGE.
- The final re-hold of all tiers, once.

**Deferred** (listed so nobody chases them now):
- the full B3 registration and the RTLLM adapter;
- the tier-6 hold (the AES entry failed in signoff4);
- V1 false-acceptance work beyond its draft;
- a second model backend (owner decision 6).

## 6. Risks and how to handle them

| Risk | Handling |
|---|---|
| Codex quota ends mid-campaign | With `--wait-minutes` the runner probes and waits without spending cells, then continues |
| Machine sleeps | Harness retries infra failures; keep the lid open; check `Get-WinEvent` Kernel-Power 42/107 if a cell takes hours |
| A harness bug appears mid-campaign | Do not patch the checkout. Let the campaign finish, report the failures, fix afterwards, and say so in the report |
| Ceiling results (all arms near 100%) | Report them; the answer to "does it add value" then comes from B3 and V1 after release |
| Lease lapses | Default is now 4 hours; if it lapses, check `status`, `start` again and reclaim scopes |
| The launching session ends | The campaign process ends with it; rerun the same command (never reruns a cell; seals a cell that died mid-run as interrupted) |
| Vivado crash banner | Classified as infra; rerun is safe; add a taxonomy entry if the trigger is new |

## 7. Open decisions for the owner

1. (done: PR and merge to `main`, P2.) 2. (done: licence, branch push.) 3. Whether B3 uses RTLLM, a
harder VerilogEval subset, or the project's own tier 4 to 6 designs. 4. Pinned
model name for B3/V1. 5. Board authorisation (H1, P4, and the v1.2 P1 board run).
6. Throughput: a higher Codex plan or a second model backend for development runs (R3).
7. v1.2 P1 project choice. The default is the UART command accelerator; alternatives are a VGA pattern
generator or a CORDIC waveform generator.
