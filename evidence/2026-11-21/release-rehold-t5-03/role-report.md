# Role report

| Run | Status | Model calls | Tokens in / out | Baseline LUT | Best LUT | Evaluator verdicts | Repairs |
|---|---|---:|---:|---:|---:|---|---|
| axil_regs_build | done | 15 | 616,114 / 14,123 | 96 | 96 | REJECT 3 | golden-model attempts 3 |
| fir16_sym_build | done | 25 | 1,045,527 / 23,648 | 30 | 17 | ACCEPT 1, REJECT 7 | golden-model attempts 1 |
| uart_rx_fifo_build | done | 16 | 604,806 / 15,178 | 64 | 57 | ACCEPT 2, REJECT 1 | golden-model attempts 3 |

## axil_regs_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 3 | 0 | 0 |
| generator.generate | 6 | 0 | 0 |
| generator.golden_model | 3 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 96 | 254 | 6.23 | yes |  |
| 1 | REJECT | True | 137 | 254 | 5.866 |  |  |
| 2 | REJECT | True | 98 | 222 | 6.215 |  |  |
| 3 | REJECT | True | 96 | 254 | 6.107 |  |  |

## fir16_sym_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 8 | 0 | 0 |
| generator.generate | 9 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 7 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 30 | 273 | 0.477 | yes |  |
| 1 | ACCEPT | True | 17 | 245 | 1.265 | yes |  |
| 2 | REJECT | True | 17 | 245 | 1.174 |  |  |
| 3 | REJECT | True | 17 | 245 | 1.174 |  |  |
| 4 | REJECT | True | 19 | 245 | 0.886 |  |  |
| 5 | REJECT | True | 17 | 245 | 0.986 |  |  |
| 6 | REJECT | True | 17 | 245 | 1.265 |  |  |
| 7 | REJECT | True | 17 | 245 | 1.265 |  |  |
| 8 | REJECT | True | 17 | 245 | 1.265 |  |  |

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
| 0 | BASELINE | True | 64 | 55 | -1.284 | yes |  |
| 1 | ACCEPT | True | 67 | 64 | 0.523 | yes |  |
| 2 | ACCEPT | True | 57 | 59 | 0.538 | yes |  |
| 3 | REJECT | True | 58 | 59 | 0.548 |  |  |
