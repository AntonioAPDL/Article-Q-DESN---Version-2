# Normal Bridge R3 seed-robustness closeout

Date: 2026-12-10

Status: `R3_COMPLETE_ARCHITECTURE_SELECTED_DOWNSTREAM_NOT_LAUNCHED`

## Scope and result

The Normal Bridge R3 confirmation is complete. It evaluated the frozen
64-candidate R2 frontier on three unprotected selector fixtures and reservoir
seed offsets `0`, `101`, and `202`. Every worker used all ten internal rolling
origins and the unchanged Gaussian posterior-predictive-mixture recursive
forecast operator.

| Gate | Result |
| --- | ---: |
| Candidate-fixture-seed workers | 576 / 576 complete |
| Execution failures | 0 |
| Contract disqualifications | 0 |
| Worker warnings | 0 |
| Protected rows loaded | 0 |
| Worker manifests verified | 576 / 576 |
| Worker artifact entries verified | 1,152 / 1,152 |
| Final-manifest entries verified | 11 / 11 |
| Fit-capable candidates | 25 / 64 |
| Baseline-improving candidates | 25 / 64 |

The detached controller exited with status zero. It used 10 distinct physical
cores represented by logical CPUs `0` through `9`, retained 11 unassigned
physical cores at launch, and recorded 162 GiB free under `/data` and 453 GiB
available memory. No worker process, launch lock, or failed-worker marker
remains.

## Scientific decision

R3 selects `normal_bridge__aoa_local1_v1_0109` under the frozen rule
`incumbent_ineligible_best_robust_candidate`. The selected architecture has
five layers with widths `17;12;7;12;16`, 64 retained states, one response lag,
shared leakage `0.94`, layer spectral radii `0.65`, recurrent probability
`0.0005894522358`, input probability `0.08605737511`, input scale `0.0005`,
and base reservoir seed `202609250`. It preserves the pure DESN readout:
intercept plus all retained states, identity inter-layer maps, and no raw input
bypass or state reduction.

| Candidate | Eligible | Rank | Mean aCRPS | Worst aCRPS | Training MAE | H1 MAE | Recursive MAE | Seed range |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Selected `local1_v1_0109` | Yes | 1 | 0.3384106 | 0.3399915 | 0.0373981 | 0.0352640 | 0.2280595 | 0.0002704 |
| R2 incumbent `aoa_v1_1849` | No | 46 | 0.3527709 | 0.3827880 | 0.1490573 | 0.1661442 | 0.2741410 | 0.0419958 |
| Historical control `aoa_v1_0001` | No | 44 | 0.3455819 | 0.3564816 | 0.1160625 | 0.1390180 | 0.2517597 | 0.0091795 |
| Pre-R2 winner `local1_v1_0256` | No | 63 | 0.4415947 | 1.0087805 | 0.1624545 | 0.2449435 | 0.4202439 | 0.3083073 |

The R2 incumbent completed all nine contexts and remained numerically finite,
but failed the cross-seed fit safeguards. The earlier local-expansion winner
also failed those safeguards and was highly seed-sensitive. This validates
retaining both older candidates as references while preventing either from
advancing through an eligibility exception.

The selected architecture improves mean score by 4.07% relative to the R2
incumbent and has lower matched score in six of nine contexts and two of three
reservoir-seed means. Its seed-level score range is 99.36% smaller. Training,
horizon-one, and recursive location MAE improve by 74.91%, 78.77%, and 16.81%,
respectively. These are unprotected selector results, not article claims.
Reservoir seeds were integrated as robustness contexts and were not tuned.

## Frozen identities and hashes

- Scientific branch: `work/joint-qdesn-normal-r1a-v1-20261210`.
- Scientific commit: `e70124a1da864fa547e75fdcbf5efcdf5e15bfc3`.
- R3 control branch: `work/joint-qdesn-normal-r3-v1-20261210`.
- Executed control commit: `036e782cacb6760b40a4021b15da00f2cabc3095`.
- R3 module SHA-256:
  `ac438b77a6b4e2f0e7fd48a5cfd39e5c2d58fab8ef11758b15d6045b6c18508f`.
- Source-manifest SHA-256:
  `9e86c6f3cb3457e59573b95af7a219dcf8e14ad67d2622492fb2d11eb1063cae`.

Runtime scenario root, relative to the scientific worktree:

`application/cache/joint_qdesn_normal_r1a_v1_20261210/scenarios/normal_bridge`

| Artifact | SHA-256 |
| --- | --- |
| `r3_worker_plan.csv` | `1782b6d6655a6102525d4c883678a8dddf9fb4f856cc5b10641fe37a36ea0454` |
| `r3_final_manifest.csv` | `c9ada23628f5b3cca68d5ec5a2e340c06a253bc1fbedc345045d8dca172e608a` |
| `r3_scores.csv` | `3c20ea27ac9a2fcfe24898982e48460ff97d855c5a6a80d9c2cf1d38819662dd` |
| `r3_aggregate.csv` | `6eefd43dd7060f1495768ff122309ac3a1e8fa9313946a40d14998013663f25e` |
| `r3_seed_summary.csv` | `10aaa027e74cda5ef0b17d8e15598b5ffe96119bf2f7b2eab72c5b0f0adb2aaa` |
| `r3_reference_contrasts.csv` | `34f52a35fc454a152ba1f0a16dd8c9fa1364447941086fce17fac8b4d1895441` |
| `r3_selected_architecture.csv` | `a70b0a87578c139ddc1bbf10a4e3bb622cd220fd1d85dd94567a18961801a39b` |
| `r3_decision.csv` | `0c2aa31aec066cb26a884e1c7c902926617e8bde9349ddb81db3e28a234634df` |
| `normal_r3_capacity_receipt.csv` | `d1e2795f08a07df6c71ca83f266597e07f27bc83ecc3fffcf0d72ccf27c17c92` |

## Verification

The following checks passed under pinned R 4.6.0:

- focused R3 test: 13 checks including the real production preflight;
- exact additive R3 source guard: 37 checks and three mutation rejections;
- R2 regression: 19 focused checks and 37 source checks;
- local-expansion regression: 14 focused checks and 33 source checks;
- R1B regression: 20 focused checks and 33 source checks;
- R parsing, launcher shell syntax, and `git diff --check`;
- all worker and terminal-manifest size/SHA-256 checks;
- zero protected-row access and preserved recursive forecast identity.

Historical source guards were run in their own frozen worktrees. They were not
weakened to authorize this later additive branch.

## Next gate

The only authorized next phase is Normal Bridge normal-RHS calibration on
unprotected evidence. It must include all 25 fit-capable R3 architectures in
the 12-value `tau0` grid, yielding 900 F1 workers. It may then run the frozen
F2 seed qualification and F3 matched-slab stages before writing, but not
executing, the median-AL M1 plan. Quantile VB, MCMC, protected evaluation,
article changes, and integration remain downstream gates.
