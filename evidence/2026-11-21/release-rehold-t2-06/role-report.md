# Role report

| Run | Status | Model calls | Tokens in / out | Baseline LUT | Best LUT | Evaluator verdicts | Repairs |
|---|---|---:|---:|---:|---:|---|---|
| fir8 | done | 18 | 658,316 / 32,203 | 101 | 346 | ACCEPT 2, REJECT 4 | — |
| packet_fifo_build | done | 12 | 486,775 / 7,796 | 15 | 18 | ACCEPT 2, REJECT 1 | golden-model attempts 1 |
| skid_buffer_build | done | 9 | 291,852 / 5,490 | 12 | 11 | ACCEPT 1, REJECT 1 | golden-model attempts 1 |
| sync_fifo_build | done | 9 | 318,592 / 5,698 | 13 | 19 | ACCEPT 2 | golden-model attempts 1 |

## fir8: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| doctor.surgery | 2 | 0 | 0 |
| evaluator.evaluate | 4 | 0 | 0 |
| generator.generate | 6 | 0 | 0 |
| planner.plan | 6 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 101 | 128 | -9.981 | yes |  |
| 1 | ACCEPT | True | 335 | 160 | -1.796 | yes |  |
| 2 | ACCEPT | True | 346 | 151 | 0.377 | yes |  |
| 3 | REJECT | True | 409 | 152 | -1.4 |  |  |
| 4 | REJECT | False | None | None | None |  |  |
| 5 | REJECT | False | None | None | None |  |  |
| 6 | REJECT | True | 274 | 151 | 0.149 |  |  |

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
| 1 | ACCEPT | True | 23 | 29 | -0.163 | yes |  |
| 2 | ACCEPT | True | 18 | 30 | 0.3 | yes |  |
| 3 | REJECT | True | 25 | 30 | 0.317 |  |  |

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
| 0 | BASELINE | True | 12 | 18 | 0.155 | yes |  |
| 1 | ACCEPT | True | 11 | 18 | 0.146 | yes |  |
| 2 | REJECT | True | 11 | 18 | 0.438 |  |  |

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
| 1 | ACCEPT | True | 19 | 15 | 0.155 | yes |  |
| 2 | ACCEPT | True | 19 | 13 | 0.141 | yes |  |
