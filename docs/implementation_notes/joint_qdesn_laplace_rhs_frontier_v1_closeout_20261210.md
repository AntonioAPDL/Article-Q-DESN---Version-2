# JOINT Laplace Bridge RHS Frontier V1 Closeout

Date: 2026-12-10

Status: `F3_COMPLETE_M1_FROZEN_NOT_LAUNCHED`

## Scope And Decision

The Laplace Bridge normal-RHS frontier is complete. This lane evaluated the
full fit-capable R3 architecture frontier, calibrated the global RHS scale,
qualified finalists across additional reservoir seeds, and tested matched
slab profiles. It used development fixtures only. It did not open protected
evaluation rows, fit a quantile model, run MCMC, modify article assets, or
launch M1.

| Stage | Expected | Completed | Failed | Contract-disqualified | Decision |
|---|---:|---:|---:|---:|---|
| F1 architecture-scale screen | 864 | 864 | 0 | 0 | 12 architecture-diverse profiles retained |
| F2 multiseed qualification | 72 | 72 | 0 | 0 | 4 full-context profiles retained |
| F3 matched slab calibration | 288 | 288 | 0 | 0 | 3 parent winners frozen for M1 |
| **Total** | **1,224** | **1,224** | **0** | **0** | **RHS selection complete** |

F1 found 204 fit-capable architecture-scale profiles across 17 of the 24 R3
fit-capable architectures. F2 retained eight fit-capable full-context
profiles and advanced four architecture-diverse parents. F3 found 30
fit-capable profiles and nine supported profiles. The strongest supported
winner for each of three distinct parents freezes the 216-row M1 plan.

This is an intermediate scientific closeout, not an article result or an
integration handoff.

## Frozen Identities

- Scientific branch: `work/joint-qdesn-laplace-r1a-v1-20261209`
- Scientific HEAD: `613b0c0bccbc60878a2f15863ca6e34ae240bb85`
- Control branch: `work/joint-qdesn-laplace-rhs-frontier-v1-20261210`
- Completed-worker control HEAD: `312ff38cf06486bef9ced61c0dd74eac82f49aa2`
- R3 closeout parent: `485157afa7e914a494f9adebe918aa770257b85e`
- Control-module SHA-256:
  `32bcbad26b9e292d10e14cae3347892eb4d82b137abd83b38292a5b29c55605c`
- Source-manifest SHA-256:
  `002726d1b569e038800cbfd330572c36052cc4e4675cfe8f83b9223a05725ce1`
- R3 final-manifest SHA-256:
  `6950771a1ede0b284668f6b147d0bf4cf869be2bfc7432ed106f045628abb9c8`

## Scientific Contract

- All 24 R3 fit-capable architectures entered F1; none was discarded before
  normal-RHS fitting.
- F1 screened 12 predeclared `tau0` values from `1e-20` through `1e5` on
  three selector fixtures at the canonical reservoir seed.
- F2 evaluated 12 finalists on two additional reservoir-seed offsets and
  combined those rows with their matching F1 evidence.
- F3 compared the learned slab with fixed `zeta2` values `0.01`, `0.10`,
  `0.25`, `1`, `4`, `16`, and `64` for four F2 parents.
- Every challenger used architecture-matched R3 fit and horizon-one
  safeguards.
- Teacher forcing occurred between the ten internal rolling origins; every
  30-step path within an origin was recursive.
- The normal Gaussian posterior-predictive mixture supplied recursive
  response inputs.
- The readout remained pure DESN: intercept plus all retained reservoir
  states, identity inter-layer maps, and no raw-input bypass.
- A fixed slab required positive mean improvement, at least 5/9 favorable
  matched contexts, and at least 2/3 favorable seed means.
- Convergence warnings were review evidence. Nonfinite functionals,
  incompatible provenance, protected-row access, and failed hard functional
  checks were disqualifying.

## Frozen M1 Parents

| Rank | Architecture | `D` | Widths | Lags | Normal RHS `tau0` | Slab | Mean score | Worst score | Matched delta | Favorable contexts/seeds |
|---:|---|---:|---|---:|---:|---|---:|---:|---:|---:|
| 1 | `laplace_bridge__aoa_local1_v1_0577` | 4 | `12;12;12;12` | 3 | 0.01 | fixed `0.10` | 0.358620411 | 0.368097514 | -0.000063733 | 7/9; 2/3 |
| 2 | `laplace_bridge__aoa_local1_v1_0175` | 4 | `14;20;23;23` | 2 | `1e-8` | fixed `0.01` | 0.359212929 | 0.370757766 | -0.001003046 | 9/9; 3/3 |
| 3 | `laplace_bridge__aoa_v1_7979` | 7 | `15;11;8;5;8;11;14` | 2 | `1e5` | learned | 0.360035935 | 0.370328877 | reference | reference |

