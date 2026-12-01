# Role report

| Run | Status | Model calls | Tokens in / out | Baseline LUT | Best LUT | Evaluator verdicts | Repairs |
|---|---|---:|---:|---:|---:|---|---|
| fir8 | done | 19 | 692,664 / 14,298 | 101 | 0 | ACCEPT 2, REJECT 4 | — |
| packet_fifo_build | done | 12 | 485,811 / 7,550 | 15 | 17 | ACCEPT 2, REJECT 1 | golden-model attempts 1 |
| skid_buffer_build | done | 9 | 295,917 / 4,815 | 11 | 7 | ACCEPT 1, REJECT 1 | golden-model attempts 1 |
| sync_fifo_build | done | 9 | 323,354 / 5,613 | 13 | 16 | ACCEPT 2 | golden-model attempts 1 |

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
| 1 | ACCEPT | True | 335 | 160 | -1.994 | yes |  |
| 2 | ACCEPT | True | 0 | 0 | 4.725 | yes |  |
| 3 | REJECT | True | 0 | 0 | 4.725 |  |  |
| 4 | REJECT | True | 0 | 0 | 4.725 |  |  |
| 5 | REJECT | True | 56 | 19 | 4.426 |  |  |
| 6 | REJECT | True | 389 | 244 | 1.024 |  |  |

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
| 1 | ACCEPT | True | 18 | 30 | 0.159 | yes |  |
| 2 | ACCEPT | True | 17 | 30 | 0.16 | yes |  |
| 3 | REJECT | True | 25 | 30 | 0.074 |  |  |

## skid_buffer_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| doctor.surgery | 1 | 0 | 0 |
| evaluator.evaluate | 2 | 0 | 0 |
| generator.generate | 3 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 2 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 11 | 18 | 0.171 | yes |  |
| 1 | ACCEPT | True | 7 | 18 | 0.169 | yes |  |
| 2 | REJECT | True | 6 | 18 | -0.564 |  |  |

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
| 2 | ACCEPT | True | 16 | 27 | 0.297 | yes |  |
