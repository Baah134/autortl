# Role report

| Run | Status | Model calls | Tokens in / out | Baseline LUT | Best LUT | Evaluator verdicts | Repairs |
|---|---|---:|---:|---:|---:|---|---|
| axil_regs_build | done | 15 | 615,125 / 14,031 | 95 | 95 | REJECT 3 | golden-model attempts 3 |
| fir16_sym_build | done | 24 | 992,911 / 21,182 | 33 | 10 | ACCEPT 3, REJECT 4 | golden-model attempts 1 |
| uart_rx_fifo_build | done | 16 | 605,284 / 14,887 | 62 | 51 | ACCEPT 2, REJECT 1 | golden-model attempts 3 |

## axil_regs_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 3 | 0 | 0 |
| generator.generate | 6 | 0 | 0 |
| generator.golden_model | 3 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 95 | 254 | 5.716 | yes |  |
| 1 | REJECT | True | 136 | 254 | 5.734 |  |  |
| 2 | REJECT | True | 95 | 254 | 5.716 |  |  |
| 3 | REJECT | True | 124 | 254 | 5.579 |  |  |

## fir16_sym_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| doctor.surgery | 1 | 0 | 0 |
| evaluator.evaluate | 7 | 0 | 0 |
| generator.generate | 8 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 7 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 33 | 301 | 0.268 | yes |  |
| 1 | ACCEPT | True | 18 | 301 | 0.407 | yes |  |
| 2 | REJECT | True | 16 | 273 | -2.139 |  |  |
| 3 | ACCEPT | True | 17 | 269 | 0.358 | yes |  |
| 4 | REJECT | True | 17 | 269 | 0.358 |  |  |
| 5 | REJECT | True | 17 | 269 | 0.352 |  |  |
| 6 | REJECT | True | 17 | 269 | 0.347 |  |  |
| 7 | ACCEPT | True | 10 | 253 | 0.237 | yes |  |

## uart_rx_fifo_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| doctor.surgery | 1 | 0 | 0 |
| evaluator.evaluate | 3 | 0 | 0 |
| generator.generate | 6 | 0 | 0 |
| generator.golden_model | 3 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 62 | 55 | -1.222 | yes |  |
| 1 | ACCEPT | True | 61 | 63 | 0.015 | yes |  |
| 2 | ACCEPT | True | 51 | 59 | 0.452 | yes |  |
| 3 | REJECT | True | 51 | 59 | 0.452 |  |  |
