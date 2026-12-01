# Role report

| Run | Status | Model calls | Tokens in / out | Baseline LUT | Best LUT | Evaluator verdicts | Repairs |
|---|---|---:|---:|---:|---:|---|---|
| axil_regs_build | done | 15 | 615,202 / 13,771 | 95 | 95 | REJECT 3 | golden-model attempts 3 |
| fir16_sym_build | model_blocked | 18 | 674,881 / 16,455 | — | — | ACCEPT 3, REJECT 1 | golden-model attempts 1 |
| uart_rx_fifo_build | model_blocked | 10 | 239,433 / 6,071 | — | — | ACCEPT 1 | golden-model attempts 3 |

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
| 1 | REJECT | True | 136 | 254 | 6.09 |  |  |
| 2 | REJECT | True | 95 | 254 | 5.716 |  |  |
| 3 | REJECT | True | 102 | 222 | 6.034 |  |  |

## fir16_sym_build: model_blocked
- error: CODEX_QUOTA: role 'evaluator': CODEX_QUOTA: worker exited 1:  You’ve hit your usage limit. Upgrade to Pro (https://chatgpt.com/explore/pro), visit https://chatgpt.com/settings/usage to purchase more credits or try again at Dec 4th, 2026 9:19 PM.  You’ve hit your usage limit. Upgrade to Pro (https://chatgpt.com/explore/pro), visit https://chatgpt.com/settings/usage to purchase more credits or try again at Dec 4th, 2026 9:19 PM.

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| doctor.surgery | 1 | 0 | 0 |
| evaluator.evaluate | 4 | 1 | 0 |
| generator.generate | 6 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 5 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 32 | 301 | 0.194 | yes |  |
| 1 | REJECT | True | 17 | 273 | -2.347 |  |  |
| 2 | ACCEPT | True | 26 | 301 | 0.294 | yes |  |
| 3 | ACCEPT | True | 25 | 301 | 0.365 | yes |  |
| 4 | ACCEPT | True | 22 | 285 | 0.365 | yes |  |

## uart_rx_fifo_build: model_blocked
- error: CODEX_QUOTA: role 'planner': CODEX_QUOTA: worker exited 1:  You’ve hit your usage limit. Upgrade to Pro (https://chatgpt.com/explore/pro), visit https://chatgpt.com/settings/usage to purchase more credits or try again at Dec 4th, 2026 9:19 PM.  You’ve hit your usage limit. Upgrade to Pro (https://chatgpt.com/explore/pro), visit https://chatgpt.com/settings/usage to purchase more credits or try again at Dec 4th, 2026 9:19 PM.

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 1 | 0 | 0 |
| generator.generate | 4 | 0 | 0 |
| generator.golden_model | 3 | 0 | 0 |
| planner.plan | 1 | 1 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 54 | 50 | -1.189 | yes |  |
| 1 | ACCEPT | True | 56 | 58 | 0.015 | yes |  |
