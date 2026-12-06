# JOINT Student-t RHS frontier v2 closeout

Date: 2026-12-06

Status: `F3_COMPLETE_M1_FROZEN_NOT_LAUNCHED`

## Scope and decision

The corrected Student-t normal-RHS frontier is complete. It replaced the
scientifically inadequate single-architecture RHS screen with the intended
ridge-frontier-to-RHS workflow. The completed lane used only development
fixtures, preserved the frozen recursive forecast operator, and did not open
the protected evaluation rows, fit a quantile model, update article assets, or
launch M1.

The three-stage result is:

| Stage | Expected | Completed | Failed | Contract-disqualified | Decision |
|---|---:|---:|---:|---:|---|
| F1 architecture-scale screen | 720 | 720 | 0 | 0 | 12 architecture-diverse profiles retained |
| F2 multiseed confirmation | 72 | 72 | 0 | 0 | 4 full-context profiles retained |
| F3 matched slab calibration | 288 | 288 | 0 | 0 | 3 parent winners frozen for M1 |
| **Total** | **1,080** | **1,080** | **0** | **0** | **RHS selection complete** |

F1 found 176 fit-capable architecture-scale profiles across 17 of the 20
ridge-frontier architectures. F2 confirmed 10 of its 12 finalists across all
nine fixture-by-reservoir-seed contexts. F3 found 26 fit-capable profiles, five
supported profiles, and one supported winner for each of four parents. The
three strongest parent winners freeze the 216-row M1 plan.

This is an intermediate scientific closeout. It is not an article result or an
integration handoff.

## Frozen identities

- Scientific branch: `work/joint-qdesn-student-t-location-scale-v1-20261204`
- Scientific HEAD: `31460efca76482ca596112e6d12a0e20d21b158f`
- Control branch: `work/joint-qdesn-student-t-rhs-frontier-v2-20261205`
- Completed-worker control HEAD: `c36cc9c5e871bf35fa2d6fe8251f4aae4c1165e3`
- Control-module SHA-256:
  `6d4ad41b0f17329f5ac37c34772c4dd6487bfd540c698ef38137cae860524890`
- R3 source-manifest SHA-256:
  `e0df6b38c08b8b03356d153c65a78c49c0bf187f1101e10782f7303885e1fb24`

The abandoned single-architecture H1 lane remains frozen at
`b57f84d1023bc27d2a86024f63c1fa57448dc822`. Its zero-fit-capable result is a
valid negative experiment and was independently reproduced before F1 was
frozen. It was not edited, deleted, or used as a source of favorable rows.

## Scientific contract

- The normal ridge stage supplied a 20-architecture fit-capable frontier.
- F1 jointly screened architecture and 12 predeclared RHS `tau0` values on the
  canonical reservoir seed and three selector fixtures.
- F2 tested the 12 finalists on two additional, previously unused reservoir
  seeds and combined those rows with their matching F1 rows.
- F3 compared learned and seven fixed slab profiles for four F2 parents.
- Every challenger used its own architecture-matched ridge fit and horizon-one
  safeguards.
- Teacher forcing occurred between the ten internal rolling origins; each
  30-step forecast within an origin was recursive.
- The normal posterior-predictive Gaussian mixture supplied recursive response
  inputs.
- Any supported positive mean improvement could advance. Fixed-slab support
  additionally required at least 5/9 favorable contexts and 2/3 favorable seed
  means.
- Convergence warnings were review evidence. Nonfinite or provenance-incompatible
  outputs were hard failures.
- No evaluation row, article fixture, result table, or Overleaf asset entered
  selection.

## Frozen M1 parents

| Rank | Architecture | `D` | Widths | Lags | Normal RHS `tau0` | Slab | Mean score | Worst score | Matched delta | Favorable contexts/seeds |
|---:|---|---:|---|---:|---:|---|---:|---:|---:|---:|
| 1 | `student_t_location_scale__aoa_local1_v1_0741` | 4 | `22;14;14;22` | 1 | 100 | fixed `0.01` | 0.395332852 | 0.400823790 | -0.000968547 | 7/9; 3/3 |
| 2 | `student_t_location_scale__aoa_local1_v1_0543` | 2 | `24;24` | 3 | 100000 | learned | 0.395785800 | 0.401443890 | reference | reference |
| 3 | `student_t_location_scale__aoa_local1_v1_0321` | 1 | `24` | 3 | 100000 | learned | 0.396216640 | 0.404385040 | reference | reference |

