# Asymmetric-Laplace-Tail S1 Matched Confirmation Closeout

## Frozen scope and status

This lane completed the predeclared S1 comparison of the two T1 challengers
against an operator-normalized fixed-specification refit of the historical
asymmetric-Laplace-tail authority. It used five fresh internal fixtures, ten
teacher-forced origins per fixture, 30 recursive steps per origin, and the same
median-driven posterior-predictive-mixture operator for every model. No final
evaluation row, article fixture, article file, joint model, exAL model, MCMC
fit, or Overleaf asset was opened or modified.

The terminal state is
`S1_COMPLETE_CHALLENGER_SELECTED_FINAL_VB_PENDING_NOT_LAUNCHED`. The selected
model is `m1_rank01_scale07`. Final seven-level VB remains a separate,
not-yet-launched stage.

## Source identities

| Item | Frozen value |
|---|---|
| Scientific worktree | `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_asymmetric_tail_r1a_v1_20261203` |
| Scientific branch | `work/joint-qdesn-asymmetric-tail-r1a-v1-20261203` |
| Scientific HEAD | `4fae1006d8b67622c61853e05d085e8fb32e0165` |
| Control worktree | `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_asymmetric_tail_s1_v1_20261204` |
| Control branch | `work/joint-qdesn-asymmetric-tail-s1-v1-20261204` |
| Runtime root | `application/cache/joint_qdesn_asymmetric_tail_r1a_v1_20261203/scenarios/asymmetric_laplace_tail` in the scientific worktree |
| Pinned runtime | R 4.6.0, one numerical thread per worker |

The production control commit recorded by every final S1 artifact is
`db6200bdf700b08c1940f9fc45685a5a546ee5ef`.

## Execution health

| Stage | Expected | Completed | Failed | Remaining |
|---|---:|---:|---:|---:|
| Fresh DGP oracle banks | 5 | 5 | 0 | 0 |
| Authority cells | 5 | 5 | 0 | 0 |
| Challenger cells | 10 | 10 | 0 | 0 |
| Total model cells | 15 | 15 | 0 | 0 |

All 15 model cells are finite, manifest-verified, functionally stable, and free
of raw or contract crossings. All five oracle manifests verify. No model cell
has a convergence review, particle-stability review, warning, or protected-row
load.

## Matched result

| Model | Role | Mean DGP score | SD | Worst | Favorable fixtures | Mean delta vs authority | Eligible |
|---|---|---:|---:|---:|---:|---:|---|
| `m1_rank01_scale07` | challenger | 0.3512320 | 0.0056195 | 0.3602800 | 3/5 | -0.00774731 | yes |
| `m1_rank02_scale07` | challenger | 0.3512628 | 0.0055411 | 0.3601223 | 3/5 | -0.00771652 | yes |
| `asymmetric_laplace_tail__aoa_v1_0001` | authority | 0.3589793 | 0.0166945 | 0.3881819 | reference | 0 | reference |

The selected challenger reduces the matched mean score by 2.158% and improves
three of five fixtures. Both challengers satisfy the frozen promotion rule and
are close numerically: their mean scores differ by about `3.08e-5`. The rule
selects the strictly smaller mean, `m1_rank01_scale07`; this is a descriptive
selection, not evidence that its prior scale is scientifically distinguishable
from the runner-up.

The selected architecture has two layers of widths `12;12`, three response
lags, leakage `0.9995;0.5723149445`, spectral radii
`0.999;0.4531566038`, recurrent sparsity `0.001;0.001`, input sparsity
`0.1;0.1`, and input scale `0.03`. Its normal RHS `tau0` is `1e5`; its AL RHS
`tau0` is `1e6`; and it uses the learned-slab RHS branch.

## Fit and coherence

| Diagnostic | Selected | Authority |
|---|---:|---:|
| Lower-tail training MAE | 0.0700059 | 0.0853094 |
| Median training MAE | 0.0292125 | 0.0433664 |
| Upper-tail training MAE | 0.1604707 | 0.2025707 |
| Lower-tail horizon-one MAE | 0.0880876 | 0.1069238 |
| Median horizon-one MAE | 0.0304035 | 0.0518133 |
| Upper-tail horizon-one MAE | 0.1680012 | 0.2418598 |
| Raw crossing pairs | 0 | 0 |
| Contract crossing pairs | 0 | 0 |

Both challengers pass every frozen authority-relative fit-competence gate. The
score improvement is not obtained by degrading training or one-step quantile
recovery.

## Hash receipts

| Artifact | SHA-256 |
|---|---|
| `s1_worker_plan.csv` | `ed9af295ebbdc6c1f916e9fbfe9dd51fbf22a4ba5b748acfa934f5c79ba1e1cd` |
| `s1_oracle_worker_plan.csv` | `6ac9c648d75b3ee6646a7b8d45f9722bab9eca1fe40d04aab324691b59f769f3` |
| `s1_oracle_final_manifest.csv` | `15084204c081f096eddd57281534a6190bb9f34f116a31b9de604e8b6fed2aaa` |
| `s1_scores.csv` | `fb19e64f84c5cfa393cd7d48f3f6cc59e86d0f432e15f8cfd35d9a79add79934` |
| `s1_aggregate.csv` | `d6cf6e3eceed7726e583083d4be54b9201dcdf0676f51ba4682d9ad28cf0a01a` |
| `s1_contrasts.csv` | `e150d952cd5e340bfedf843440f32ce1bfff084128626d09255381c3c7decc5f` |
| `s1_selected_spec.csv` | `fcf76192339764771722c2eb3b9e23967ed9e5048051ef00bb23d817183eeb6f` |
| `s1_decision.csv` | `4f8e6f32c35846781b2d7e7b76a6ee8674b6ffd482fb2898f8fcfbc173394cd6` |
| `s1_final_manifest.csv` | `405ce66470c0995089a736028994802800957e97945ceabe533e5c30c72c776d` |

The ignored runtime occupies approximately 1.4 MiB for model workers and 1.1
GiB for oracle workers. It remains excluded from Git and must be retained until
the final scenario packet has a verified transfer and retention inventory.

## Verification completed

- `test_joint_qdesn_asymmetric_tail_s1_v1.R`: pass, including production frozen-input preflight;
- asymmetric-tail T1 and M1 focused regressions: pass;
- recursive predictive-mixture regressions: pass;
- exact additive source guard: 38 pass;
- all 15 model-worker manifests and all five oracle-worker manifests: pass;
- terminal 15-row score-packet assertions: pass;
- `bash -n` for the S1 launcher: pass;
- `git diff --check`: pass.

The generic all-scenario execution test still points to a retired ignored
default runtime and was not weakened or rewritten. The historical protected
extension guard also continues to reject unapproved additive scientific paths
by design. The eventual single combined integration must authorize the exact
final JOINT surface while retaining both tests' scientific protections.

## Next action and boundary

Freeze a new continuation from this closeout for the selected model's final
seven-level VB stage. Preserve the selected architecture and priors; do not
reopen screening or use final-evaluation rows. The continuation must stop and
audit after final VB before separately freezing MCMC.

This S1 lane is scientifically complete and ready for its final-VB
continuation, but it is not the complete all-scenario packet and must not be
integrated or published.

`NOT_READY_FOR_INTEGRATION`