The selected profiles intentionally retain architectural and prior diversity.
The primary profile has the lowest mean score, while the second profile has
the strongest matched slab gain. The learned-slab profile remains an exact
reference on a distinct seven-layer architecture. These are development-stage
selection results and are not protected performance claims.

## Fit Diagnostics

The primary profile improved its architecture-matched training-location MAE
from 0.03966995 to 0.03884757 and its mean horizon-one MAE from 0.04368869 to
0.04326189. Its mean recursive location MAE was 0.21747903. The second profile
improved training-location MAE from 0.06230749 to 0.05466264 and horizon-one
MAE from 0.08315324 to 0.05897445. The third profile improved training MAE
from 0.05594566 to 0.04561584 and horizon-one MAE from 0.05785246 to
0.05594738. All three profiles passed finite-state, fit, forecast, and
provenance gates across all required contexts.

## Frozen M1 Plan

`rhsf_m1_worker_plan.csv` contains exactly 216 unique workers:

- three frozen RHS parents;
- eight predeclared AL scale multipliers (`0.001`, `0.01`, `0.10`, `0.50`,
  `1`, `2`, `10`, and `100`);
- three selector fixtures;
- three reservoir seeds; and
- ten internal rolling origins per worker.

Its SHA-256 is
`d1d0ed4093bfe10f3a8c531bceaaf87458ff0478ac4f6b4c08340195c4af493a`.
M1 remains unlaunched and requires a separate additive implementation,
source guard, test suite, commit, and capacity-reviewed launch.

## Runtime Evidence

Ignored runtime scenario root:

`application/cache/joint_qdesn_laplace_rhs_frontier_v1_20261210/scenarios/laplace_bridge`

| Artifact | SHA-256 |
|---|---|
| `rhsf_f1_decision.csv` | `4c628ab1858ead047914050404ecce146a115949ff94e1be87cfa5a6fa7b6b4d` |
| `rhsf_f2_decision.csv` | `095f1f74b51673964ed29cdfcb403103051859ca916541a41dcdc5ffff0c097d` |
| `rhsf_f3_decision.csv` | `6067247aac003698d5a2001468c3f492eedca147b5c9eb749d1fafed4bb9ab3c` |
| `rhsf_f3_selected.csv` | `50a3500104ccb0148e10bf2149566478d65d4dac7b242d569c78c4581c863d81` |
| `rhsf_f3_parent_winners.csv` | `9a4d3a1b363821cb5e879a6563b6b9a7f5bfd615132073af3df9fb3d44129bb9` |
| `rhsf_f3_reference_contrasts.csv` | `76d1dc5afcce8e120ab344cde8e05f892d7d281b6aff1869efe1c626440c1565` |
| `rhsf_m1_worker_plan.csv` | `d1d0ed4093bfe10f3a8c531bceaaf87458ff0478ac4f6b4c08340195c4af493a` |
| `rhsf_f1_final_manifest.csv` | `fc52be0b2cebe13defdc1902baa6726550e448014fe4118fda71fbd4992b96d0` |
| `rhsf_f2_final_manifest.csv` | `807892a7d59c2bb43e57bd7c62b506a35b5fb5df459172e44036a418e1ac0786` |
| `rhsf_f3_final_manifest.csv` | `45fdadf58e1d194dc77804e4ca1595d1cb820388c84668a7888b6989e0e16c97` |

Independent verification matched all 10 F1, 10 F2, and 11 F3 terminal
manifest entries. It also matched all 864 F1 worker manifests and 3,456
worker artifacts, all 72 F2 worker manifests and 288 worker artifacts, and all
288 F3 worker manifests and 1,152 worker artifacts. No production worker
remains active.

## Required Continuation

Create a dedicated Laplace Bridge M1 branch descending from this closeout. Its
preflight must verify the frozen M1 plan and every predecessor hash before
likelihood-matched median-AL calibration. M1 may be followed only by the
fresh-fixture T1 gate, matched S1 gate, all four final VB cells, and fresh
compatible MCMC/score reconstruction. AL MCMC must use the corrected positive,
unbounded scale update; exAL MCMC must use exact M0.

Do not reopen architecture or RHS screening, alter thresholds, inspect
protected rows before the final score gate, integrate this intermediate result,
or modify article and Overleaf assets. Only the eventual combined eight-scenario
closeout is eligible for one final integration review.
