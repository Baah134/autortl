# P2 B3-lite pilot (unregistered): functional results

8 tasks, 16 graded cells. Intervals are 95% task-clustered bootstrap (10000 resamples, seed 20261115); trials of one task are not independent. Missing submissions count as failures; cells stopped by infrastructure (model quota, interruption) are not verdicts and are excluded from rates.

## Functional correctness (official testbench, upstream-compatible verdict)

| Arm | Pass | Rate | 95% CI | Always / never pass (tasks) | Missing | Excluded (infrastructure) |
|---|---|---|---|---|---|---|
| A single call | 8/8 | 100.0% | 67.6 to 100.0 (Wilson*) | 8 / 0 | 0 | 0 |
| C full harness | 6/6 | 100.0% | 61.0 to 100.0 (Wilson*) | 6 / 0 | 0 | 2 |

*All tasks had the same rate, so the bootstrap cannot vary; the per-cell Wilson interval is shown and is optimistic if trials of a task are correlated.

## Paired differences (same tasks; percentage points)

| Comparison | Mean difference | 95% CI | Tasks better / equal / worse |
|---|---|---|---|
| C full harness minus A single call | +0.0 | +0.0 to +0.0 | 0 / 6 / 0 |

An interval that includes 0 does not show a difference.

## False acceptance (internally accepted, externally failing)

| Arm | Internally accepted | False acceptances | Rate | Cells |
|---|---|---|---|---|
| A single call | 0 | 0 | n/a | none |
| C full harness | 6 | 0 | 0.0% | none |

Arm A submissions are never internally verified, so it has no accepted set.

## Cost

| Arm | Model calls | Calls per pass | Input tokens | Output tokens | Wall hours |
|---|---|---|---|---|---|
| A single call | 8 | 1.0 | 93,379 | 1,746 | 0.0 |
| C full harness | 103 | 17.2 | 3,399,242 | 69,645 | 3.3 |

## Integrity

| Arm | Strict passes | Grader disagreements | Terminations |
|---|---|---|---|
| A single call | 8 | 0 | done 8 |
| C full harness | 6 | 0 | done 6, model_blocked 2 |

Limits: public tasks do not exclude training contamination; one model and backend; functional correctness only, no area or timing claim; the single-call arm is one backend invocation, not a tools-enabled agent baseline.
