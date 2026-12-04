# JOINT Asymmetric-Tail RHS V1 Closeout

Date: 2026-12-04

## Scope

This closeout records the complete normal-RHS calibration for the frozen
`asymmetric_laplace_tail` R3 architecture. It does not alter the architecture,
open protected evaluation rows, fit quantile models, update article assets, or
authorize integration.

## Frozen Identity

| Item | Value |
|---|---|
| Control branch | `work/joint-qdesn-asymmetric-tail-rhs-v1-20261204` |
| Scientific branch | `work/joint-qdesn-asymmetric-tail-r1a-v1-20261203` |
| Scientific HEAD | `4fae1006d8b67622c61853e05d085e8fb32e0165` |
| Selected architecture | `asymmetric_laplace_tail__aoa_v1_1770` |
| H1 control HEAD | `ffdc4f4cce6f37bedec428cafd9c1d9ee3564680` |

## Execution Health

| Stage | Expected | Complete | Failed | Disqualified | Result |
|---|---:|---:|---:|---:|---|
| H1 global scale | 108 | 108 | 0 | 0 | complete |
| H2 slab profile | 288 | 288 | 0 | 0 | complete |

Both stages used all three selector fixtures, reservoir-seed offsets `0`,
`101`, and `202`, and internal origins `1:10`. Workers used pinned R 4.6.0,
one thread per physical core, the Gaussian posterior-predictive mixture
transition, and the DGP-integrated recursive score. No protected rows were
opened.

## H1 Result

All twelve predeclared scales were finite and fit-capable. The four advancing
profiles were the learned-slab fits at `tau0` values `100`, `1,000`, `10,000`,
and `100,000`. Their scores differed only at numerical scale; the two added
extreme-shrinkage boundary probes did not advance.

The H1 numerical minimum was:

- `tau0 = 100000`;
- mean DGP-integrated recursive score `0.373454086054421`;
- worst-context score `0.382754788429765`;
- mean training location MAE `0.150125581055446`;
- mean horizon-one location MAE `0.142053900160498`.

This is evidence that the selected reservoir is not sensitive to small normal
RHS global scales in the explored range. It is not evidence for a practically
meaningful difference among the four advancing large scales.

## H2 Result

All 32 scale/slab profiles were finite and fit-capable. The raw numerical
ranking minimum was a fixed-slab profile, but it did not satisfy the frozen
matched support rule. No fixed slab earned supported promotion. The selected
profile is therefore the learned slab at `tau0 = 100000`, with the same score
as its matched H1 result.

The three learned-slab parent profiles frozen for M1 are:

1. `h2_rank01_zeta01`, `tau0 = 100000`;
2. `h2_rank02_zeta01`, `tau0 = 10000`;
3. `h2_rank03_zeta01`, `tau0 = 1000`.

This preserves the predeclared distinction between a numerical minimum and a
supported scientific change. M1 will compare AL scale multipliers only within
each matched normal-RHS parent.

## Verified Runtime Hashes

| Artifact | SHA-256 |
|---|---|
| `h1_final_manifest.csv` | `9f7e92563701f4237d2ba212aa8ce15986b32ab5cf4185c511a2f749fd3ddd42` |
| `h1_decision.csv` | `10c002efc4217e92b34dc950c9b815fa3412e19d6fe010c0d6271a82e785800a` |
| `h2_final_manifest.csv` | `c59713ac6253b19089480bd405c5ced1f5215fbf884c3799cddce5f215a17d76` |
| `h2_decision.csv` | `d001da37dcb9c7a79a495afb1714ce13a3309a6b43e7dd9cfa8b3a101ce3a199` |
| `h2_selected.csv` | `66949f0f67ca87bbf17fdd8db92d770193be87b95d8dab2f98d605cf0363914b` |
| `h2_shortlist.csv` | `0acc0619979b7216cb173f2501b1ef963780f391bbd1058ef96a430aece5208b` |
| `m1_worker_plan.csv` | `c932e93ae376b3d69848044ca4d9607407e5fa7c9710d034b26a2b28e464226c` |
| `m1_plan.sha256` | `e3f76f55047c90da584e812c7a6bd7c9cce2e4723f4e4b5235ba99ccb7a89425` |
| `r2_oracle_final_manifest.csv` | `5e2e9c28881939b4bfc5fb8f24e2fe108932d1d7af0635cb30f5afd409999904` |

The H1 and H2 final manifests independently verified every listed artifact.

## Authorized Continuation

The only authorized next computation is the frozen 216-worker M1 median-AL
calibration:

- three matched H2 parents;
- eight AL multipliers: `0.001`, `0.01`, `0.1`, `0.5`, `1`, `2`, `10`, `100`;
- nine fixture/seed contexts;
- exact finite-mixture AL median recursion;
- matched scale-one AL fit and score reference;
- top three supported profiles retained for fresh-fixture tail qualification.

M1 must run from a separate additive branch and pass a one-worker production
sentinel before the full launch. This closeout does not authorize T1, final VB,
MCMC, protected scoring, article modification, or integration.
