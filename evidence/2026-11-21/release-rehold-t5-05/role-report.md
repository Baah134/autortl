# Role report

| Run | Status | Model calls | Tokens in / out | Baseline LUT | Best LUT | Evaluator verdicts | Repairs |
|---|---|---:|---:|---:|---:|---|---|
| axil_regs_build | done | 15 | 616,066 / 14,492 | 96 | 96 | REJECT 3 | golden-model attempts 3 |
| fir16_sym_build | done | 26 | 1,084,472 / 23,692 | 23 | 17 | ACCEPT 4, REJECT 4 | golden-model attempts 1 |
| uart_rx_fifo_build | done | 15 | 557,274 / 11,787 | 53 | 52 | ACCEPT 2, REJECT 1 | golden-model attempts 3 |

## axil_regs_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 3 | 0 | 0 |
| generator.generate | 6 | 0 | 0 |
| generator.golden_model | 3 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 96 | 254 | 6.004 | yes |  |
| 1 | REJECT | True | 103 | 222 | 5.934 |  |  |
| 2 | REJECT | True | 137 | 254 | 6.123 |  |  |
| 3 | REJECT | True | 96 | 254 | 5.498 |  |  |

## fir16_sym_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| doctor.surgery | 1 | 0 | 0 |
| evaluator.evaluate | 8 | 0 | 0 |
| generator.generate | 9 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 7 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 23 | 301 | 0.352 | yes |  |
| 1 | ACCEPT | True | 18 | 301 | 0.332 | yes |  |
| 2 | REJECT | True | 19 | 301 | 0.401 |  |  |
| 3 | REJECT | True | 17 | 273 | -1.824 |  |  |
| 4 | ACCEPT | True | 17 | 301 | 0.345 | yes |  |
| 5 | ACCEPT | True | 17 | 273 | 0.122 | yes |  |
| 6 | ACCEPT | True | 17 | 245 | 0.333 | yes |  |
| 7 | REJECT | True | 19 | 245 | 0.951 |  |  |
| 8 | REJECT | True | 19 | 245 | 0.951 |  |  |

## uart_rx_fifo_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 3 | 0 | 0 |
| generator.generate | 6 | 0 | 0 |
| generator.golden_model | 3 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 53 | 50 | -1.296 | yes |  |
| 1 | ACCEPT | True | 55 | 58 | 0.105 | yes |  |
| 2 | REJECT | True | 55 | 58 | 0.105 |  |  |
| 3 | ACCEPT | True | 52 | 58 | 0.105 | yes |  |
