# Role report

| Run | Status | Model calls | Tokens in / out | Baseline LUT | Best LUT | Evaluator verdicts | Repairs |
|---|---|---:|---:|---:|---:|---|---|
| crc16_stream_build | done | 11 | 404,759 / 6,476 | 16 | 16 | ACCEPT 1, REJECT 2 | golden-model attempts 1 |
| rr_regfile_build | done | 10 | 337,542 / 6,983 | 49 | 38 | ACCEPT 2 | golden-model attempts 2 |
| spi_master_build | done | 10 | 407,305 / 6,445 | 19 | 17 | ACCEPT 1, REJECT 2 | — |

## crc16_stream_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 3 | 0 | 0 |
| generator.generate | 4 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 16 | 34 | 0.445 | yes |  |
| 1 | ACCEPT | True | 16 | 18 | 0.062 | yes |  |
| 2 | REJECT | True | 16 | 18 | 0.062 |  |  |
| 3 | REJECT | True | 16 | 18 | 0.404 |  |  |

## rr_regfile_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 2 | 0 | 0 |
| generator.generate | 4 | 0 | 0 |
| generator.golden_model | 2 | 0 | 0 |
| planner.plan | 2 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 49 | 90 | 0.432 | yes |  |
| 1 | ACCEPT | True | 46 | 34 | 0.206 | yes |  |
| 2 | ACCEPT | True | 38 | 34 | 0.195 | yes |  |

## spi_master_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 3 | 0 | 0 |
| generator.generate | 4 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 19 | 29 | 0.28 | yes |  |
| 1 | ACCEPT | True | 17 | 29 | 0.299 | yes |  |
| 2 | REJECT | True | 19 | 26 | 0.029 |  |  |
| 3 | REJECT | True | 17 | 29 | 0.111 |  |  |
