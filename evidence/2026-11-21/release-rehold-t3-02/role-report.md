# Role report

| Run | Status | Model calls | Tokens in / out | Baseline LUT | Best LUT | Evaluator verdicts | Repairs |
|---|---|---:|---:|---:|---:|---|---|
| dot4_pipeline_build | done | 9 | 207,026 / 2,992 | 325 | 17 | ACCEPT 1 | golden-model attempts 3 |
| elastic_dot4_build | done | 11 | 421,024 / 6,701 | 328 | 3 | ACCEPT 2, REJECT 1 | golden-model attempts 1 |
| iterative_divider_build | done | 11 | 442,099 / 7,831 | 24 | 23 | ACCEPT 1, REJECT 2 | golden-model attempts 1 |
| signed_fir4_build | done | 11 | 408,287 / 7,465 | 48 | 38 | ACCEPT 2, REJECT 1 | golden-model attempts 1 |
| uart_fifo_build | done | 27 | 1,076,142 / 24,453 | 38 | 31 | ACCEPT 3, REJECT 5 | golden-model attempts 2, planner spec attempts 1 |

## dot4_pipeline_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 1 | 0 | 0 |
| generator.generate | 4 | 0 | 0 |
| generator.golden_model | 3 | 0 | 0 |
| planner.plan | 1 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 325 | 52 | 0.087 | yes |  |
| 1 | ACCEPT | True | 17 | 18 | 0.354 | yes |  |

## elastic_dot4_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 3 | 0 | 0 |
| generator.generate | 4 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 328 | 54 | 0.108 | yes |  |
| 1 | ACCEPT | True | 20 | 20 | 0.105 | yes |  |
| 2 | ACCEPT | True | 3 | 20 | 0.134 | yes |  |
| 3 | REJECT | True | 3 | 20 | 0.034 |  |  |

## iterative_divider_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 3 | 0 | 0 |
| generator.generate | 4 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 24 | 37 | 0.315 | yes |  |
| 1 | ACCEPT | True | 23 | 37 | 0.315 | yes |  |
| 2 | REJECT | True | 23 | 38 | 0.303 |  |  |
| 3 | REJECT | True | 25 | 37 | 0.315 |  |  |

## signed_fir4_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 3 | 0 | 0 |
| generator.generate | 4 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 48 | 66 | -0.43 | yes |  |
| 1 | ACCEPT | True | 50 | 67 | 0.337 | yes |  |
| 2 | REJECT | True | 60 | 67 | 0.337 |  |  |
| 3 | ACCEPT | True | 38 | 54 | 0.337 | yes |  |

## uart_fifo_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 8 | 0 | 0 |
| generator.generate | 10 | 0 | 0 |
| generator.golden_model | 2 | 0 | 0 |
| planner.make_spec | 1 | 0 | 0 |
| planner.plan | 6 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 38 | 28 | 0.109 | yes |  |
| 1 | ACCEPT | True | 35 | 28 | 0.26 | yes |  |
| 2 | ACCEPT | True | 34 | 27 | 0.315 | yes |  |
| 3 | REJECT | True | 35 | 27 | 0.152 |  |  |
| 4 | ACCEPT | True | 31 | 27 | 0.261 | yes |  |
| 5 | REJECT | True | 31 | 27 | 0.422 |  |  |
| 6 | REJECT | True | 33 | 27 | 0.273 |  |  |
| 7 | REJECT | True | 33 | 27 | 0.273 |  |  |
| 8 | REJECT | True | 33 | 27 | 0.273 |  |  |
