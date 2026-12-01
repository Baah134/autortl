# Role report

| Run | Status | Model calls | Tokens in / out | Baseline LUT | Best LUT | Evaluator verdicts | Repairs |
|---|---|---:|---:|---:|---:|---|---|
| axil_regs_build | done | 16 | 665,271 / 17,139 | 96 | 96 | REJECT 3 | generator repairs 1, golden-model attempts 3 |
| fir16_sym_build | model_blocked | 23 | 907,560 / 21,202 | — | — | ACCEPT 2, REJECT 4 | golden-model attempts 1 |
| uart_rx_fifo_build | model_blocked | 11 | 293,026 / 6,924 | — | — | ACCEPT 1 | golden-model attempts 3 |

## axil_regs_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 3 | 0 | 0 |
| generator.fix | 1 | 0 | 0 |
| generator.generate | 6 | 0 | 0 |
| generator.golden_model | 3 | 0 | 0 |
| planner.plan | 3 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 96 | 254 | 6.189 | yes |  |
| 1 | REJECT | True | 137 | 254 | 6.229 |  |  |
| 2 | REJECT | True | 120 | 254 | 4.134 |  |  |
| 3 | REJECT | True | 96 | 254 | 6.189 |  |  |

## fir16_sym_build: model_blocked
- error: CODEX_QUOTA: role 'evaluator': CODEX_QUOTA: worker exited 1:  You’ve hit your usage limit. Upgrade to Pro (https://chatgpt.com/explore/pro), visit https://chatgpt.com/settings/usage to purchase more credits or try again at 7:06 PM.  You’ve hit your usage limit. Upgrade to Pro (https://chatgpt.com/explore/pro), visit https://chatgpt.com/settings/usage to purchase more credits or try again at 7:06 PM.

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 6 | 1 | 0 |
| generator.generate | 8 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 7 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 32 | 245 | 0.165 | yes |  |
| 1 | ACCEPT | True | 17 | 245 | 0.24 | yes |  |
| 2 | REJECT | True | 18 | 245 | 0.175 |  |  |
| 3 | ACCEPT | True | 16 | 245 | 0.167 | yes |  |
| 4 | REJECT | True | 17 | 245 | 0.137 |  |  |
| 5 | REJECT | True | 16 | 245 | 0.175 |  |  |
| 6 | REJECT | True | 18 | 245 | 0.158 |  |  |

## uart_rx_fifo_build: model_blocked
- error: CODEX_QUOTA: role 'generator': CODEX_QUOTA: worker exited 1:  You’ve hit your usage limit. Upgrade to Pro (https://chatgpt.com/explore/pro), visit https://chatgpt.com/settings/usage to purchase more credits or try again at 7:06 PM.  You’ve hit your usage limit. Upgrade to Pro (https://chatgpt.com/explore/pro), visit https://chatgpt.com/settings/usage to purchase more credits or try again at 7:06 PM.

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| evaluator.evaluate | 1 | 0 | 0 |
| generator.generate | 4 | 1 | 0 |
| generator.golden_model | 3 | 0 | 0 |
| planner.plan | 2 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 54 | 50 | -1.296 | yes |  |
| 1 | ACCEPT | True | 56 | 58 | 0.015 | yes |  |
