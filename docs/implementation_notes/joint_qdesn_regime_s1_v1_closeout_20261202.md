# Regime-Shift S1 Matched Confirmation Closeout

## Frozen scope and status

This lane completed the predeclared S1 comparison of the two T1 challengers
against an operator-normalized fixed-specification refit of the historical
regime-shift authority. It used five fresh internal fixtures, ten teacher-forced
origins per fixture, 30 recursive steps per origin, and the same median-driven
posterior-predictive-mixture operator for every model. No final-evaluation row,
article fixture, article file, joint model, exAL model, MCMC fit, or Overleaf
asset was opened or modified.

The terminal state is
`S1_COMPLETE_CHALLENGER_SELECTED_FINAL_VB_PENDING_NOT_LAUNCHED`.
The selected model is `m1_rank01_scale06`. Final seven-level VB remains a
separate, not-yet-launched stage.

## Source identities

| Item | Frozen value |
|---|---|
| Scientific worktree | `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_all_scenario_operator_aligned_base_v1_20261129` |
| Scientific branch | `work/joint-qdesn-all-scenario-operator-aligned-base-v1-20261129` |
| Scientific HEAD | `aee8181eab15dcd7c87b8733a5af43550cebeb01` |
| Control worktree | `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_regime_s1_v1_20261202` |
| Control branch | `work/joint-qdesn-regime-s1-v1-20261202` |
| Runtime root | `application/cache/joint_qdesn_all_scenario_operator_aligned_v1_20261129/scenarios/regime_shift` in the scientific worktree |
| Pinned runtime | R 4.6.0, one numerical thread per worker |

The production control commit recorded by every final S1 artifact is
`4b5065a51e428fd5c62f35e0d15f63546a0f5188`.

## Execution health

| Stage | Expected | Completed | Failed | Remaining |
|---|---:|---:|---:|---:|
| Fresh DGP oracle banks | 5 | 5 | 0 | 0 |
| Authority cells | 5 | 5 | 0 | 0 |
| Challenger cells | 10 | 10 | 0 | 0 |
| Total model cells | 15 | 15 | 0 | 0 |

All 15 model cells are finite, manifest-verified, functionally stable, and free
of contract crossings. All five oracle manifests verify. No model cell has a
convergence review, particle-stability review, warning, or protected-row load.

## Matched result

| Model | Role | Mean DGP score | SD | Worst | Favorable fixtures | Mean delta vs authority | Eligible |
|---|---|---:|---:|---:|---:|---:|---|
| `m1_rank01_scale06` | challenger | 0.4373559 | 0.0013886 | 0.4395563 | 5/5 | -0.00367454 | yes |
| `m1_rank03_scale04` | challenger | 0.4373561 | 0.0013905 | 0.4395565 | 5/5 | -0.00367437 | yes |
| `regime_shift__aoa_v1_0001` | authority | 0.4410305 | 0.0036110 | 0.4441914 | reference | 0 | reference |

The selected challenger reduces the matched mean score by 0.833% and wins all
five fixtures. The two challengers are effectively tied numerically: their mean
scores differ by approximately `1.70e-7`. The frozen rule nevertheless selects
the strictly smaller mean, `m1_rank01_scale06`; this is a descriptive selection,
not evidence that its prior scale is scientifically distinguishable from the
runner-up.

The selected architecture has three layers of widths `19;35;18`, six response
lags, leakage `0.9995;0.9417231192;0.7481167246`, spectral radii
`0.17890468825;0.06332492502;0.01`, recurrent sparsity `0.2;0.2;0.2`, input
sparsity `0.05;0.05;0.05`, and input scale `0.003`. Its normal RHS `tau0` is
`1e5`; its AL RHS `tau0` is `2e5`; and its fixed slab variance is 64.

## Fit and coherence

| Diagnostic | Selected | Authority |
|---|---:|---:|
| Lower-tail training MAE | 0.1526819 | 0.1958147 |
| Median training MAE | 0.0463921 | 0.0910068 |
| Upper-tail training MAE | 0.1563785 | 0.2069914 |
| Lower-tail horizon-one MAE | 0.1560502 | 0.1945794 |
| Median horizon-one MAE | 0.0541138 | 0.0935728 |
| Upper-tail horizon-one MAE | 0.1989109 | 0.2297302 |
| Raw crossing pairs | 0 | 0 |
| Contract crossing pairs | 0 | 0 |