The selected architectures span one, two, and four layers, retained-state
budgets from 24 to 72, and response lags one and three. This diversity is
intentional. It avoids presenting a near tie from one architecture as a precise
structural conclusion.

The fixed `zeta2 = 0.01` profile is the only selected fixed-slab replacement.
It improved its matched learned-slab reference in seven of nine contexts and
all three reservoir-seed means. The other two selected parents retain their
learned slabs. These are development-stage selection results, not protected
performance claims.

## Fit diagnostics

The leading fixed-slab profile improved its architecture-matched ridge
training-location MAE from 0.0479253 to 0.0399408 and mean horizon-one MAE from
0.0562667 to 0.0388532. Its mean recursive location MAE was 0.300850. The other
two selected parents remained inside the predeclared fit and horizon-one
safeguards. All selected profiles had finite state, fit, and forecast
functionals.

## Frozen M1 plan

`rhsf_m1_worker_plan.csv` contains exactly 216 unique workers:

- three frozen RHS parents;
- eight predeclared AL scale multipliers;
- three selector fixtures;
- three reservoir seeds; and
- ten internal rolling origins per worker.

The plan contains 24 median-AL profiles and nine matched contexts per profile.
Its SHA-256 is
`3141bb88a4f968e53db4d415f57aa9a5b5176b9957dce9403d80160e5f0a42d5`.
M1 remains unlaunched and must be implemented on a separately named
continuation branch.

## Runtime evidence

Ignored runtime scenario root:

`application/cache/joint_qdesn_student_t_rhs_frontier_v2_20261205/scenarios/student_t_location_scale`

| Artifact | SHA-256 |
|---|---|
| `rhsf_f1_decision.csv` | `9f2051aae3e5de9332773367aee7d9cf4e42e2c30f31fef634d4c2778e9d3a55` |
| `rhsf_f2_decision.csv` | `fdd9b8c1957b9eaed6d36f36fbf5927525f52b7611ea451e1783c2532dd72740` |
| `rhsf_f3_decision.csv` | `8849f8473df05f0f4fec2ac5babfc1deba07a553a8857ba3a6475cb2cda7b6fd` |
| `rhsf_f3_selected.csv` | `44acb4b1009ee41a7f81a8ce84b3f17ed06a08caa7cb99e447229b8827503c80` |
| `rhsf_f3_parent_winners.csv` | `351c58c06fd4e0030e24be58342740104207a63792f0f6696646f4a237a6c946` |
| `rhsf_f3_reference_contrasts.csv` | `bce1328bf4f592118bf5990fcc29c9c083df78055bcf2eeef0118e3933a41720` |
| `rhsf_m1_worker_plan.csv` | `3141bb88a4f968e53db4d415f57aa9a5b5176b9957dce9403d80160e5f0a42d5` |
| `rhsf_f1_final_manifest.csv` | `4a058c9643639746a8c05002f97250a4b63471911819aafce478c1d25b5c508d` |
| `rhsf_f2_final_manifest.csv` | `982e8d2f5bcd8cc0fa0568f9877cc6d61b825e60bc1b0ddf7994ce47af1ae696` |
| `rhsf_f3_final_manifest.csv` | `77dcdc9caa067c877d97d0a3866a8799584a8686e19d88abf9bb661ca4465864` |

The three final-manifest verification tables pass 10/10, 10/10, and 11/11
entries. The worker trees contain 720, 72, and 288 complete atomic worker
directories. No production worker remains active.

## Required continuation

Create a dedicated Student-t M1 branch descending from this closeout. Its
preflight must verify the frozen plan and every predecessor hash, then implement
likelihood-matched median-AL calibration with the same recursive operator. A
later exAL MCMC stage must use exact M0; AL MCMC must use the corrected positive,
unbounded scale update. M1 may be followed only by fresh-fixture T1, matched S1,
all four final VB cells, fresh compatible MCMC, and the eight-cell Student-t
score packet.

Do not reopen RHS screening, alter advancement thresholds, inspect protected
rows, integrate an intermediate Student-t result, or modify article/Overleaf
assets.
