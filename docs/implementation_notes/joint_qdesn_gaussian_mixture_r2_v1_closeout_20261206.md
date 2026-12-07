# JOINT Gaussian-mixture R2 full-origin closeout

## Final state

The `gaussian_mixture_bridge` R2 full-origin confirmation completed
successfully on 2026-12-06. The final state is
`R2_COMPLETE_R3_FROZEN_NOT_LAUNCHED`.

- Frozen scientific branch:
  `work/joint-qdesn-gaussian-mixture-r1a-v1-20261206`.
- Frozen scientific commit:
  `dac5ac0bf680847d8f548e857fafdd4e8a4d84c6`.
- Control branch:
  `work/joint-qdesn-gaussian-mixture-r2-v1-20261206`.
- Executed control commit:
  `4903571b93b0e8ebf949b3baec3e8664bbbc03bf`.
- Runtime root, relative to the frozen scientific worktree:
  `application/cache/joint_qdesn_gaussian_mixture_r1a_v1_20261206/`.
- Scenario root:
  `scenarios/gaussian_mixture_bridge/` under that runtime root.

No protected final-evaluation row, article asset, Overleaf payload, RNNC
runtime, K-grid runtime, PriceFM runtime, or other scenario was opened or
changed. Runtime artifacts remain ignored in the frozen scientific worktree.

## Execution result

R2 retained the frozen 1,024-candidate frontier and evaluated every candidate
on all three internal selector fixtures and all ten internal rolling origins.
The separate full-origin oracle bank left the historical three-origin oracle
unchanged.

| Gate | Result |
| --- | ---: |
| Full-origin oracle workers | 3 / 3 complete |
| R2 candidate-fixture workers | 3,072 / 3,072 complete |
| Worker failures | 0 |
| Contract-disqualified workers | 0 |
| Finite primary scores | 3,072 / 3,072 |
| Ten-origin contracts | 3,072 / 3,072 |
| Protected rows loaded | 0 |
| Worker warnings | 0 |
| Unique candidates | 1,024 |
| Fit-capable candidates | 1,024 / 1,024 |
| Baseline-improving candidates | 846 / 1,024 |
| Fit-capable local candidates | 348 |
| Baseline-improving local candidates | 325 |
| Final-manifest entries verified | 10 / 10 |
| R3 frontier candidates frozen | 64 |
| R3 workers frozen | 576 |
| R3 launched | No |

The Muscat capacity receipt records 11 distinct physical workers on CPUs
4-14, eight reserved physical cores, 188 GiB free on `/data`, and 430 GiB
available memory at launch. Every numerical worker used one thread at nice
level 10. The detached pipeline and scenario exit receipts are both zero.

## Scientific result

The ten-origin ranking selects
`gaussian_mixture_bridge__aoa_local1_v1_0800`, a local-expansion candidate.
Its architecture has four width-4 layers, five response lags, shared leakage
`0.5`, shared spectral radius `0.15`, recurrent sparsity
`0.008962538978`, input sparsity `0.2423449889`, and input scale `0.06`.

| Candidate | R2 rank | Mean DGP-integrated ACRPS | Training MAE | Horizon-1 MAE | Recursive MAE |
| --- | ---: | ---: | ---: | ---: | ---: |
| Matched named control `aoa_v1_0001` | 744 | 0.420847909175 | 0.142381827463 | 0.185153049004 | 0.257530069645 |
| Former authority `aoa_v1_0523` | 24 | 0.413187933414 | 0.109530784096 | 0.102504874187 | 0.228321931029 |
| R2 numerical winner `aoa_local1_v1_0800` | 1 | 0.412929832819 | 0.149373878958 | 0.167941962223 | 0.228561447018 |

The R2 winner improves the matched control score by 1.881458%. It improves the
former authority by `0.000258100594`, or 0.062466%, and is favorable on all
three matched fixtures. The former authority remains an interior,
fixture-stable candidate and is retained explicitly in the R3 frontier.

