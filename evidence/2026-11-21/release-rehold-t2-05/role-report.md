# Role report

| Run | Status | Model calls | Tokens in / out | Baseline LUT | Best LUT | Evaluator verdicts | Repairs |
|---|---|---:|---:|---:|---:|---|---|
| fir8 | done | 19 | 688,349 / 14,868 | 101 | 0 | ACCEPT 2, REJECT 4 | — |
| packet_fifo_build | done | 12 | 489,282 / 8,109 | 15 | 22 | ACCEPT 3 | golden-model attempts 1 |
| skid_buffer_build | done | 8 | 259,097 / 3,755 | 12 | 7 | ACCEPT 2 | golden-model attempts 1 |
| sync_fifo_build | done | 9 | 320,774 / 5,111 | 13 | 16 | ACCEPT 2 | golden-model attempts 1 |

## fir8: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| doctor.surgery | 1 | 0 | 0 |
| evaluator.evaluate | 6 | 0 | 0 |
| generator.generate | 6 | 0 | 0 |
| planner.plan | 6 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 101 | 128 | -9.981 | yes |  |
| 1 | ACCEPT | True | 337 | 160 | -2.032 | yes |  |
| 2 | ACCEPT | True | 0 | 0 | 4.725 | yes |  |
| 3 | REJECT | True | 0 | 0 | 4.725 |  |  |
| 4 | REJECT | True | 451 | 214 | 0.381 |  |  |
| 5 | REJECT | True | 17 | 19 | 4.043 |  |  |
| 6 | REJECT | True | 299 | 376 | 1.139 |  |  |

## packet_fifo_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| doctor.surgery | 1 | 0 | 0 |
| evaluator.evaluate | 3 | 0 | 0 |
| generator.generate | 4 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 15 | 6 | -1.028 | yes |  |
| 1 | ACCEPT | True | 23 | 13 | -0.295 | yes |  |
| 2 | ACCEPT | True | 26 | 14 | 0.298 | yes |  |
| 3 | ACCEPT | True | 22 | 14 | 0.449 | yes |  |

## skid_buffer_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 2 | 0 | 0 |
| generator.generate | 3 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 2 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 12 | 18 | 0.155 | yes |  |
| 1 | ACCEPT | True | 11 | 18 | 0.171 | yes |  |
| 2 | ACCEPT | True | 7 | 18 | 0.169 | yes |  |

## sync_fifo_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| doctor.surgery | 1 | 0 | 0 |
| evaluator.evaluate | 2 | 0 | 0 |
| generator.generate | 3 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 2 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 13 | 6 | -0.931 | yes |  |
| 1 | ACCEPT | True | 21 | 26 | -0.127 | yes |  |
| 2 | ACCEPT | True | 16 | 27 | 0.308 | yes |  |
