# JOINT Gaussian-mixture R3 closeout

## Final state

The `gaussian_mixture_bridge` reservoir-seed confirmation completed
successfully on 2026-12-07 UTC. The final state is
`R3_COMPLETE_ARCHITECTURE_SELECTED_DOWNSTREAM_NOT_LAUNCHED`.

- Scientific branch: `work/joint-qdesn-gaussian-mixture-r1a-v1-20261206`.
- Scientific commit: `dac5ac0bf680847d8f548e857fafdd4e8a4d84c6`.
- R3 control branch: `work/joint-qdesn-gaussian-mixture-r3-v1-20261206`.
- Executed control commit: `819bf30962d5961c4f16acde9eaabb7a48aa2b86`.
- Scenario root, relative to the scientific worktree:
  `application/cache/joint_qdesn_gaussian_mixture_r1a_v1_20261206/scenarios/gaussian_mixture_bridge/`.

No protected evaluation row, RHS/VB/MCMC stage, article asset, Overleaf
payload, RNNC or K-grid runtime, PriceFM runtime, or other scenario was opened
or changed. Runtime evidence remains ignored in the frozen scientific
worktree.

## Execution result

R3 evaluated the frozen 64-model R2 frontier on all three internal selector
fixtures and reservoir-seed offsets 0, 101, and 202. All workers used all ten
teacher-forced internal origins and the unchanged recursive Gaussian
posterior-predictive-mixture forecast operator.

| Gate | Result |
| --- | ---: |
| Candidate-fixture-seed workers | 576 / 576 complete |
| Execution failures | 0 |
| Contract disqualifications | 0 |
| Worker warnings | 0 |
| Non-finite primary scores | 0 |
| Hard functional failures | 0 |
| Protected rows loaded | 0 |
| Worker manifests verified | 576 / 576 |
| Worker artifact entries verified | 1,152 / 1,152 |
| Final-manifest entries verified | 11 / 11 |
| Fit-capable candidates | 46 / 64 |
| Baseline-improving candidates | 43 / 64 |

The Muscat capacity receipt records 11 distinct physical workers on CPUs
`4-14`, eight reserved physical cores, 187 GiB free under `/data`, and 433 GiB
available memory at launch. Every numerical worker used one thread at nice
level 10. The detached pipeline exit receipt is zero.

## Scientific decision

R3 selects `gaussian_mixture_bridge__aoa_v1_3041`. The reason is
`incumbent_ineligible_best_robust_candidate`: the R2 numerical incumbent
`aoa_local1_v1_0800` remained functionally finite but failed the frozen
training-fit safeguard once evaluated over all nine fixture-seed contexts.
Its mean training location MAE was `0.214173`, above the frozen limit
`0.156620`. Its horizon-one MAE remained within its separate limit.

The selected architecture is a five-layer tapered reservoir with widths
`6;6;5;4;3`, no layer reduction before the readout, 24 retained states, one
response lag, shared leakage `0.9901785647`, shared spectral radius
`0.1731310284`, expected recurrent degree one, input sparsity `0.075`, and
input scale `0.03`. The readout remains intercept plus all reservoir layers,
without raw inputs.

| Candidate | Eligible | Rank | Mean aCRPS | Worst aCRPS | Training MAE | H1 MAE | Recursive MAE | Seed range |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Selected `aoa_v1_3041` | Yes | 1 | 0.413029155 | 0.414367212 | 0.112280249 | 0.113777290 | 0.227316027 | 0.000590863 |
| R2 incumbent `aoa_local1_v1_0800` | No | 52 | 0.420667651 | 0.437429965 | 0.214172763 | 0.194041049 | 0.251690981 | 0.014800073 |
| Pre-R2 winner `aoa_v1_0523` | No | 53 | 0.420681117 | 0.436673683 | 0.212506625 | 0.209135650 | 0.254415597 | 0.022615334 |
| Historical control `aoa_v1_0001` | Yes | 32 | 0.420398813 | 0.425149321 | 0.150430423 | 0.174727017 | 0.253808655 | 0.001205570 |

Relative to the R2 incumbent, the selected model improves mean aCRPS by
1.8158%, worst-context aCRPS by 5.2723%, training MAE by 47.5749%, horizon-one
MAE by 41.3643%, recursive MAE by 9.6845%, and seed-range stability by
96.0077%. Its score is lower in seven of nine matched contexts and two of
three reservoir-seed means. It also beats the historical control in all nine
contexts and all three seed means. Against the pre-R2 winner it wins five of
nine contexts but only one of three seed means; that reference is ineligible
under the same fit safeguard and does not anchor promotion.

This is unprotected selector evidence. It supports the architecture decision,
not an article-level predictive claim.

## Verification receipts

The following checks passed under pinned R 4.6.0:

- R3 focused test with real frozen production paths: 13 checks;
- exact additive source guard: 37 checks and three mutation rejections;
- R1B regression: 20 checks;
- R2 regression: 13 checks;
- local-expansion regression in its branch-pinned frozen worktree: 14 checks;
- R parsing, launcher shell syntax, and `git diff --check`;
- all 576 worker manifests recomputed by size and SHA-256; and
- all 11 final-manifest entries verified by size and SHA-256.

| Artifact | SHA-256 |
| --- | --- |
| `r3_worker_plan.csv` | `cf4b0c43744b351b5f80a771c28ca16094ce321f44f0110d7837251d60b1b803` |
| `r3_final_manifest.csv` | `9fff5c2bdccf5be4ce9535419f945faada6bd41f749b573021a8fbdead0d83ed` |
| `r3_decision.csv` | `04e0e049470148a963fa90e21d04d9f4cedcca56ce267e0834bc24d86786e89f` |
| `r3_selected_architecture.csv` | `26d39eaa7ba25d18d19ec18d9c8bebafad6f82d3a9d9569602567dcbce2f178c` |

## Next authorized phase

R3 closes Gaussian-mixture ridge architecture selection. Do not reopen this
screen, expose protected evaluation, or integrate the case separately. The
next case-specific phase should freeze the selected architecture and perform
normal-RHS calibration on unprotected training/validation evidence, followed
by the nested independent/joint AL and exAL VB workflow and fresh compatible
MCMC. Every exAL MCMC fit must use exact M0; AL must use the corrected
unbounded-scale kernel. The Gaussian-mixture case should join the combined
32-cell evidence packet only after all eight scenarios close.
