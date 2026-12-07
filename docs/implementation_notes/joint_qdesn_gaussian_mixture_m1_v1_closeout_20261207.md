# Gaussian-mixture M1 median-AL closeout

## Scope and identity

This closeout records median-AL scale calibration for
`gaussian_mixture_bridge`. It does not open protected evaluation rows, fit tail
models, run final VB/MCMC, modify article assets, or authorize integration.

- Scientific source branch: `work/joint-qdesn-gaussian-mixture-r1a-v1-20261206`
- Scientific source HEAD: `dac5ac0bf680847d8f548e857fafdd4e8a4d84c6`
- M1 control branch: `work/joint-qdesn-gaussian-mixture-m1-v1-20261207`
- Execution commit: `a1f7c811bcee20529f3c569547c1d0ee6de5b60f`
- Frozen M1 plan SHA-256:
  `b8ba071a9a8e4782317ea9f55b32218b645cd5f5963c44dce0acd59b6fcef725`
- Final manifest SHA-256:
  `1d0f1fbe04e9e5d8f7ab5ce44d1fc0520af9439325edb0f1a2eeb0bec72804a9`

## Execution result

The production sentinel passed before the full launch. A fresh capacity audit
found 17 free physical cores while RNNC qualification used six; M1 therefore
used 13 free cores after one newly occupied core was rejected by the launcher.
Three physical cores remained reserved and all numerical libraries used one
thread. RNNC was not paused or modified.

| Gate | Result |
| --- | ---: |
| M1 workers | 216 / 216 complete |
| Failed or contract-disqualified workers | 0 |
| Fit-capable profiles | 24 |
| Selection-supported profiles | 7 |
| Selected profiles | 3 |
| Protected rows opened | 0 |
| Article updates | 0 |

Every worker carries scientific HEAD
`dac5ac0bf680847d8f548e857fafdd4e8a4d84c6`, control HEAD
`a1f7c811bcee20529f3c569547c1d0ee6de5b60f`, complete posterior-target and
effective-control identities, the frozen plan hash, and verified fixture and
oracle identities.

## Scientific result

All selected profiles use `gaussian_mixture_bridge__aoa_v1_0452`: one layer,
48 retained states, one response lag, normal RHS `tau0=100000`, and fixed
`zeta2=0.01`. M1 retained three AL scales:

| Rank | Profile | AL `tau0` | Multiplier | Fit MAE | H1 MAE | Recursive MAE | Expected median score |
| ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | `m1_rank02_scale01` | 100 | 0.001 | 0.023087 | 0.023739 | 0.054190 | 0.604896 |
| 2 | `m1_rank02_scale02` | 1,000 | 0.01 | 0.023087 | 0.024043 | 0.054253 | 0.604910 |
| 3 | `m1_rank02_scale05` | 100,000 | 1 | 0.023087 | 0.023945 | 0.054486 | 0.604929 |

The two smaller scales improve the matched mean score in six or seven of nine
contexts and in two of three reservoir-seed means. Differences are small, so
T1 must retain all three rather than promote a single scale prematurely.

## Frozen T1 continuation

- M1 decision SHA-256:
  `eb10cfe90c92f4e08c6a7ced4983a1dda145d2aed29a9dbfd9b9755c37bba26b`
- M1 selection SHA-256:
  `4ecfae201734997893fa82915d37aa85bdff3d9ba720280e96adfc5bcfb321a6`
- Initializer registry SHA-256:
  `91120bc028cbb83772c7bd663bc603e782ef7bb90eeeb559d4d7913e887237e4`
- T1 worker-plan SHA-256:
  `4c8b01767f73b964936b5ad76102403cb5a2abb5f5c62b5e0e634727d8596084`
- Fresh T1 fixture-manifest SHA-256:
  `3332fde098947a26d33158156a1cd6e1f95cc1e6383715a512a2de2bd9479dc6`
- T1 workers: 54; oracle workers: 3; levels: 0.05 and 0.95.

T1 must be implemented on a separate continuation branch, use the recursive
median AL posterior-predictive feedback path, and remain protected-row-free.
No intermediate integration is authorized.
