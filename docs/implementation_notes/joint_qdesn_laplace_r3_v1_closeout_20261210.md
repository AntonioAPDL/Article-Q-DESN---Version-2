# JOINT Laplace Bridge R3 closeout

## Final state

The `laplace_bridge` reservoir-seed robustness confirmation completed on
2026-12-10 at 01:22:32 EST. Its terminal state is
`R3_COMPLETE_ARCHITECTURE_SELECTED_DOWNSTREAM_NOT_LAUNCHED`.

- Scientific branch: `work/joint-qdesn-laplace-r1a-v1-20261209`.
- Scientific commit: `613b0c0bccbc60878a2f15863ca6e34ae240bb85`.
- R3 control branch: `work/joint-qdesn-laplace-r3-v1-20261210`.
- Executed control commit: `646deff55f785e42e9df569eae1a487369a0e5cb`.
- Scenario root, relative to the scientific worktree:
  `application/cache/joint_qdesn_laplace_r1a_v1_20261209/scenarios/laplace_bridge/`.

No protected row, RHS/VB/MCMC stage, article asset, main branch, Overleaf
payload, RNNC result, or other scenario was opened or changed.

## Execution result

R3 evaluated the frozen 64-candidate R2 frontier on all three unprotected
fixtures and reservoir-seed offsets `0`, `101`, and `202`. Every worker used
all ten teacher-forced internal origins and the unchanged recursive Gaussian
posterior-predictive-mixture forecast operator.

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
| Fit-capable candidates | 24 / 64 |
| Baseline-improving candidates | 14 / 64 |

The capacity receipt records 12 distinct physical workers on CPUs
`16,17,18,19,20,21,22,23,24,25,26,27`, 16 additional free physical cores,
169 GiB free under `/data`, and 454 GiB available memory. The detached
controller and pipeline exited with status zero.

## Scientific decision

R3 selects `laplace_bridge__aoa_local1_v1_0107` under the frozen exceptional
rule `incumbent_ineligible_best_robust_candidate`. The selected architecture is
a five-layer hourglass with widths `10;18;25;17;10`, 80 retained states, four
response lags, leakage `0.9000;0.9400;0.9925;0.9925;0.9925`, spectral radii
`0.4734084289;0.6070035557;0.7405986826;0.8394446288;0.8561019919`, recurrent
probability `0.002315861262`, input probability `0.1421593187`, input scale
`0.004`, and base reservoir seed `202609250`. It retains the pure DESN readout:
intercept plus all reservoir states, identity inter-layer maps, and no raw
input bypass.

| Candidate | Eligible | Rank | Mean aCRPS | Worst aCRPS | Training MAE | H1 MAE | Recursive MAE | Seed range |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Selected `local1_v1_0107` | Yes | 1 | 0.359237109 | 0.3705362 | 0.0414497 | 0.0455876 | 0.2201290 | 0.00446874 |
| R2 incumbent `local1_v1_0089` | No | 40 | 0.3684064 | 0.3963698 | 0.1040557 | 0.1444789 | 0.2549490 | 0.02802064 |
| Pre-R2 winner `local1_v1_0126` | No | 60 | 0.3791212 | 0.4154047 | 0.1705126 | 0.1911175 | 0.2816278 | 0.05519872 |
| Historical control `aoa_v1_0001` | No | 51 | 0.3740960 | 0.3992230 | 0.0941275 | 0.1264050 | 0.2735077 | 0.02475105 |

All nine R2-incumbent contexts completed and passed worker-level scientific
and hard-functional checks. Its cross-seed aggregate nevertheless failed the
frozen fit-capability safeguards, driven by marked degradation at seed offset
202. This is a scientific robustness failure, not an execution or missing-data
failure.

The selected architecture has lower matched score in five of nine contexts and
two of three reservoir-seed means. Relative to the R2 incumbent, it improves
mean aCRPS by 2.489%, worst-context aCRPS by 6.518%, training MAE by 60.17%,
horizon-one MAE by 68.45%, recursive MAE by 13.66%, and seed-range stability by
84.05%. Relative to the historical control, it improves mean aCRPS by 3.972%
and recursive MAE by 19.52%.

This remains unprotected selector evidence. Reservoir seeds were integrated as
robustness contexts and were not selected as hyperparameters.

## Verification receipts

The following checks passed under pinned R 4.6.0:

- R3 focused test: 13 checks including the real production preflight;
- R3 exact-additive source guard: 37 checks and three mutation rejections;
- R2 regression: 15 focused and 37 source checks;
- local-expansion regression: 14 focused and 33 source checks;
- R1B regression: 20 focused and 33 source checks;
- R parsing, launcher shell syntax, and `git diff --check`;
- all 576 worker manifests and 1,152 worker entries independently recomputed;
  and
- all 11 terminal-manifest entries independently recomputed by size and
  SHA-256.

Historical source guards were run in their frozen worktrees. They were not
weakened to accept this later additive branch.

| Artifact | SHA-256 |
| --- | --- |
| R3 source manifest | `966b508aac789339252551f943480931ec616629c60790cc728f212c66330eca` |
| `r3_worker_plan.csv` | `3102215b365f70a6559e8298169fad207240b1c935cc9189c2f22ac1f4e1c5d1` |
| `r3_final_manifest.csv` | `6950771a1ede0b284668f6b147d0bf4cf869be2bfc7432ed106f045628abb9c8` |
| `r3_scores.csv` | `b66d43fa22799079e6f91794572eee1b86bdd98f4ace9934c926585a1cdc39a4` |
| `r3_aggregate.csv` | `aad56725fa58e7a18a4a5c7ac7bb65d3a83029a9fa59ba8f0372852629e59e0b` |
| `r3_seed_summary.csv` | `f0feffaec8799f6e0499aa3b67464be92482696f75036c316d36cb91e0469b2f` |
| `r3_reference_contrasts.csv` | `ade288a758228a867ce4315d147b44c06b297ea2506012e095c8d7ac4cbc0872` |
| `r3_selected_architecture.csv` | `ccce2bcf3b7d4f15d2b2852c3bcab9b8a5c2a3cef15232f044436c82c67f4a64` |
| `r3_decision.csv` | `748470bf5a07b70f9ba22c8ead59c1ff19ba05ea56f119ecc0a82f31bd52b825` |

## Next authorized phase

R3 closes Laplace Bridge ridge architecture selection. The only authorized
next phase is normal-RHS calibration on unprotected evidence. It must retain
all 24 fit-capable R3 architectures in F1, evaluate the frozen broad `tau0`
grid, confirm finalists across the same three reservoir-seed offsets, and then
calibrate the slab before freezing (but not running) median AL. Quantile VB,
MCMC, protected evaluation, article integration, and Overleaf remain blocked.
