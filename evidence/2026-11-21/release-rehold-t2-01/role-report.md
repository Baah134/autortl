# Role report

| Run | Status | Model calls | Tokens in / out | Baseline LUT | Best LUT | Evaluator verdicts | Repairs |
|---|---|---:|---:|---:|---:|---|---|
| fir8 | model_blocked | 4 | 94,803 / 2,948 | — | — | — | — |
| packet_fifo_build | module_failed | 2 | 27,811 / 687 | — | — | — | golden-model attempts 1 |
| skid_buffer_build | module_failed | 2 | 26,778 / 422 | — | — | — | golden-model attempts 1 |
| sync_fifo_build | model_blocked | 5 | 104,957 / 2,255 | — | — | — | golden-model attempts 1 |

## fir8: model_blocked
- error: CODEX_QUOTA: role 'evaluator': CODEX_QUOTA: worker exited 1:  You’ve hit your usage limit. Upgrade to Pro (https://chatgpt.com/explore/pro), visit https://chatgpt.com/settings/usage to purchase more credits or try again at 8:36 AM.  You’ve hit your usage limit. Upgrade to Pro (https://chatgpt.com/explore/pro), visit https://chatgpt.com/settings/usage to purchase more credits or try again at 8:36 AM.

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| doctor.surgery | 1 | 0 | 0 |
| evaluator.evaluate | 0 | 1 | 0 |
| generator.generate | 1 | 0 | 0 |
| planner.plan | 1 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 101 | 128 | -9.981 | yes |  |

## packet_fifo_build: module_failed
- error: qualification control did not pass: ERROR: [XSIM 43-3409] Failed to compile generated C file xsim.dir/packet_fifo_core_tb_snap/obj/xsim_2.c.
ERROR: [XSIM 43-3915] Encountered a fatal error. Cannot continue. Exiting...

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| generator.generate | 1 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |

## skid_buffer_build: module_failed
- error: qualification control did not pass: ERROR: [XSIM 43-3409] Failed to compile generated C file xsim.dir/skid_buffer_core_tb_snap/obj/xsim_1.c.
ERROR: [XSIM 43-3915] Encountered a fatal error. Cannot continue. Exiting...

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| generator.generate | 1 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |

## sync_fifo_build: model_blocked
- error: CODEX_QUOTA: role 'timing_doctor': CODEX_QUOTA: worker exited 1:  You’ve hit your usage limit. Upgrade to Pro (https://chatgpt.com/explore/pro), visit https://chatgpt.com/settings/usage to purchase more credits or try again at 8:36 AM.  You’ve hit your usage limit. Upgrade to Pro (https://chatgpt.com/explore/pro), visit https://chatgpt.com/settings/usage to purchase more credits or try again at 8:36 AM.

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| doctor.surgery | 0 | 1 | 0 |
| generator.generate | 2 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 1 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 13 | 6 | -0.931 | yes |  |
