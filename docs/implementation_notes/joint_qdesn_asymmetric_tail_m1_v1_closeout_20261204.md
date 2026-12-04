# JOINT asymmetric-tail M1 closeout

Date: 2026-12-04

## Scope and decision

M1 is complete. It calibrated the median-AL RHS scale for the frozen
asymmetric-Laplace-tail architecture and the three frozen H2 parent profiles.
It did not open protected rows, change the architecture, update article assets,
launch T1, or rerun any completed worker during closeout.

The final state is `M1_COMPLETE_T1_FROZEN_NOT_LAUNCHED`:

- 216 of 216 workers completed;
- zero failed or contract-disqualified workers;
- all 24 AL profiles passed the matched fit and horizon-one safeguards;
- nine profiles met the predeclared matched-reference support rule;
- three profiles advanced to the frozen 54-worker T1 plan; and
- no protected row was opened or persisted.

This is a scientific stage closeout, not an article result or an integration
request.

## Frozen identities

- Scientific worktree:
  `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_asymmetric_tail_r1a_v1_20261203`
- Scientific branch: `work/joint-qdesn-asymmetric-tail-r1a-v1-20261203`
- Scientific HEAD: `4fae1006d8b67622c61853e05d085e8fb32e0165`
- Control branch: `work/joint-qdesn-asymmetric-tail-m1-v1-20261204`
- Completed-worker control HEAD: `fc3782d8d2f1e9e14927917e3eeb1ecf69a89076`
- Completed-worker module SHA-256:
  `517a061af30f35da72af36e705b8a45c3cb863d8ec6cdbd59b06da1d7bd0ec40`
- Frozen M1 worker-plan SHA-256:
  `c932e93ae376b3d69848044ca4d9607407e5fa7c9710d034b26a2b28e464226c`

## Scientific contract

Each profile was evaluated on three selector fixtures, three reservoir seeds,
ten internal rolling origins, and 30 recursive steps per origin. Teacher
forcing occurred only between origins. Within an origin, 32 common-random-number
coefficient and scale components generated AL posterior-predictive response
paths, and the reported median was recovered from the exact finite-component AL
mixture CDF. The primary quantity was the DGP-integrated expected median
quantile score, not aCRPS.

Fit and horizon-one safeguards compared every challenger with the scale-one AL
profile from the same H2 parent. The normal H2 fit remained diagnostic only.
This is the likelihood-matched rule frozen before production launch.

## Selected profiles

| Rank | Profile | H2 parent | AL multiplier | AL tau0 | Mean score | Matched delta | Favorable contexts | Favorable seeds |
| ---: | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | `m1_rank01_scale07` | `h2_rank01_zeta01` | 10 | 1,000,000 | 0.544426541 | -0.000547335 | 5/9 | 2/3 |
| 2 | `m1_rank02_scale01` | `h2_rank02_zeta01` | 0.001 | 10 | 0.544698601 | -0.000187981 | 5/9 | 3/3 |
| 3 | `m1_rank02_scale07` | `h2_rank02_zeta01` | 10 | 100,000 | 0.544801343 | -0.000085239 | 7/9 | 2/3 |

Lower score is better. These are selector-stage gains only. They must not be
described as protected confirmation or article-ready evidence.

All selected profiles passed the hard functional checks. Their worst training
quantile MAE was at most 0.049285 and their worst horizon-one quantile MAE was
at most 0.080178. No selected context triggered convergence, particle-split,
or warning review.

## Frozen T1 stage

The closeout created three fresh, unprotected fixtures and a 54-row plan:

- three selected M1 profiles;
- tail levels 0.05 and 0.95;
- three fresh DGP replicates;
- three reservoir seed offsets; and
- zero protected rows.

The fixture seeds are disjoint from M1. T1 remains frozen and unlaunched until
its own implementation, tests, source guard, capacity audit, and production
sentinel pass.

## Runtime evidence

Ignored runtime root:

`/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_asymmetric_tail_r1a_v1_20261203/application/cache/joint_qdesn_asymmetric_tail_r1a_v1_20261203/scenarios/asymmetric_laplace_tail`

| Artifact | SHA-256 |
| --- | --- |
| `m1_decision.csv` | `e2875f06a17bfc0ba7fac31148ef61c5899a9217e889e2596a98c41f3f375a16` |
| `m1_selected.csv` | `0b1b759fee693acd3552c29e2b3fa5921e6537f350226561c267ecf91125b729` |
| `m1_selected_initializer_registry.csv` | `b962aa4fcabdb87296639c53bf07e643ec43131fe6aeed72d8942343434a722a` |
| `m1_final_manifest.csv` | `6be836f67e01c3133d9efebf58451b456fdb369fdb8eddf9b3501bbab0ac246b` |
| `m1_final_manifest_verification.csv` | `9014a471f4bd41d1ca1dd309be8847aeb9be426fe1c35cfcaacf7bc41ce28cb9` |
| `t1_worker_plan.csv` | `9de63ff3a6c65dd7e4f15edc1f624bf1eb3ed0d156e3b718c64bee6e8aaa2597` |
| `t1_fixture_manifest.csv` | `1f5bb8ab92cb3a3fdcf445bada5619ce479dfb22e2f3cbf791245f614bafee45` |
| `frozen_execution_contract.csv` | `2abe4cd7b4292468507982fb8e620c056934eba4fc4d904ec91f0d6e2d9851d7` |

The final manifest verifies 12 of 12 entries. All 216 worker manifests exist,
covering 1,296 artifact rows. The M1 worker directory occupies approximately
19 MiB and the fresh T1 fixtures approximately 600 KiB.

## Verification completed

- production-aware M1 preflight under pinned R 4.6.0: pass;
- M1 exact additive source guard: 35 checks, pass;
- final-manifest verification: 12/12 pass;
- worker-manifest inventory: 216/216 manifests and 1,296 rows; and
- launcher exit status: zero.

## Next action

Implement and test T1 against the frozen 54-row plan, run one production
sentinel, and only then launch the complete tail qualification. Do not reopen
M1, use protected final rows, update article assets, or integrate an
intermediate asymmetric-tail result.
