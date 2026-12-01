# Role report

| Run | Status | Model calls | Tokens in / out | Baseline LUT | Best LUT | Evaluator verdicts | Repairs |
|---|---|---:|---:|---:|---:|---|---|
| dot4_pipeline_build | done | 9 | 207,239 / 3,259 | 325 | 0 | ACCEPT 1 | golden-model attempts 3 |
| elastic_dot4_build | done | 12 | 461,621 / 8,165 | 328 | 36 | ACCEPT 2, REJECT 1 | golden-model attempts 1 |
| iterative_divider_build | done | 12 | 479,167 / 7,940 | 28 | 25 | ACCEPT 2, REJECT 1 | golden-model attempts 1 |
| signed_fir4_build | done | 12 | 446,722 / 8,342 | 48 | 50 | ACCEPT 1, REJECT 2 | golden-model attempts 1 |
| uart_fifo_build | done | 23 | 885,206 / 19,235 | 36 | 33 | ACCEPT 2, REJECT 4 | golden-model attempts 2, planner spec attempts 1 |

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
| 1 | ACCEPT | True | 0 | 18 | 0.408 | yes |  |

## elastic_dot4_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| doctor.surgery | 1 | 0 | 0 |
| evaluator.evaluate | 3 | 0 | 0 |
| generator.generate | 4 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 328 | 54 | 0.108 | yes |  |
| 1 | ACCEPT | True | 52 | 54 | 0.165 | yes |  |
| 2 | REJECT | True | 52 | 54 | -0.017 |  |  |
| 3 | ACCEPT | True | 36 | 37 | 0.004 | yes |  |

## iterative_divider_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| doctor.surgery | 1 | 0 | 0 |
| evaluator.evaluate | 3 | 0 | 0 |
| generator.generate | 4 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 28 | 38 | 0.315 | yes |  |
| 1 | REJECT | True | 30 | 38 | 0.45 |  |  |
| 2 | ACCEPT | True | 27 | 38 | 0.315 | yes |  |
| 3 | ACCEPT | True | 25 | 37 | 0.205 | yes |  |

## signed_fir4_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| doctor.surgery | 1 | 0 | 0 |
| evaluator.evaluate | 3 | 0 | 0 |
| generator.generate | 4 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 48 | 66 | -0.43 | yes |  |
| 1 | ACCEPT | True | 50 | 67 | 0.337 | yes |  |
| 2 | REJECT | True | 60 | 67 | 0.341 |  |  |
| 3 | REJECT | True | 49 | 67 | -0.005 |  |  |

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
| 0 | BASELINE | True | 36 | 27 | 0.073 | yes |  |
| 1 | REJECT | True | 36 | 27 | 0.26 |  |  |
| 2 | REJECT | True | 40 | 27 | 0.262 |  |  |
| 3 | ACCEPT | True | 34 | 27 | 0.134 | yes |  |
| 4 | REJECT | True | 34 | 27 | 0.079 |  |  |
| 5 | REJECT | True | 36 | 27 | 0.151 |  |  |
| 6 | ACCEPT | True | 33 | 27 | 0.296 | yes |  |
