# Role report

| Run | Status | Model calls | Tokens in / out | Baseline LUT | Best LUT | Evaluator verdicts | Repairs |
|---|---|---:|---:|---:|---:|---|---|
| crc16_stream_build | done | 11 | 406,669 / 8,298 | 15 | 15 | REJECT 3 | golden-model attempts 1 |
| rr_regfile_build | done | 10 | 336,444 / 6,853 | 49 | 46 | ACCEPT 1, REJECT 1 | golden-model attempts 2 |
| spi_master_build | done | 10 | 407,487 / 6,462 | 21 | 19 | ACCEPT 2, REJECT 1 | — |

## crc16_stream_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 3 | 0 | 0 |
| generator.generate | 4 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 15 | 34 | 0.445 | yes |  |
| 1 | REJECT | True | 16 | 18 | 0.449 |  |  |
| 2 | REJECT | True | 16 | 18 | 0.449 |  |  |
| 3 | REJECT | True | 16 | 18 | 0.449 |  |  |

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
| 2 | REJECT | True | 46 | 34 | 0.195 |  |  |

## spi_master_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 3 | 0 | 0 |
| generator.generate | 4 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 21 | 31 | 0.118 | yes |  |
| 1 | ACCEPT | True | 20 | 26 | 0.184 | yes |  |
| 2 | ACCEPT | True | 19 | 26 | 0.316 | yes |  |
| 3 | REJECT | True | 24 | 26 | 0.157 |  |  |
