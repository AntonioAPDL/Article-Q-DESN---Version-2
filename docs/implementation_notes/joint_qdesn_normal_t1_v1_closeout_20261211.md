# Normal Bridge T1 tail-qualification closeout

## Scope and identity

This closeout records lower- and upper-tail AL qualification for
`normal_bridge`. It does not open protected evaluation rows, run S1, fit final
VB or MCMC, modify article assets, or authorize integration.

- Scientific source branch: `work/joint-qdesn-normal-r1a-v1-20261210`
- Scientific source HEAD: `e70124a1da864fa547e75fdcbf5efcdf5e15bfc3`
- T1 control branch: `work/joint-qdesn-normal-t1-v1-20261210`
- Execution commit: `9d212bda23014a78086edd17004778907169176f`
- T1 source-manifest SHA-256:
  `2cd229a8ace67c5687bb95377003ecf210b160ffaa54fec075a8f0c88138c5d0`
- Frozen T1 worker-plan SHA-256:
  `cb2406e9d9d70d0c13570fd4b55c0ee561017bffc4fc85f5bae0398e142bd3a3`
- Final manifest SHA-256:
  `b183112ba40b715c3f668c55f9ff5b62bc64a5f1a3cc377232ab5ca7f5b05509`

The focused test passed 20 checks. The exact additive source guard passed 36
checks and three mutation rejections. `git diff --check` passed. Frozen R3,
RHS-frontier, and M1 tests and their source guards passed before execution.

## Execution result

Three origin-marginal oracle workers completed and were independently verified
before the production sentinel. The sentinel passed and was bound to the
execution commit, module hash, and worker artifact manifest. The full launch
used four distinct Muscat physical cores because concurrent PriceFM work left
nine physical cores unclaimed. All numerical libraries used one thread. At
full launch, `/data` had 161 GiB free and 449 GiB memory was available.

| Gate | Result |
| --- | ---: |
| Oracle workers | 3 / 3 complete |
| T1 workers | 54 / 54 complete |
| Failed or contract-disqualified workers | 0 |
| Paired contexts | 27 |
| Fit-capable profiles | 3 |
| Selected profiles | 2 |
| Raw / contract crossing pairs | 0 / 0 |
| Convergence / particle review contexts | 0 / 0 |
| Protected rows opened | 0 |
| Article updates | 0 |

All 54 worker manifests were independently verified: 432 artifacts matched by
size and SHA-256. Every entry in the ten-row final manifest also matched. The
oracle bank verified 30 worker artifacts, its closeout entries, and all three
registry objects. There are no failed workers or temporary worker artifacts.

## Scientific result

T1 retained two profiles based on the same selected architecture,
`normal_bridge__aoa_local1_v1_0429`. The architecture has one reservoir layer,
48 retained states, one response lag, shared leakage `alpha = 0.9`, spectral
radius `rho = 0.8479954`, recurrent probability `0.0031896`, input probability
`0.0317417`, input scale `0.0005`, and normal-RHS `tau0 = 0.01`.

| Rank | Quantile profile | AL `tau0` | Three-level DGP score | Raw / contract crossings |
| ---: | --- | ---: | ---: | ---: |
| 1 | `m1_rank01_scale03` | `0.001` | 0.3180350743 | 0 / 0 |
| 2 | `m1_rank01_scale01` | `0.00001` | 0.3180367759 | 0 / 0 |

The score difference is about 0.00054 percent. Both profiles pass every frozen
fit-competence and functional gate, so T1 correctly retains both for matched
S1 confirmation instead of selecting from a numerically negligible difference.
This is an internal qualification result, not a protected forecast comparison.

## Frozen S1 continuation

- T1 decision SHA-256:
  `a87476fb1ae5c2ce688c90a8f2bb652508db30ab0b7083e5c5285b0eb3834d0c`
- T1 selection SHA-256:
  `8f2a0a08638ff5f0f057dacc2ee212a1720bf835e5bed822f061059a15c6a461`
- S1 challenger-plan SHA-256:
  `f96a327d0cc1b8208849b90fcdf70916263ac91d4872c5e4ae93dad31f946feb`
- S1 fixture-manifest SHA-256:
  `3a16bfe707aaeaa8c27c2e2f5ca8d9a8ce8e60bfd556d6db36839493babbefcc`
- S1 challenger workers: 10, two profiles by five fresh unprotected fixtures.

S1 must add five separately matched operator-normalized authority workers and
five reusable oracle workers. It must run on a separate continuation branch,
remain protected-row-free, and stop before final seven-level VB. No
intermediate integration is authorized.
