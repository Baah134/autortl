# AutoRTL current checkpoint

One current section only. History lives in `docs/PROGRESS.md` and Git. The plan
of record is `docs/ROADMAP.md`; the review behind it is
`docs/REVIEW_2026-11-15.md`.

## Current — December 1, 2026: v1.0.0 released

Coordinator: Claude. **`v1.0.0` is tagged on `b5017b43e` and published**
(GitHub release, December 1, owner approval) after the release re-hold held
every tier. Release PR Baah134/autortl#1 merged into `main` as
`b5017b43e`, and the v1.1 work as PR Baah134/autortl#2 (`85b939a31`), both
on November 28 with CI green, as merge commits so the commits evidence cites
stay in `main`'s history. `codex/contract-context` is kept: it is the release
runtime the re-hold evidence names.

**final-02 done.** All 360 cells attempted November 21 11:28; graded by
`benchmark.finish`, audit PASS, archived in
`evidence/2026-11-21/final-02-results`. Registered verdict
`single_call_better`: single call 94.1% (111/118), ablation 84.7%, full
harness 86.1% (99/115); C minus A -9.2 pp (95% CI -19.2 to -0.8); C minus B
+0.4 pp (no material difference); 7.4x model calls per pass. False acceptance
9.1% (B), 10.0% (C), flagged. Infrastructure stops 2 / 2 / 5, under the limit.
README row, Known limits, `docs/RESULTS.md`, ROADMAP B1 and the release drafts
carry the verdict.

**Failure review** (taxonomy filed; verdict unchanged): planner misreadings
shared by oracle and RTL (Prob066 reset clearing a history register, Prob139
sampling phase, Prob070 don't-care cover) explain most of the gap
(`planner_spec_error_shared_by_oracle_and_rtl`); Prob131 and Prob153 are
fixed since (bench-fixes); Prob093 and Prob149 references contradict their
prose and fail every arm (`official_reference_contradicts_request`, 5 of C's
11 false acceptances); Prob027 full#2 is a correct design the Icarus grader
rejects for a Vivado attribute (`grader_rejects_vendor_attribute`).

**flash-03 done (November 26):** closed-book Gemini 3.8 Flash-low single call
on the final-02 tasks, registered before any cell (re-frozen once, before any
cell, after the agy CLI update lingered ~100 s after each result; bridge fixed,
`agy_exits_late_after_result`). 103/120 (85.8%, CI 75.8 to 94.2), no
infrastructure stops; paired with Codex arm A -8.3 pp (CI -15.8 to -1.7),
descriptive. Fails Prob066/Prob139 like the harness planner did. Evidence
`evidence/2026-11-26/flash-03-results`. Its pinned worktree is removed.

**Merged:** `c6-dedupe` (with bench-fixes) into this branch (`1d841a53e`).
Suites green on the merge: 2,384 harness, 325 tooling, ruff clean, evidence
audit PASS. `docs/WALKTHROUGH.md` line references replaced by symbol names.

**Release re-hold** (curriculum tiers re-held once on the release runtime,
`1c341f798`, by `tools/signoff.py` through a driver that counts only verdict
campaigns toward the cap of 6): **done, every tier 0 to 5 held** (December 1;
qualifying campaigns t0-01..03, t1-03/05/06, t2-05/06/08, t3-02/03/05,
t4-01/03/04, t5-03/05/07; 12 quota no-verdict campaigns archived, not
counted). Evidence committed as `a47b30a47` on `claude/release-rehold`, audit
PASS, PR Baah134/autortl#7. History of the pass: Tier 2 campaign 2 scored
2/4 because two designs failed xelab with [XSIM 43-3409]: in that worktree
xelab's object path was exactly 260 characters (Windows MAX_PATH). The pass
continues on the same commit from a short-path worktree (`C:/Users/<user>/ar`;
a `subst` drive is resolved back to the long path); t2-02 stays in the record,
tier 2's streak restarts. Campaigns t2-03 and t2-04 gave no verdict (Codex
quota); t2-04 confirmed the short path builds. On November 28 t2-05 and t2-06
each passed 4/4 with no 43-3409 (two of the three qualifying campaigns in a
row tier 2 needs); t2-07 gave no verdict (Codex quota) and the driver starts
t2-08 when the quota resets. Three of the six counted campaigns are used
(t2-02, t2-05, t2-06); t2-08 then held tier 2. The machine must stay awake with
the lid open: on the night of November 27 a closed lid suspended it for 16 h.

**v1.1 work** (merged, PR #2): post-release fixes (signoff verdict-only cap; dispute rule
counts only attempts that ran; latency-0 example timing in the planner prompt;
43-3409 as infrastructure and a MAX_PATH check before xelab), the opt-in
Icarus grader compile check, the request cross-check (off by default), the
benchmark case study and the B3 PPA tooling with its DRAFT registration.
Also `tools/replay_run.py`, the offline replay that is the acceptance test
for the deferred evidence-register refactor (ROADMAP C6.4). CI green on the
merge.

**Exact next action:** merge PR Baah134/autortl#7 (re-hold evidence, owner
approval); v1.2 work continues on PRs Baah134/autortl#5 and #6.
Optional next work: a planner rule
against unstated behaviour, measured on a fresh task set (results on the
final-02 tasks are labelled tuned, `docs/DECISIONS.md` 2026-11-21).
`flash-02` stays withdrawn; a Flash run needs a new registration with Flash-low.

**Open:** owner decisions (B3 registration freeze: task source and
pinned model, board authorisation); research risk
`planner_spec_error_shared_by_oracle_and_rtl` (ROADMAP V1); Codex's parked
November 13 candidate-export stage in
`C:/Users/<user>/Documents/Codex/2026-10-15/hey/work/nov13-candidate-bundle-stage`.

**Environment:** ROADMAP section 3. Keep the machine awake; renew the lease
with `python scripts/lease_keeper.py --token-file <private file>`.
