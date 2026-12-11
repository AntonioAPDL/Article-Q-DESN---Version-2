# Normal Bridge RHS Frontier Closeout

Date: 2026-12-10

Status: `F3_COMPLETE_M1_FROZEN_NOT_LAUNCHED`

## Scope And Identity

This closeout records the fit-first normal-RHS architecture and prior frontier
for `normal_bridge`. It does not open protected evaluation rows, fit quantile
models, modify article assets, or authorize integration.

- Scientific source branch: `work/joint-qdesn-normal-r1a-v1-20261210`
- Scientific source HEAD: `e70124a1da864fa547e75fdcbf5efcdf5e15bfc3`
- Control branch: `work/joint-qdesn-normal-rhs-frontier-v1-20261210`
- Production control commit: `4706c96f83d835930a0088162ccdaaf813aab3c3`
- Source-manifest SHA-256:
  `7753af6fb6aad0ef7059ed7b402c84ad37ec41f5e05f3b65330a896c23ad4bc7`
- Control-module SHA-256:
  `4e5c4600b2f6384505d176f1b9dd85787496314f04ac7b1f2e471347cbf0a652`

## Execution Result

All numerical workers used pinned R 4.6.0, one numerical thread, and reviewed
physical-CPU affinity. F1 and F2 used ten physical workers. F3 used eight
physical workers after the admission gate rejected two stale CPU selections
that had become occupied by an unrelated moving process. Those rejected
launch attempts ran no scientific worker and created no partial evidence. The
successful F3 receipt retained twelve free physical cores, 452 GiB available
memory, and 162 GiB free on `/data`.

| Stage | Expected | Complete | Failed | Contract-disqualified | Result |
|---|---:|---:|---:|---:|---|
| F1 architecture by global scale | 900 | 900 | 0 | 0 | 12 finalists |
| F2 cross-seed robustness | 72 | 72 | 0 | 0 | 4 finalists |
| F3 slab calibration | 288 | 288 | 0 | 0 | 3 M1 profiles |
| **Total** | **1,260** | **1,260** | **0** | **0** | pass |

All 1,260 worker artifact manifests are present. Independent final-manifest
verification reports zero mismatches for all 31 declared F1--F3 closeout
entries. Protected rows and article updates remain zero.

## Scientific Result

The three frozen profiles entering median-AL calibration are:

| Rank | Architecture | Layers / widths | Lags | Normal RHS `tau0` | Slab `zeta2` | Mean score | Worst score |
|---:|---|---|---:|---:|---:|---:|---:|
| 1 | `normal_bridge__aoa_local1_v1_0429` | 1 / `48` | 1 | `0.01` | `0.01` fixed | 0.3381025 | 0.3385590 |
| 2 | `normal_bridge__aoa_local1_v1_0797` | 2 / `22;42` | 1 | `1e-8` | `0.01` fixed | 0.3381859 | 0.3390898 |
| 3 | `normal_bridge__aoa_v1_1660` | 1 / `16` | 2 | `1e5` | learned | 0.3383292 | 0.3394996 |

The first two fixed-slab challengers improve their matched learned-slab
references in six of nine contexts and all three reservoir-seed means. The
third profile preserves an architecture- and prior-diverse learned-slab
alternative. All three pass training-fit, horizon-one, recursive-functional,
seed-completeness, and warning gates. This is development evidence only; no
normal-RHS profile is a final quantile-model winner.

The selected models retain the pure-DESN readout contract: intercept plus all
reservoir states, no raw-input bypass, and no state reduction. Validation is
teacher-forced between origins and recursively multi-step within each origin.

## Reproducibility Receipts

| Artifact | SHA-256 |
|---|---|
| F1 final manifest | `6261e88b4d7eacb4607b84610464ac75e3663b0b16b337eef41e910fa14ecc8d` |
| F2 final manifest | `59bf88f157456f4bc1b35d38fc773a2f197be103d885bcd97db03cd7f7cbc080` |
| F3 final manifest | `d0a64c0dc785be7eebe740167a35d1085c06d22c9d959fe92176ebe4dcb98620` |
| F3 decision | `91106974c371fc73961c7886994a4afb0fad653e48e9f466eddfd344665e432e` |
| F3 selected profiles | `587bda7841d6006e614a83b54e49fd56ea74c379da533afc884f7ac9a72d4454` |
| F3 parent winners | `c8177c73bdf7abc04cfe862ba27d981d5703b2928692d738d398e58444fcb351` |
| Frozen M1 worker plan | `435b3043769e4bf28281df5210a38ef638e6b9bbdcc66070cac756111db909ca` |

The `rhsf_m1_plan.sha256` receipt contains the frozen worker-plan hash above;
the receipt file itself hashes to
`22b45e3af42addeef920c58b1bbfeacd69152f9e434ffeb91d81e22a3265a8c0`.

## Required Continuation

Create a separate M1 continuation descending from this closeout. Run exactly
the frozen 216-worker plan: three parent profiles by eight AL scale
multipliers by nine matched contexts. Preserve the same fixtures, reservoir
seed offsets, ten internal origins, posterior-predictive-mixture recursion,
and fit-first safeguards. Do not reopen architecture, normal-RHS, or slab
selection; do not open protected rows; and do not integrate this intermediate
result.

After M1, continue through fresh-fixture T1 tail qualification, sealed S1
confirmation, all four final VB cells, and fresh compatible MCMC scoring.
Final AL MCMC must use the corrected positive unbounded scale update, and
final exAL MCMC must use exact M0.
