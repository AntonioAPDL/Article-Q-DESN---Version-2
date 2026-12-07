# Gaussian-mixture T1 qualification closeout

## Scope and identity

This closeout records operator-aligned lower- and upper-tail AL qualification
for `gaussian_mixture_bridge`. It does not open protected evaluation rows,
fit final VB or MCMC models, modify article assets, or authorize integration.

- Scientific source branch:
  `work/joint-qdesn-gaussian-mixture-r1a-v1-20261206`
- Scientific source HEAD:
  `dac5ac0bf680847d8f548e857fafdd4e8a4d84c6`
- T1 control branch:
  `work/joint-qdesn-gaussian-mixture-t1-v1-20261207`
- Execution commit:
  `14cf263d0a63f119eb9794a3f68f5c6e284f1d8e`
- Frozen T1 plan SHA-256:
  `4c8b01767f73b964936b5ad76102403cb5a2abb5f5c62b5e0e634727d8596084`
- Final manifest SHA-256:
  `cf25a771dbf653c600e76b9fb0a81b79596e3d306db2bd186c187f5edc60feb5`

## Execution result

The three origin-marginal oracle banks passed before fitting. The production
sentinel passed, followed by all 54 T1 workers under pinned R 4.6.0 with one
numerical thread per reviewed physical core. RNNC and PriceFM were not paused
or modified.

| Gate | Result |
| --- | ---: |
| Oracle workers | 3 / 3 complete |
| T1 workers | 54 / 54 complete |
| Failed or contract-disqualified workers | 0 |
| Paired profile contexts | 27 |
| Fit-capable profiles | 3 |
| Selected profiles | 2 |
| Hard functional failures | 0 |
| Raw crossing pairs | 0 |
| Contract crossing pairs | 0 |
| Convergence review contexts | 0 |
| Particle review contexts | 0 |
| Protected rows opened | 0 |

Every production artifact carries control HEAD
`14cf263d0a63f119eb9794a3f68f5c6e284f1d8e`, module SHA-256
`413cf46146f718541e887d33b2cdecb760abc2f41a6efdbc14a2c8d20cdee474`,
the frozen scientific HEAD, and verified fixture, plan, and oracle identities.

## Scientific result

All profiles use the same one-layer, 48-state architecture with one response
lag. T1 therefore pins shrinkage-profile identity separately from architecture
identity.

| Rank | Profile | AL `tau0` | Expected three-level score | Lower fit MAE | Median fit MAE | Upper fit MAE |
| ---: | --- | ---: | ---: | ---: | ---: | ---: |
| 1 | `m1_rank02_scale05` | 100000 | 0.38569403 | 0.09526810 | 0.02393738 | 0.10868129 |
| 2 | `m1_rank02_scale01` | 100 | 0.38569968 | 0.09526810 | 0.02393738 | 0.10868129 |
| 3 | `m1_rank02_scale02` | 1000 | 0.38569973 | 0.09526810 | 0.02393738 | 0.10868129 |

The score differences are descriptive and extremely small. The first two
profiles pass every predeclared fit, horizon-one, identity, crossing, and
functional gate and therefore advance to matched S1 confirmation. T1 does not
claim that either is superior to the historical authority.

## Frozen continuation

- T1 decision SHA-256:
  `79e86c26540334db4f13215c66797e9929d38c7d55f4a9bf961c59fa7992a7ca`
- T1 selection SHA-256:
  `2740255a8f6602f0cc581d8c91f4c783d2726764469c7cdb91db46c8137c7c33`
- S1 challenger-plan SHA-256:
  `40ea0f4afa55e2e54bb7f52532e22607244365ee57b0625d8f58ced721e4817b`
- S1 fixture-manifest SHA-256:
  `76c629ed7eb394873a786eb938c880116c5e5cf024f077db01a3dce3acb567b5`
- S1 challenger workers: 10, plus five matched authority workers.

The next authorized action is a separate S1 lane comparing both challengers
with the operator-normalized Gaussian-mixture authority on the same five
fresh fixtures. No intermediate integration or article update is authorized.