The score gain is real under the frozen selector, but it is small and does not
justify immediate promotion. Relative to the former authority, the numerical
winner has 36.376% higher training MAE, 63.838% higher horizon-1 MAE, and
0.105% higher recursive-location MAE. Both candidates pass the predeclared
fit-capability and functional gates, but the weaker fit diagnostics make
reservoir-seed robustness scientifically necessary. R2 therefore identifies
a numerical challenger; it does not replace the authority or authorize
downstream quantile models.

## Frozen R3 frontier

The R3 frontier contains exactly 64 unique candidates:

- one historical authority;
- one R2 numerical winner; and
- 62 score-diversity candidates.

Each candidate is crossed with all three selector fixtures and reservoir-seed
offsets `0`, `101`, and `202`, producing exactly 576 planned workers. Every row
uses internal origins 1-10. No plan path references protected evaluation,
Arm B, or article fixtures. No `r3_workers/` directory was created.

R3 must compare the challenger and historical authority under the frozen
fit-first and recursive-validation rules. A tiny mean-score advantage cannot
override materially weaker fit diagnostics without stable seed evidence.

## Verification receipts

The following checks passed under pinned R 4.6.0 after execution:

- focused R2 contract test: 13 checks;
- production frozen-input test: 15 checks;
- exact additive source guard: 37 checks and three mutation rejections;
- launcher shell syntax;
- `git diff --check`;
- 3/3 oracle and 3,072/3,072 R2 status checks;
- all ten final-manifest entries verified by size and SHA-256; and
- explicit confirmation that R3 was frozen but not launched.

Key runtime SHA-256 receipts are:

| Artifact | SHA-256 |
| --- | --- |
| `r2_oracle_final_manifest.csv` | `1618abbeef014cf381847a9304f96c58211a151f8f84480cc3e66fa9ff2d0d30` |
| `r2_scores.csv` | `50e1e5a7389e2be616f2e609a5eb37b62bb363614d639e0c7616e8ddd217d24b` |
| `r2_aggregate.csv` | `bc96258542a7c473781d64d31f755a265121c93e3be25b83b09be74cb6b36a6c` |
| `r2_reference_contrasts.csv` | `93987b6bbd59309da53f08c9ec80cb7a1f40feb4128e8d72253eb9646c1673e2` |
| `r2_frontier.csv` | `36ee1a404ccee7dac0783d1e0b04d27111d3f882b5c6c94877645c80caceb972` |
| `r2_decision.csv` | `ad593f3a98fe8b0d64c4ec57f2a9140e680d923e19d4d3b177b1fc1bc7f12efb` |
| `r2_health.csv` | `eda60028b078a9df3826921324897cb554b7a0dad8470078988fc6b5e00f5267` |
| `r2_final_manifest.csv` | `3f8ececb92a8a6ad9c7a8ec42d0e5153a9b803ea50a832136afc73cdb370d43e` |
| `r2_final_manifest_verification.csv` | `6cda1d7804c5ecbeb7c01c4375879d63b743dbc7753e4976f7c479f55137d35a` |
| `r3_worker_plan.csv` | `cf4b0c43744b351b5f80a771c28ca16094ce321f44f0110d7837251d60b1b803` |

The frozen R2 worker-plan identity is
`c87ec83d28811bc9733468075d8f126131b55c0fbdebb5bf33bafbf6c0e4da15`.
The full-origin oracle-plan identity is
`067f2cc67d88e975beab065160231bb8e00bcfb48b182afb7fcce87eb1e25da6`.
The frozen R3 plan identity is
`cf4b0c43744b351b5f80a771c28ca16094ce321f44f0110d7837251d60b1b803`.

## Next authorized decision

Do not reopen Gaussian-mixture architecture screening, launch downstream
RHS/VB/MCMC work, inspect protected evaluation, or integrate this lane
separately. The next scientific gate is a separately implemented and reviewed
R3 reservoir-seed confirmation using the frozen 576-row plan. R3 should stop
with a selected robust architecture and an explicit downstream decision;
protected evaluation remains closed. Article projection and combined
integration remain deferred until the complete eight-scenario workflow closes.
