# Nonlinear M1 median-AL closeout

## Scope and identity

This closeout records median-AL scale calibration for
`nonlinear_reservoir_friendly`. It does not open protected evaluation rows, fit
tail models, run final VB or MCMC, modify article assets, or authorize
integration.

- Scientific source branch: `work/joint-qdesn-nonlinear-r1a-v1-20261207`
- Scientific source HEAD: `1694af33d5da5179d3108a919927550a96be7a91`
- M1 control branch: `work/joint-qdesn-nonlinear-m1-v1-20261208`
- Execution commit: `a79ac01baa6576663a2f722c8861c1e2768626de`
- M1 source-manifest SHA-256:
  `c49cb8e27ba8a2e4c5573e756a48172782de948c9da1e6cc917291bf1b16b856`
- Frozen M1 plan SHA-256:
  `6e05d48064e0e75c00f127bd5aa88d0f15ad5aa1c185170b380825e32b5d55db`
- Final manifest SHA-256:
  `af2b7d3a3f1398705e173d43d5b03307cb614fb4eb0bba8ce7fa3524a2199c42`

The production-root preflight exposed and corrected one draft wiring defect
before launch: M1 now verifies the Nonlinear R3 oracle bank through
`app_joint_nonlinear_r3_verify_oracles()`, rather than an undefined generic
Gaussian helper name. A focused regression assertion and the real
production-root preflight cover this dependency.

## Execution result

The production sentinel passed and its artifact manifest re-verified before the
full launch. The full campaign used 12 distinct physical cores after three
stable capacity observations, leaving 13 physical cores free. All numerical
libraries used one thread. The launch had 174 GiB free on `/data` and 431 GiB
available memory.

| Gate | Result |
| --- | ---: |
| M1 workers | 216 / 216 complete |
| Failed or contract-disqualified workers | 0 |
| Fit-capable profiles | 24 |
| Selection-supported profiles | 6 |
| Selected profiles | 3 |
| Protected rows opened | 0 |
| Article updates | 0 |

All 216 worker artifact manifests and every entry in the 12-row final manifest
were independently recomputed and matched by size and SHA-256. Every retained
worker is tied to scientific HEAD `1694af33...`, control HEAD `a79ac01b...`, the
frozen M1 plan, and complete posterior-target and effective-control identities.

## Scientific result

The three fit-capable profiles retained for tail qualification are:

| Rank | Architecture | Profile | Normal RHS `tau0` | AL `tau0` | Multiplier | Expected median score | Fit MAE | H1 MAE | Recursive MAE |
| ---: | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | `nonlinear_reservoir_friendly__aoa_v1_8015` | `m1_rank01_scale05` | `1e-8` | `1e-8` | 1 | 0.672223 | 0.143079 | 0.168729 | 0.083868 |
| 2 | `nonlinear_reservoir_friendly__aoa_v1_5699` | `m1_rank02_scale05` | `1e-20` | `1e-20` | 1 | 0.673577 | 0.196240 | 0.223860 | 0.097274 |
| 3 | `nonlinear_reservoir_friendly__aoa_v1_0773` | `m1_rank03_scale07` | `0.01` | `0.1` | 10 | 0.677224 | 0.060763 | 0.057080 | 0.127609 |

The first two profiles retain their matched scale-one AL references. The third
uses multiplier 10 and improves its matched mean score in seven of nine contexts
and all three reservoir-seed means. Differences remain small enough that T1
must retain all three profiles rather than promote one prematurely.

## Frozen T1 continuation

- M1 decision SHA-256:
  `7e3173c08f5d52e243cc53baf3b5ded482831956ba47541c7d65292c0cfc8840`
- M1 selection SHA-256:
  `1f1e38cc8ce43c4226c9c2ba1c1645305cef796e534aed388ad9afb4af790112`
- Initializer registry SHA-256:
  `39c30da62332a6e320ce7a208935a45f7bb47983a6c89b98efb09626e44089ab`
- T1 worker-plan SHA-256:
  `efbfadd09df0bc8d9cb98ff46587a29f894e6442aabfe9355dad8d381ecce17a`
- Fresh T1 fixture-manifest SHA-256:
  `b2024d5975c9e65b9c57a8cc56239182d395429c121bac7bcdb1a8a873d985f6`
- T1 workers: 54; oracle workers: 3; levels: 0.05 and 0.95.

T1 must run on a separate continuation branch, use the recursive median-AL
posterior-predictive feedback path, and remain protected-row-free. No
intermediate integration is authorized.
