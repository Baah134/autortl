# P2 B3-lite pilot (unregistered): single call vs AutoRTL minimize_luts, 8 tasks x 1 trial

8 tasks. Every passing design synthesised and routed out of context on xc7a35tcpg236-1 at 10.0 ns (Vivado v.2025.2 (win64) Build 6299465 Fri Nov 14 19:35:11 GMT 2025). Only tasks functionally correct in both arms are compared. Intervals are 95% task-clustered bootstrap (10000 resamples, seed 20261115).

**Verdict (DRAFT (docs/DECISIONS.md, B3 entry awaiting owner approval)):** `insufficient_pairs`

## Arms

| Arm | Functional passes | Measured | Synthesis failed | Timing closed | Closure rate | Median LUT |
|---|---|---|---|---|---|---|
| A single call | 8/8 | 8 | 0 | 8 | 100.0% | 97 |
| C-opt harness | 6/6 | 6 | 0 | 6 | 100.0% | 253 |

## Paired comparison (C-opt over A)

Functional pairs: 6; area pairs: 6.

- LUT ratio (primary, geometric mean of (LUT+1)): 0.741 (95% CI 0.588 to 0.917; 6 tasks, smaller/equal/larger 4/2/0)
- FF ratio (descriptive): 0.895 (95% CI 0.718 to 1.000; 6 tasks, smaller/equal/larger 1/5/0)
- WNS difference (descriptive, 6 tasks): -1.059 ns (95% CI -2.599 to +0.102)
- Timing closure difference: +0.0 pp (95% CI +0.0 to +0.0; better/equal/worse 0/6/0)

| Task | LUT ratio C-opt/A |
|---|---|
| Prob018_mux256to1 | 0.986 |
| Prob043_vector5 | 0.524 |
| Prob108_rule90 | 1.000 |
| Prob115_shift18 | 1.000 |
| Prob144_conwaylife | 0.604 |
| Prob153_gshare | 0.531 |

## Disclosures

- Only 6 tasks are functionally correct and measured in both arms (registered minimum 10); the result is descriptive only.
- 2 of 8 cells of full were stopped by infrastructure; the result is descriptive only.
- 2 of 8 tasks have no trial correct in both arms and carry no PPA comparison.

Limits: out-of-context timing covers internal clocked paths only (ports are unconstrained unless the design has no register-to-register path); one part and period; one model.
