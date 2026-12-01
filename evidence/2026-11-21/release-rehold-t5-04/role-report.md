# Role report

| Run | Status | Model calls | Tokens in / out | Baseline LUT | Best LUT | Evaluator verdicts | Repairs |
|---|---|---:|---:|---:|---:|---|---|
| axil_regs_build | done | 15 | 615,104 / 13,463 | 95 | 95 | REJECT 3 | golden-model attempts 3 |
| fir16_sym_build | model_blocked | 21 | 806,003 / 18,069 | — | — | ACCEPT 2, REJECT 3 | golden-model attempts 1 |
| uart_rx_fifo_build | model_blocked | 11 | 283,884 / 8,211 | — | — | ACCEPT 1 | golden-model attempts 3 |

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
| 2 | REJECT | True | 102 | 222 | 5.867 |  |  |
| 3 | REJECT | True | 95 | 254 | 5.716 |  |  |

## fir16_sym_build: model_blocked
- error: CODEX_QUOTA: role 'evaluator': CODEX_QUOTA: worker exited 1:  You’ve hit your usage limit. Upgrade to Pro (https://chatgpt.com/explore/pro), visit https://chatgpt.com/settings/usage to purchase more credits or try again at 2:05 PM.  You’ve hit your usage limit. Upgrade to Pro (https://chatgpt.com/explore/pro), visit https://chatgpt.com/settings/usage to purchase more credits or try again at 2:05 PM.

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| doctor.surgery | 1 | 0 | 0 |
| evaluator.evaluate | 5 | 1 | 0 |
| generator.generate | 7 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 6 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 33 | 301 | 0.269 | yes |  |
| 1 | REJECT | True | 21 | 273 | -1.768 |  |  |
| 2 | ACCEPT | True | 17 | 269 | 0.358 | yes |  |
| 3 | REJECT | True | 19 | 269 | 0.188 |  |  |
| 4 | REJECT | True | 17 | 269 | 0.381 |  |  |
| 5 | ACCEPT | True | 16 | 269 | 0.425 | yes |  |

## uart_rx_fifo_build: model_blocked
- error: CODEX_QUOTA: role 'planner': CODEX_QUOTA: worker exited 1:  You’ve hit your usage limit. Upgrade to Pro (https://chatgpt.com/explore/pro), visit https://chatgpt.com/settings/usage to purchase more credits or try again at 2:05 PM.  You’ve hit your usage limit. Upgrade to Pro (https://chatgpt.com/explore/pro), visit https://chatgpt.com/settings/usage to purchase more credits or try again at 2:05 PM.

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| doctor.surgery | 1 | 0 | 0 |
| evaluator.evaluate | 1 | 0 | 0 |
| generator.generate | 4 | 0 | 0 |
| generator.golden_model | 3 | 0 | 0 |
| planner.plan | 1 | 1 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 59 | 55 | -1.284 | yes |  |
| 1 | ACCEPT | True | 64 | 63 | 0.472 | yes |  |
