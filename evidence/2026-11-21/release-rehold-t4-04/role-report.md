# Role report

| Run | Status | Model calls | Tokens in / out | Baseline LUT | Best LUT | Evaluator verdicts | Repairs |
|---|---|---:|---:|---:|---:|---|---|
| crc16_stream_build | done | 11 | 406,426 / 6,602 | 14 | 14 | REJECT 3 | golden-model attempts 1 |
| rr_regfile_build | done | 10 | 337,229 / 6,639 | 49 | 38 | ACCEPT 2 | golden-model attempts 2 |
| spi_master_build | done | 11 | 444,114 / 7,383 | 19 | 17 | ACCEPT 1, REJECT 2 | — |

## crc16_stream_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 3 | 0 | 0 |
| generator.generate | 4 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 14 | 34 | 0.32 | yes |  |
| 1 | REJECT | True | 15 | 18 | 0.087 |  |  |
| 2 | REJECT | True | 15 | 18 | 0.087 |  |  |
| 3 | REJECT | True | 15 | 18 | 0.087 |  |  |

## rr_regfile_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 2 | 0 | 0 |
| generator.generate | 4 | 0 | 0 |
| generator.golden_model | 2 | 0 | 0 |
| planner.plan | 2 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 49 | 90 | 0.554 | yes |  |
| 1 | ACCEPT | True | 46 | 34 | 0.195 | yes |  |
| 2 | ACCEPT | True | 38 | 34 | 0.195 | yes |  |

## spi_master_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| doctor.surgery | 1 | 0 | 0 |
| evaluator.evaluate | 3 | 0 | 0 |
| generator.generate | 4 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 19 | 29 | 0.102 | yes |  |
| 1 | ACCEPT | True | 17 | 24 | 0.213 | yes |  |
| 2 | REJECT | True | 21 | 26 | 0.302 |  |  |
| 3 | REJECT | True | 17 | 24 | 0.317 |  |  |
