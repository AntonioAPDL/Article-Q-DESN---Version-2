# RNNC All-Scenario Fit-Frontier Continuation Closeout

## Terminal decision

The seven-scenario fixed-seed RNNC comparator continuation is complete for
review only. The frozen runtime terminal state is
`SEVEN_REMAINING_RNNC_SCENARIOS_COMPLETE_REVIEW_ONLY`. This lane does not
authorize article promotion, replacement of MQ-QDESN results, or integration
into `main`.

The campaign retained one fixed reservoir seed per scenario, used protected
evaluation rows only after selection was frozen, and did not add seed
replicates. Architecture, bandwidth, and prior calibration followed the
predeclared RNNC contract.

## Frozen identities

| Item | Value |
|---|---|
| Branch | `work/joint-rnnc-all-scenario-fit-frontier-continuation-v1-20261205` |
| Execution HEAD | `5b1660a5ffad686d248a620379819e36d082821d` |
| Frozen source branch | `work/joint-rnnc-all-scenario-rho-support-fix-v1-20261205` |
| Frozen source HEAD | `9f6255a3b667451a0a4ad64de1cb034530b9e738` |
| Runtime | `application/cache/joint_qdesn_rnnc_all_scenario_fit_frontier_continuation_v1_20261205` |
| Runtime environment | R 4.6.0, one numerical thread per worker, physical-core affinity |

## Execution health

| Scenario | Broad | Expansion | Architecture | Calibration | Qualification | Final | UQ | Total | Failed |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `persistent_heavy_tail` | 96 | 32 | 12 | 48 | 6 | 10 | 20 | 224 | 0 |
| `asymmetric_laplace_tail` | 96 | 0 | 12 | 48 | 6 | 10 | 20 | 192 | 0 |
| `student_t_location_scale` | 96 | 32 | 12 | 48 | 6 | 10 | 20 | 224 | 0 |
| `gaussian_mixture_bridge` | 96 | 0 | 12 | 48 | 6 | 10 | 20 | 192 | 0 |
| `nonlinear_reservoir_friendly` | 96 | 0 | 12 | 48 | 6 | 10 | 20 | 192 | 0 |
| `laplace_bridge` | 96 | 0 | 12 | 48 | 6 | 10 | 20 | 192 | 0 |
| `normal_bridge` | 96 | 32 | 12 | 48 | 6 | 10 | 20 | 224 | 0 |
| **Total** | **672** | **96** | **84** | **336** | **42** | **70** | **140** | **1,440** | **0** |

Every scenario is in `COMPLETE_REVIEW_ONLY`. The campaign marker
`.orchestration/COMPLETE` was sealed on 2026-12-09 at 14:29:05 Eastern time.
There are zero failed worker markers and no active RNNC process.

## Interrupted-controller reconciliation

The local tracker still contains `pipeline.exit_status.txt = 143` from an
earlier controller that was terminated while the worker-dispatch correction
was being installed. That historical receipt is not the terminal campaign
state. The corrected controller ran at execution HEAD `5b1660a5`, completed
all remaining stages, wrote all seven final status logs, finalized the
campaign packet, and sealed `.orchestration/COMPLETE`.

The runtime evidence superseding the stale launcher receipt is:

- `campaign_state.csv`, which records 7 of 7 completed scenarios;
- seven `workflow_state.csv` files, all recording `COMPLETE_REVIEW_ONLY`;
- seven final manifests, each with 15 of 15 entries verified by size and
  SHA-256;
- `remaining_scenario_rnnc_score_packet.csv`, containing seven distinct
  scenario rows and `article_promotion_authorized = FALSE` throughout;
- 1,440 `DONE` markers and zero `FAILED` markers;
- `.orchestration/COMPLETE` and a successful campaign finalization log.

No completed worker was rerun or replaced during reconciliation.

## Final comparator scores

Lower canonical DGP-integrated aCRPS is better. These values are RNNC
reference results, not promotion decisions.

| Scenario | Canonical aCRPS | Posterior mean | 95% interval |
|---|---:|---:|---:|
| `persistent_heavy_tail` | 0.535951 | 0.537150 | [0.536872, 0.537525] |
| `asymmetric_laplace_tail` | 0.372683 | 0.373987 | [0.373562, 0.374389] |
| `student_t_location_scale` | 0.405453 | 0.406263 | [0.405647, 0.406924] |
| `gaussian_mixture_bridge` | 0.420296 | 0.421005 | [0.420648, 0.421378] |
| `nonlinear_reservoir_friendly` | 0.466200 | 0.467512 | [0.466918, 0.468064] |
| `laplace_bridge` | 0.364861 | 0.366179 | [0.365719, 0.366681] |
| `normal_bridge` | 0.350595 | 0.351249 | [0.350742, 0.351612] |

All RNNC score intervals describe posterior action uncertainty under the
ported comparator. The independent reconstruction remains labeled
`independent_reconstruction_not_verified_matlab_port`; this provenance caveat
must remain visible in any comparison with MQ-QDESN.

## Verification and hashes

- Base fixed-seed focused test: pass.
- Fit-frontier continuation focused test: pass.
- Exact source guard: 18 checks, three mutation rejections, zero production
  runs.
- Final-manifest verification: seven scenarios, 105 of 105 entries verified,
  zero missing files, zero size/hash mismatches.
- Runtime: 10,223 files, approximately 9.5 GiB.

| Artifact | SHA-256 |
|---|---|
| Campaign state | `8836f094f51f69835978774dda21d502db04e6b4167887d23b663b72090fa553` |
| Seven-scenario score packet | `aea406a6672bfab45dfd831ffdac315daa1eeed04d1cfbb31b7e448315b456d6` |
| Capacity receipt | `a0f959711992097f38f702207c03ce9f2cf9f8fdf56c3e350342d8b4dd19cf04` |
| Persistent-tail final manifest | `62ca421d4b59ea9709ee53eaee3fc8256d461ff9d5d16318aa1add2b38d03afb` |
| Asymmetric-tail final manifest | `df954afe8553d29deb07df9c67e68cce4b867631001b71d232f454802aa8d4c3` |
| Student-t final manifest | `93e2b96d940be969406ea201d5f39daba109342f9df29f66da2699cff28264a2` |
| Gaussian-mixture final manifest | `a06c093eb6206d110c13ed526556b4f1b91d3edc09e6b5a0e2fc9d61365e9e58` |
| Nonlinear final manifest | `a331de571d98de2370b37c8d500457a132d63c8057573d2b50bbc13586f4c433` |
| Laplace final manifest | `99087a600ec1fc48ceee486023b3c5815b003f98a5d1178a6d8b72af7cb147a9` |
| Normal final manifest | `b6435e4b569e600de683bc4b7d2ff7c34d492da94903806783a435bcde400979` |

## Next action

Freeze this RNNC runtime as supplementary comparator evidence. It requires no
additional model runs. The primary MQ-QDESN campaign remains the gating
scientific sequence; RNNC must not delay the remaining `laplace_bridge` and
`normal_bridge` MQ-QDESN case-specific analyses or the eventual single
eight-scenario integration review.
