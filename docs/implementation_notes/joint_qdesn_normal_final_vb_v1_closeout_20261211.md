# Normal Bridge Final Seven-Level VB Closeout

## Frozen identity

- Scientific scorer: `e70124a1da864fa547e75fdcbf5efcdf5e15bfc3` on
  `work/joint-qdesn-normal-r1a-v1-20261210`.
- S1 closeout parent: `c2424bbadf395a71407ed2c0872b4653429da06a`.
- Final-VB implementation commit: `aa9fde6a` on
  `work/joint-qdesn-normal-final-vb-v1-20261211`.
- Selected model: `m1_rank01_scale03`.
- Selected architecture: `normal_bridge__aoa_local1_v1_0429`.
- Quantile grid: `0.05, 0.10, 0.25, 0.50, 0.75, 0.90, 0.95`.
- Fit/evaluation geometry: 1,300 development rows and 990 protected rows.

The final-VB lane inherited one 48-state reservoir layer, response lag 1,
normal RHS `tau0=0.01`, quantile RHS `tau0=0.001`, and fixed slab
`zeta2=0.01` without retuning. Joint cells use the frozen
`selected_fixed_slab_anchor_innovation_v1` coordinate translation.

## Completion

| Gate | Expected | Completed | Failed | Result |
| --- | ---: | ---: | ---: | --- |
| Gaussian RHS initializers | 1 | 1 | 0 | pass |
| Independent AL components | 7 | 7 | 0 | pass |
| Independent structured-exAL components | 7 | 7 | 0 | pass |
| Joint AL components | 1 | 1 | 0 | pass |
| Joint structured-exAL components | 1 | 1 | 0 | pass |
| Total VB components | 17 | 17 finite and converged | 0 | pass |
| Final model cells | 4 | 4 | 0 | pass |
| Raw crossing pairs | 0 | 0 | 0 | pass |
| Contract crossing pairs | 0 | 0 | 0 | pass |

The terminal state is `FINAL_VB_COMPLETE_MCMC_FROZEN_NOT_LAUNCHED`.
No protected evaluation score was computed and no MCMC worker was launched.

## Training fit review

| Model | Likelihood | Structure | Fit MAE | Fit RMSE | Raw crossings |
| --- | --- | --- | ---: | ---: | ---: |
| `independent_qdesn_rhs` | AL | independent | 0.04673 | 0.05912 | 0 |
| `joint_qdesn_rhs` | AL | joint | 0.04485 | 0.05627 | 0 |
| `independent_exqdesn_rhs` | exAL | independent | 0.10679 | 0.12581 | 0 |
| `joint_exqdesn_rhs` | exAL | joint | 0.10317 | 0.12441 | 0 |

The exAL cells have weaker training fit than their AL counterparts, but their
quantile functionals are finite, their optimization converged, and their paths
are coherent. The difference is retained for MCMC and protected-score review;
it does not authorize post-selection prior changes.

## Verification receipts

- VB final manifest SHA-256:
  `a634090928ad1b2e0b20d0c0500f90fa6b0f30ab4aa96f854edf6e19f29fecd1`.
- VB decision SHA-256:
  `8b8b0b7b0db592c910268f07f07ad3bd5a3601b81f088c8f919afdef0e6d912d`.
- VB worker manifest SHA-256:
  `ad68285abfb7c5fbe1fa0cc67b3939855a4001993df7eaee42b993edc90d5824`.
- Frozen MCMC plan SHA-256:
  `2005efe7b00a17483398c5a98b497661af18dec2a54e6c8157af010ab15e505e`.

Focused final-VB tests passed 21 checks. The exact additive source guard
passed 38 checks with three mutation rejections. Inherited S1, T1, M1, R3,
frontier, recursive predictive-mixture, corrected AL-kernel, and exAL-dispatch
tests all passed under pinned R 4.6.0.

## Next boundary

The next authorized action is a new continuation branch that consumes the
frozen 12-chain MCMC plan: three chains for each of the four cells. AL uses
2,000 iterations, 500 burn-in, thinning 2, and positive unbounded scale
support. exAL uses 4,000 iterations, 1,000 burn-in, thinning 2, and exact M0
`M0_v_collapsed_support_logit`. Scoring may begin only after all compatible
chains close. Article, Overleaf, main, and unrelated runtimes remain outside
this lane.
