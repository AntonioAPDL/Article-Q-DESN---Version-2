# Nonlinear Normal-RHS Frontier V1 Plan

Date: 2026-12-06

Status: implementation and unprotected execution plan

Scenario: `nonlinear_reservoir_friendly`

## Objective

Select a fit-capable normal-RHS VB architecture and prior profile for the
Nonlinear scenario without opening the protected evaluation rows. The
selected profiles will initialize a separately implemented median-AL stage;
this lane does not fit quantile models, MCMC models, article results, or
protected forecasts.

## Frozen Inputs

The controller will descend from the completed Nonlinear R3 closeout commit
`26a0afb903690d338043c507409a2d28f2d134d7`. Scientific scoring is executed
only from the clean and synchronized worktree at commit
`1694af33d5da5179d3108a919927550a96be7a91` on branch
`work/joint-qdesn-nonlinear-r1a-v1-20261207`.

The following R3 artifacts are immutable inputs:

| Artifact | SHA-256 |
| --- | --- |
| `r3_final_manifest.csv` | `ecc6a854ec88910ca5e86e13d40aee827b7687b43de9e4b9f98adefad8000aec` |
| `r3_aggregate.csv` | `67a0ed8dbd582a690b857a851b7dd0797742d19e7bde1d3339f7f511fb120a2f` |
| `r3_worker_plan.csv` | `6def47ae4b229d141bb1bd5a8d899bae79d792155c3b0240427de5146f8dbccf` |
| `r2_oracle_final_manifest.csv` | `78d488ae91dab301d581cb7990a260d79a7029b1cd12474a5d7c892da3f3df94` |

R3 will provide the exact fit-capable architecture count and observed design
range. No fit-capable architecture is discarded before normal-RHS fitting because prior
shrinkage can change the ordering learned under ridge. The complete frontier
is cheap enough to evaluate and avoids an arbitrary preselection boundary.

## Scientific Contract

All stages use the same three unprotected selector fixtures, ten internal
teacher-forced rolling origins, recursive multi-horizon forecasting within
each origin, the frozen Gaussian posterior-predictive mixture operator, and
the DGP-integrated ACRPS selection target. The response observed after a
given internal origin is not fed into that origin's recursive path. Protected
evaluation rows are never loaded.

Each architecture retains its R3 reservoir specification. The readout is the
intercept plus all retained reservoir states, with no raw input in the
readout. Normal-RHS VB uses at most 500 iterations, at least 50 iterations,
and tolerance `1e-3`. Non-convergence is review evidence; finite location and
forecast functionals, fit safeguards, and predictive performance govern
promotion.

### F1: Architecture and Global Scale

- Every R3 fit-capable architecture, with the exact count bound after closeout.
- 12 `tau0` values: `1e-20`, `1e-15`, `1e-10`, `1e-8`, `1e-6`, `1e-4`,
  `1e-2`, `1`, `100`, `1000`, `10000`, and `100000`.
- Three fixtures at the canonical reservoir seed.
- `12 x 3 x` the frozen R3 fit-capable architecture count workers.

For each architecture, only its best fit-capable scale survives. The best 12
architecture-diverse profiles advance. A profile is fit-capable only if all
required functionals are finite and its training and one-step location errors
remain within the frozen R3-relative safeguards for that same architecture.

### F2: Reservoir-Seed Robustness

- The 12 F1 profiles.
- Two additional reservoir-seed offsets, 101 and 202.
- Three fixtures per seed.
- 72 new workers, combined with canonical-seed F1 evidence.

Profiles are ranked only after all nine contexts are available. Four robust,
fit-capable architecture-scale profiles advance.

### F3: Slab Calibration

- Four F2 profiles.
- Learned slab plus fixed `zeta2` values `0.01`, `0.10`, `0.25`, `1`, `4`,
  `16`, and `64`.
- Three fixtures and three reservoir seeds.
- 288 workers.

Every fixed slab is compared with the learned slab for the same architecture,
global scale, fixture, and seed. A fixed slab is supported only when its mean
score improves, at least five of nine matched contexts favor it, and at least
two of three seed-level means favor it. The learned profile remains eligible
as the exact matched reference. The best profile for each F2 parent is found
first; the best three parent winners are frozen for M1.

### Frozen M1 Handoff

F3 writes but cannot execute a 216-row M1 plan: three RHS parents by eight AL
scale multipliers by three fixtures by three reservoir seeds. The multipliers
are `0.001`, `0.01`, `0.10`, `0.50`, `1`, `2`, `10`, and `100`. M1 requires a
new additive implementation, source guard, tests, commit, and launch review.

## Reproducibility and Failure Semantics

Worker plans are written once and SHA-256 pinned. A worker is reusable only
when its scientific commit, control commit, control branch, module hash, plan
hash, fixture hash, oracle hash, and artifact manifest all match. Worker
publication is atomic. Contract failures produce explicit disqualified rows;
execution failures produce a failed orchestration status and prevent
finalization. No favorable rows may be spliced across incompatible plans.

Each finalizer verifies the preceding closeout and can freeze only the next
stage. The launcher accepts `f1`, `f2`, or `f3`; it rejects M1. It also requires
clean, upstream-synchronized control and scientific worktrees, pinned R 4.6.0,
distinct physical CPU affinity, at least 128 GiB available memory, at least 80
GiB free on `/data`, and at least eight unallocated physical cores after the
launch.

## Resource Plan

Use at most 12 distinct physical Muscat cores and single-threaded numerical
libraries. Re-audit live ownership immediately before every stage. The
preferred launch uses 11 free physical cores when that still preserves the
eight-core reserve. F1 is expected to be the dominant stage; F2 and F3 are
small enough to run only after their predecessor has closed successfully.

## Decision Boundaries

This work does not:

- open or score protected evaluation rows;
- alter the completed R3 architecture evidence;
- run median AL, tail, joint, exAL, or MCMC models;
- modify article, bibliography, Overleaf, RNNC, K-grid, PriceFM, or GloFAS
  artifacts;
- promote intermediate results to authoritative main.

The optimal next action after a verified F3 closeout is to implement the
separate Nonlinear M1 median-AL lane from the frozen 216-row plan. Only
the eventual all-stage, all-model scenario closeout should be integrated.
