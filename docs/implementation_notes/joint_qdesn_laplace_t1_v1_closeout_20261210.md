# Laplace Bridge T1 tail-qualification closeout

## Scope and identity

This closeout records lower- and upper-tail AL qualification for
`laplace_bridge`. It does not open protected evaluation rows, run S1, fit final
VB or MCMC, modify article assets, or authorize integration.

- Scientific source branch: `work/joint-qdesn-laplace-r1a-v1-20261209`
- Scientific source HEAD: `613b0c0bccbc60878a2f15863ca6e34ae240bb85`
- T1 control branch: `work/joint-qdesn-laplace-t1-v1-20261210`
- Execution commit: `4c388a7b849e977111fe9da4151a5fee50978e31`
- T1 source-manifest SHA-256:
  `d03c46e2521c6773def7bfebdfd31ae3c81a90f2a2a9b247a31d56d18576636f`
- Frozen T1 worker-plan SHA-256:
  `4f4be86d6bf1bef94dcf1353d438da9bdbf238118893a7ad186c2b7b53ad2ae3`
- Final manifest SHA-256:
  `3f9dc7ea8a3619d509a57e1887f80e6cc13a5c4641c746f36d76451aee98bd53`

The focused test passed 20 checks, and the production-root variant passed 22
checks. The exact additive source guard passed 36 checks and three mutation
rejections. Frozen R3, RHS-frontier, and M1 tests and their source guards also
passed in their own worktrees before execution.

## Execution result

Three origin-marginal oracle workers completed and were independently verified
before the production sentinel. The sentinel passed and was bound to the
execution commit, module hash, and worker artifact manifest. The full launch
used 12 distinct physical cores and left 16 physical cores unclaimed. All
numerical libraries used one thread. At full launch, `/data` had 167 GiB free
and 455 GiB memory was available.

| Gate | Result |
| --- | ---: |
| Oracle workers | 3 / 3 complete |
| T1 workers | 54 / 54 complete |
| Failed or contract-disqualified workers | 0 |
| Paired contexts | 27 |
| Fit-capable profiles | 1 |
| Selected profiles | 1 |
| Raw / contract crossing pairs | 0 / 0 |
| Convergence / particle review contexts | 0 / 0 |
| Protected rows opened | 0 |
| Article updates | 0 |

All 54 worker artifact manifests were independently recomputed: 432 artifacts
matched by size and SHA-256. Every entry in the 10-row final manifest also
matched independently. The oracle bank independently verified 30 worker
artifacts, four closeout entries, and all three registry objects.

## Scientific result

T1 selected `m1_rank01_scale05`, based on architecture
`laplace_bridge__aoa_local1_v1_0577`. It uses four reservoir layers with widths
`12;12;12;12`, three response lags, normal-RHS and AL `tau0 = 0.01`, and fixed
slab scale `zeta2 = 0.1`. The three-level DGP-expected score averaged
`0.3338979786` across all nine fresh contexts.

| Quantity | Mean | Worst |
| --- | ---: | ---: |
| Lower-tail training MAE | 0.089791 | 0.136576 |
| Median training MAE | 0.027453 | 0.039635 |
| Upper-tail training MAE | 0.129909 | 0.188458 |
| Lower-tail horizon-one MAE | 0.119839 | 0.321790 |
| Median horizon-one MAE | 0.032612 | 0.051426 |
| Upper-tail horizon-one MAE | 0.152955 | 0.214213 |

The other two M1 profiles failed the predeclared fit-competence frontier and do
not advance. This is a qualification result, not post-hoc score selection.

## Frozen S1 continuation

- T1 decision SHA-256:
  `61e6d709b0c18ebc46a93519953325ffe84060f33a94b9c0321ff74892017f9a`
- T1 selection SHA-256:
  `3e8dd8ae84a244c12284a1e81cb520accc60cf499b7e670bbe112aa3f2c2939a`
- S1 challenger-plan SHA-256:
  `ea0f22a46b1c753b13f948c7689b1edcc32addfdf4883497bfd8363fdffad1a9`
- S1 fixture-manifest SHA-256:
  `96ff16e50d4d2634bc20356f497ef52f7d54191f676d332bdc5164dc4777a1e1`
- S1 challenger workers: 5, one per fresh unprotected fixture.

S1 must add its separately matched normalization baseline, run on a separate
continuation branch, and remain protected-row-free. No intermediate integration
is authorized.
