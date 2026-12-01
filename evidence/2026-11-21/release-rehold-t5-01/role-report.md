# Role report

| Run | Status | Model calls | Tokens in / out | Baseline LUT | Best LUT | Evaluator verdicts | Repairs |
|---|---|---:|---:|---:|---:|---|---|
| axil_regs_build | done | 15 | 615,044 / 14,152 | 95 | 95 | REJECT 3 | golden-model attempts 3 |
| fir16_sym_build | model_blocked | 21 | 805,139 / 18,966 | — | — | ACCEPT 1, REJECT 4 | golden-model attempts 1 |
| uart_rx_fifo_build | model_blocked | 12 | 333,535 / 8,601 | — | — | ACCEPT 1 | golden-model attempts 3 |

## axil_regs_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 3 | 0 | 0 |
| generator.generate | 6 | 0 | 0 |
| generator.golden_model | 3 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 95 | 254 | 5.559 | yes |  |
| 1 | REJECT | True | 102 | 222 | 6.365 |  |  |
| 2 | REJECT | True | 95 | 254 | 5.559 |  |  |
| 3 | REJECT | True | 95 | 254 | 6.193 |  |  |

## fir16_sym_build: model_blocked
- error: CODEX_QUOTA: role 'evaluator': CODEX_QUOTA: worker exited 1:  You’ve hit your usage limit. Upgrade to Pro (https://chatgpt.com/explore/pro), visit https://chatgpt.com/settings/usage to purchase more credits or try again at Nov 30th, 2026 1:25 AM.  You’ve hit your usage limit. Upgrade to Pro (https://chatgpt.com/explore/pro), visit https://chatgpt.com/settings/usage to purchase more credits or try again at Nov 30th, 2026 1:25 AM

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| doctor.surgery | 1 | 0 | 0 |
| evaluator.evaluate | 5 | 1 | 0 |
| generator.generate | 7 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 6 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 33 | 301 | 0.243 | yes |  |
| 1 | REJECT | True | 20 | 273 | -2.136 |  |  |
| 2 | ACCEPT | True | 19 | 301 | 0.256 | yes |  |
| 3 | REJECT | True | 19 | 301 | 0.228 |  |  |
| 4 | REJECT | True | 19 | 301 | 0.264 |  |  |
| 5 | REJECT | True | 19 | 301 | 0.308 |  |  |

## uart_rx_fifo_build: model_blocked
- error: CODEX_QUOTA: role 'timing_doctor': CODEX_QUOTA: worker exited 1:  You’ve hit your usage limit. Upgrade to Pro (https://chatgpt.com/explore/pro), visit https://chatgpt.com/settings/usage to purchase more credits or try again at Nov 30th, 2026 1:25 AM.  You’ve hit your usage limit. Upgrade to Pro (https://chatgpt.com/explore/pro), visit https://chatgpt.com/settings/usage to purchase more credits or try again at Nov 30th, 2026 1:25 AM

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| doctor.surgery | 0 | 1 | 0 |
| evaluator.evaluate | 1 | 0 | 0 |
| generator.generate | 5 | 0 | 0 |
| generator.golden_model | 3 | 0 | 0 |
| planner.plan | 2 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 50 | 50 | -1.296 | yes |  |
| 1 | ACCEPT | True | 52 | 58 | 0.033 | yes |  |
