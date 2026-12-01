# Role report

| Run | Status | Model calls | Tokens in / out | Baseline LUT | Best LUT | Evaluator verdicts | Repairs |
|---|---|---:|---:|---:|---:|---|---|
| fir8 | done | 20 | 783,769 / 29,599 | 101 | 344 | ACCEPT 3, REJECT 3 | — |
| packet_fifo_build | module_failed | 2 | 27,807 / 697 | — | — | — | golden-model attempts 1 |
| skid_buffer_build | module_failed | 2 | 26,776 / 391 | — | — | — | golden-model attempts 1 |
| sync_fifo_build | done | 9 | 332,900 / 5,376 | 13 | 17 | ACCEPT 2 | golden-model attempts 1 |

## fir8: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| doctor.surgery | 2 | 0 | 0 |
| evaluator.evaluate | 6 | 0 | 0 |
| generator.generate | 6 | 0 | 0 |
| planner.plan | 6 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 101 | 128 | -9.981 | yes |  |
| 1 | ACCEPT | True | 335 | 160 | -1.994 | yes |  |
| 2 | ACCEPT | True | 393 | 151 | 0.261 | yes |  |
| 3 | REJECT | True | 437 | 151 | -1.254 |  |  |
| 4 | REJECT | True | 350 | 151 | 0.322 |  |  |
| 5 | ACCEPT | True | 344 | 151 | 0.345 | yes |  |
| 6 | REJECT | True | 375 | 151 | 0.284 |  |  |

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

## sync_fifo_build: done

| Role method | Completed | Unfinished | Retries |
|---|---:|---:|---:|
| doctor.surgery | 1 | 0 | 0 |
| evaluator.evaluate | 2 | 0 | 0 |
| generator.generate | 3 | 0 | 0 |
| generator.golden_model | 1 | 0 | 0 |
| planner.plan | 2 | 0 | 0 |

| Iteration | Verdict | Sim | LUT | FF | WNS ns | Best | Error |
|---:|---|---|---:|---:|---:|---|---|
| 0 | BASELINE | True | 13 | 6 | -0.931 | yes |  |
| 1 | ACCEPT | True | 21 | 26 | -0.127 | yes |  |
| 2 | ACCEPT | True | 17 | 27 | 0.296 | yes |  |