Both challengers pass every frozen authority-relative fit-competence gate.
The score improvement is therefore not purchased through degraded one-step or
training quantile recovery.

## Corrective implementation findings

Two pre-production defects were found and corrected before the full launch:

1. cell-level crossing counts were initially left as row-level vectors; the
   implementation now sums them into one scalar per model-fixture cell;
2. the shared M1 initializer passed numeric `NA` as a fixed RHS slab for the
   historical learned-slab authority; absent or invalid fixed values now route
   to the learned-slab branch, while finite positive challenger slabs are
   unchanged.

The first authority sentinel then completed with a learned slab, one summary
row, score 0.4441914, zero crossings, zero warnings, and no review flags. A
third correction made frozen-plan equality depend on deterministic serialized
CSV bytes rather than in-memory column classes. No scientific contract or
selection rule changed.

## Hash receipts

| Artifact | SHA-256 |
|---|---|
| `s1_worker_plan.csv` | `81d3fd6eda8ae73c2a30c64f3332fecac0cd316dc30a02bc7d01f313ec70f1fc` |
| `s1_oracle_worker_plan.csv` | `590b53164f6652ba6e03bbd227d012936ac7b13ee75822b00f504ed8fb9d0336` |
| `s1_oracle_final_manifest.csv` | `bda638ce6f695abf46a11c8b1be246bf4a905a8ac3c60e07b4527e654d8cd40d` |
| `s1_scores.csv` | `fed718badb8805ac0174ec9d22d651d8fcf0078b2895912d2957bd866ff0216d` |
| `s1_aggregate.csv` | `f6446fd3499bcf245828efe6c075d67e9e4a6c48e498008de355dcd3500a79d4` |
| `s1_contrasts.csv` | `2f041d6bc1f4b8a01c05ad7ae461c6b4b9f92d860e2c388da4455c9f05c6b57c` |
| `s1_selected_spec.csv` | `381c41f2c3b9aebd03a4c75cbb0d8d15e1357717fb59e5d62a33745794e7a815` |
| `s1_decision.csv` | `670f1b4b70bf3230954c3d12d5ee726e2b008aba42079ba35379ec9d95294e8c` |
| `s1_final_manifest.csv` | `8f08b46f1fbcadf73638d3d90492a0dcfe0b2c6786565c700a37ab8fc6b93fdc` |

The ignored runtime occupies approximately 2.5 MiB for model workers and
1.1 GiB for oracle workers. It must remain excluded from Git and retained until
the final scenario packet has a verified transfer/retention inventory.

## Verification completed

- `test_joint_qdesn_regime_s1_v1.R`: pass, including production frozen-input preflight;
- `test_joint_qdesn_regime_t1_v1.R`: pass;
- `test_joint_qdesn_regime_m1_v1.R`: pass;
- `test_joint_qdesn_regime_rhs_v1.R`: pass;
- `test_joint_qdesn_regime_r3_v1.R`: pass;
- `test_joint_qdesn_recursive_predictive_mixture.R`: pass;
- `test_joint_qdesn_recursive_predictive_mixture_protected_v1.R`: pass;
- all 15 model-worker manifests and all five oracle-worker manifests: pass;
- terminal 15-row score-packet assertions: pass;
- `bash -n` for the S1 launcher: pass;
- `git diff --check`: pass.

The historical protected-extension source guard continues to reject additive
post-extension scientific paths by design. It was not weakened in this lane.
The eventual single combined integration must authorize the exact final JOINT
surface while retaining that guard's mutation tests.

## Next action and boundary

Freeze a new continuation from this closeout for the selected model's final
seven-level VB stage. Preserve the selected architecture and priors; do not
reopen screening or use final-evaluation rows. The continuation must stop and
audit after final VB before separately freezing MCMC.

This S1 lane is scientifically complete and ready for its final-VB
continuation, but it is not the complete all-scenario packet and must not be
integrated or published.

`NOT_READY_FOR_INTEGRATION`
