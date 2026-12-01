# Role report

| Run | Status | Model calls | Tokens in / out | Baseline LUT | Best LUT | Evaluator verdicts | Repairs |
|---|---|---:|---:|---:|---:|---|---|
| counter8_build | done | 4 | 122,573 / 1,623 | 6 | 6 | REJECT 1 | — |
| debouncer_build | done | 19 | 575,968 / 8,679 | 3 | 2 | ACCEPT 1, REJECT 3 | golden-model attempts 3, planner spec attempts 2 |
| encoder8_build | done | 4 | 125,671 / 2,165 | 6 | 4 | ACCEPT 1 | — |
| pwm | done | 15 | 512,464 / 5,742 | 7 | 0 | ACCEPT 2, REJECT 3 | — |

## counter8_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 1 | 0 | 0 |
| generator.generate | 2 | 0 | 0 |
| planner.plan | 1 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 6 | 8 | 0.424 | yes |  |
| 1 | REJECT | True | 6 | 8 | 0.555 |  |  |

## debouncer_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 4 | 0 | 0 |
| generator.generate | 5 | 0 | 0 |
| generator.golden_model | 3 | 0 | 0 |
| planner.make_spec | 2 | 0 | 0 |
| planner.plan | 4 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 3 | 4 | 0.57 | yes |  |
| 1 | ACCEPT | True | 2 | 4 | 0.577 | yes |  |
| 2 | REJECT | True | 3 | 4 | 0.556 |  |  |
| 3 | REJECT | True | 3 | 4 | 0.565 |  |  |
| 4 | REJECT | True | 3 | 4 | 0.568 |  |  |

## encoder8_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 1 | 0 | 0 |
| generator.generate | 2 | 0 | 0 |
| planner.plan | 1 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 6 | 4 | 0.528 | yes |  |
| 1 | ACCEPT | True | 4 | 4 | 0.556 | yes |  |

## pwm: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 5 | 0 | 0 |
| generator.generate | 5 | 0 | 0 |
| planner.plan | 5 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 7 | 9 | 0.553 | yes |  |
| 1 | REJECT | True | 10 | 9 | 0.412 |  |  |
| 2 | ACCEPT | True | 4 | 1 | 0.267 | yes |  |
| 3 | ACCEPT | True | 0 | 0 | 0.14 | yes |  |
| 4 | REJECT | True | 0 | 0 | 0.14 |  |  |
| 5 | REJECT | True | 0 | 0 | 0.14 |  |  |
