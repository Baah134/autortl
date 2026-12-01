# Role report

| Run | Status | Model calls | Tokens in / out | Baseline LUT | Best LUT | Evaluator verdicts | Repairs |
|---|---|---:|---:|---:|---:|---|---|
| dot4_pipeline_build | done | 9 | 207,097 / 3,025 | 325 | 17 | ACCEPT 1 | golden-model attempts 3 |
| elastic_dot4_build | done | 11 | 422,164 / 7,049 | 328 | 3 | ACCEPT 2, REJECT 1 | golden-model attempts 1 |
| iterative_divider_build | done | 11 | 441,383 / 7,443 | 28 | 24 | ACCEPT 3 | golden-model attempts 1 |
| signed_fir4_build | done | 12 | 425,740 / 7,591 | 48 | 50 | ACCEPT 1, REJECT 2 | generator repairs 1, golden-model attempts 1 |
| uart_fifo_build | done | 23 | 910,008 / 19,433 | 38 | 31 | ACCEPT 6 | golden-model attempts 2, planner spec attempts 1 |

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
| 1 | ACCEPT | True | 20 | 20 | 0.069 | yes |  |
| 2 | ACCEPT | True | 3 | 20 | 0.134 | yes |  |
| 3 | REJECT | True | 3 | 20 | 0.134 |  |  |

## iterative_divider_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 3 | 0 | 0 |
| generator.generate | 4 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 28 | 38 | 0.315 | yes |  |
| 1 | ACCEPT | True | 27 | 38 | 0.315 | yes |  |
| 2 | ACCEPT | True | 25 | 37 | 0.205 | yes |  |
| 3 | ACCEPT | True | 24 | 37 | 0.289 | yes |  |

## signed_fir4_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 3 | 0 | 0 |
| generator.fix | 1 | 0 | 0 |
| generator.generate | 4 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 48 | 66 | -0.444 | yes |  |
| 1 | ACCEPT | True | 50 | 67 | 0.466 | yes |  |
| 2 | REJECT | True | 60 | 67 | 0.341 |  |  |
| 3 | REJECT | True | 65 | 54 | -0.233 |  |  |

## uart_fifo_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 6 | 0 | 0 |
| generator.generate | 8 | 0 | 0 |
| generator.golden_model | 2 | 0 | 0 |
| planner.make_spec | 1 | 0 | 0 |
| planner.plan | 6 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 38 | 28 | -0.364 | yes |  |
| 1 | ACCEPT | True | 40 | 29 | 0.527 | yes |  |
| 2 | ACCEPT | True | 37 | 29 | 0.58 | yes |  |
| 3 | ACCEPT | True | 35 | 29 | 0.701 | yes |  |
| 4 | ACCEPT | True | 34 | 29 | 0.481 | yes |  |
| 5 | ACCEPT | True | 33 | 29 | 0.484 | yes |  |
| 6 | ACCEPT | True | 31 | 29 | 0.556 | yes |  |
