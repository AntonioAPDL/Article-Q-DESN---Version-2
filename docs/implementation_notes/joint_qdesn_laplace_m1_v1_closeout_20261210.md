# JOINT Laplace Bridge M1 Median-AL Closeout

Date: 2026-12-10

Status: `M1_COMPLETE_T1_FROZEN_NOT_LAUNCHED`

## Scope And Identity

This closeout records median-AL scale calibration for `laplace_bridge`. It did
not open protected evaluation rows, fit tail models, run final VB or MCMC,
modify article assets, or authorize integration.

- Scientific source branch: `work/joint-qdesn-laplace-r1a-v1-20261209`
- Scientific source HEAD: `613b0c0bccbc60878a2f15863ca6e34ae240bb85`
- M1 control branch: `work/joint-qdesn-laplace-m1-v1-20261210`
- Execution commit: `167d7b7c2b99f1ef4f5bfb51c69884f0b6c2f6be`
- M1 source-manifest SHA-256:
  `a7d746bced600bcc8b537b176653fc844d720fe0dcbc1789e7480c898d4a05ef`
- Frozen M1 plan SHA-256:
  `d1d0ed4093bfe10f3a8c531bceaaf87458ff0478ac4f6b4c08340195c4af493a`
- Final manifest SHA-256:
  `a0dfbca7e0175a75ed265efe1f9e50b6519526c22f19fc3bb70a3cd302a3334e`

## Execution Result

The production sentinel passed on physical core 16 and its six-artifact
manifest re-verified before the full launch. The full campaign used 12
distinct physical cores (`16-27`), left 16 physical cores unassigned, and
limited every numerical library to one thread. The full-launch receipt records
168 GiB free on `/data` and 456 GiB available memory.

| Gate | Result |
|---|---:|
| M1 workers | 216 / 216 complete |
| Failed or contract-disqualified workers | 0 |
| Fit-capable profiles | 24 |
| Selection-supported profiles | 5 |
| Selected profiles | 3 |
| Protected rows opened | 0 |
| Article updates | 0 |

Independent verification recomputed and matched every entry in the 12-row
final manifest, all 216 worker artifact manifests, and all 1,296 worker
artifacts by size and SHA-256. Every worker is tied to scientific HEAD
`613b0c0b...`, control HEAD `167d7b7c...`, the frozen M1 plan, and complete
posterior-target and effective-control identities.

## Scientific Result

The three fit-capable profiles retained for fresh-fixture tail qualification
are:

| Rank | Architecture | Profile | Normal RHS `tau0` | AL `tau0` | Multiplier | Expected median score | Fit MAE | H1 MAE | Recursive MAE |
|---:|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 | `laplace_bridge__aoa_local1_v1_0175` | `m1_rank02_scale05` | `1e-8` | `1e-8` | 1 | 0.510912423 | 0.044648273 | 0.046924397 | 0.065435889 |
| 2 | `laplace_bridge__aoa_local1_v1_0577` | `m1_rank01_scale05` | 0.01 | 0.01 | 1 | 0.510927540 | 0.037967245 | 0.043094931 | 0.064017124 |
| 3 | `laplace_bridge__aoa_v1_7979` | `m1_rank03_scale07` | `1e5` | `1e6` | 10 | 0.511367280 | 0.040189531 | 0.044577388 | 0.069261591 |

The first two profiles retain their matched scale-one AL references. The third
uses multiplier 10 and improves its matched mean score in six of nine contexts
and two of three reservoir-seed means. The first two profiles are separated by
only about `1.51e-5` in mean score, so T1 appropriately retains all three
instead of treating the development ordering as decisive.

The forecast operator is the exact finite-component AL posterior-predictive
mixture median. It uses 32 common-random-number components, propagates one
predictive response per component within each recursive horizon, and teacher
forces only between origins. The single-level median score is not labeled
aCRPS.

## Frozen T1 Continuation

- M1 decision SHA-256:
  `11f521dad8e05789368007965e019f134b0a6115e82859a3a3a842a75d4bd945`
- M1 selection SHA-256:
  `592c223562a96366284660ee1341f4a101b01827a56ff5ebb3d4b23073618071`
- Initializer registry SHA-256:
  `8bc71b2730401a13e74d2f33c643ea963a64d0fbb2063045209dc614cceb068b`
- T1 worker-plan SHA-256:
  `4f4be86d6bf1bef94dcf1353d438da9bdbf238118893a7ad186c2b7b53ad2ae3`
- Fresh T1 fixture-manifest SHA-256:
  `f562b532b3804d79ae38f0db3a843bec62ba41003f41c0d7a92b731f0ef16165`
- T1 workers: 54
- Tail levels: 0.05 and 0.95
- Fresh fixture seeds: `202691300`, `202691301`, and `202691302`
- Reservoir-seed offsets: 0, 101, and 202

T1 remains unlaunched and must run on a separate continuation branch. It must
use the recursive median-AL posterior-predictive feedback path, preserve the
pure-DESN readout, and remain protected-row-free.

## Required Continuation

Create a dedicated Laplace Bridge T1 branch descending from this closeout.
After fresh-fixture tail qualification, run the matched S1 interior-quantile
gate, all four final VB cells, and fresh compatible MCMC/score reconstruction.
AL MCMC must use the corrected positive, unbounded scale update; exAL MCMC must
use exact M0. Do not reopen architecture, normal-RHS, or median-AL screening,
and do not integrate this intermediate result. Only the eventual combined
eight-scenario closeout is eligible for final integration review.
