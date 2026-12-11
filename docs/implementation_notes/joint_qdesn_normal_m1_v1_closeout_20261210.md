# Normal Bridge M1 Median-AL Closeout

Date: 2026-12-10

Status: `M1_COMPLETE_T1_FROZEN_NOT_LAUNCHED`

## Scope And Identity

This closeout records median-AL scale calibration for `normal_bridge`. It did
not open protected evaluation rows, fit tail models, run final VB or MCMC,
modify article assets, or authorize integration.

- Scientific source branch: `work/joint-qdesn-normal-r1a-v1-20261210`
- Scientific source HEAD: `e70124a1da864fa547e75fdcbf5efcdf5e15bfc3`
- M1 control branch: `work/joint-qdesn-normal-m1-v1-20261210`
- Production control commit: `b03822022304af80cea303e454a64c5362f8a4ff`
- M1 source-manifest SHA-256:
  `03bfa304dfdc16b093eb6aed30559cba8a7d1625517517508679960bd7fad92e`
- Frozen M1 plan SHA-256:
  `435b3043769e4bf28281df5210a38ef638e6b9bbdcc66070cac756111db909ca`
- Final manifest SHA-256:
  `40a750e6547103d3c853d10262862ea935405526b3246c30002f68ce48b59682`

## Execution Result

The production sentinel passed as worker 37 and its artifact manifest was
verified before the full launch. The full campaign used six distinct physical
cores after the live admission gate rejected one stale seven-core selection;
that rejected attempt ran no worker. The successful receipt retained nine
free physical cores, 448 GiB available memory, and 162 GiB free on `/data`.

| Gate | Result |
|---|---:|
| M1 workers | 216 / 216 complete |
| Failed or contract-disqualified workers | 0 |
| Fit-capable profiles | 24 |
| Selection-supported profiles | 11 |
| Selected profiles | 3 |
| Protected rows opened | 0 |
| Article updates | 0 |

All 216 worker manifests are present, and all 12 final-manifest entries
independently verify by size and SHA-256.

## Scientific Result

All three retained profiles use architecture
`normal_bridge__aoa_local1_v1_0429`: one layer with 48 retained states, one
response lag, leakage `0.9`, spectral radius `0.8479954`, input scale
`0.0005`, normal-RHS `tau0 = 0.01`, and fixed slab `zeta2 = 0.01`.

| Rank | Quantile profile | AL `tau0` | Multiplier | Expected median score | Fit MAE | H1 MAE | Recursive MAE |
|---:|---|---:|---:|---:|---:|---:|---:|
| 1 | `m1_rank01_scale01` | `1e-5` | 0.001 | 0.5029114 | 0.0414553 | 0.0369313 | 0.0442643 |
| 2 | `m1_rank01_scale03` | `1e-3` | 0.1 | 0.5029375 | 0.0414562 | 0.0366905 | 0.0445060 |
| 3 | `m1_rank01_scale02` | `1e-4` | 0.01 | 0.5029510 | 0.0414553 | 0.0370190 | 0.0446990 |

Each challenger improves the matched scale-one reference in all three
reservoir-seed means and at least seven of nine contexts. Their score
differences are small, so all three advance to fresh-fixture tail
qualification instead of treating the development ranking as decisive.

The forecast operator is the exact finite-component AL
posterior-predictive-mixture median with 32 common-random-number components.
It propagates one predictive response per component within each recursive
horizon and teacher forces only between origins. The single-level median score
is not labeled aCRPS.

## Frozen T1 Continuation

- M1 decision SHA-256:
  `f9e4ddf2fb018062f82111d8a41320b9e7e1f6db7c00d525219cf20cbcd29424`
- M1 selection SHA-256:
  `5f07fc45b3b54950b8c4f12ddc5412de08e75ba6a98119d50c939da7a64e5cc6`
- Selected initializer registry SHA-256:
  `847de93c559ccf59f34fcd5343c0221017d6ae858649e596da561e419d39e47d`
- T1 worker-plan SHA-256:
  `cb2406e9d9d70d0c13570fd4b55c0ee561017bffc4fc85f5bae0398e142bd3a3`
- Fresh T1 fixture-manifest SHA-256:
  `4eb2b0058938ae89fcb899a3c30c608331c7adb2fd74136bbbc1b4b34030176a`
- T1 workers: 54
- Tail levels: 0.05 and 0.95
- Fresh fixture seeds: `202691500`, `202691501`, and `202691502`
- Reservoir-seed offsets: 0, 101, and 202

The executable config correctly froze `t1_fixture_seed_offset = 60000`, and
the code applies it to the scenario selector-seed base. One descriptive config
sentence predicted `202741500--202741502`; that sentence was inaccurate, but
it is not executable. The numeric contract, generated fixture manifest, and
T1 plan all agree on `202691500--202691502`. The source bytes and production
control identity are preserved rather than rewritten after execution.

## Required Continuation

Create a separate T1 branch descending from this closeout. Run the three fresh
oracle workers and the frozen 54-worker lower/upper-tail campaign. Preserve
the recursive median-AL posterior-predictive feedback path, pure-DESN readout,
and protected-row exclusion. After T1, continue through sealed S1, all four
final VB cells, and fresh compatible MCMC scoring. Final AL MCMC must use the
corrected positive unbounded scale update; final exAL MCMC must use exact M0.
