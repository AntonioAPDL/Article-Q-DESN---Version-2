# JOINT Normal Bridge normal-RHS frontier V1 plan

Date: 2026-12-10

Status: implementation and unprotected execution plan

Scenario: `normal_bridge`

## Objective

Select a fit-capable normal-RHS VB architecture and prior profile for the
Normal Bridge scenario without opening the protected evaluation rows. The
selected profiles will initialize a separately implemented median-AL stage;
this lane does not fit quantile models, MCMC models, article results, or
protected forecasts.

## Frozen Inputs

The controller descends from the completed Normal Bridge R3 closeout commit
`68ba6d6d5abc4efc96a0a59823c60aa03c27ae9d`. Scientific scoring is executed
only from the clean and synchronized worktree at commit
`e70124a1da864fa547e75fdcbf5efcdf5e15bfc3` on branch
`work/joint-qdesn-normal-r1a-v1-20261210`.

The following R3 artifacts are immutable inputs:

| Artifact | SHA-256 |
| --- | --- |
| `r3_final_manifest.csv` | `c9ada23628f5b3cca68d5ec5a2e340c06a253bc1fbedc345045d8dca172e608a` |
| `r3_aggregate.csv` | `6eefd43dd7060f1495768ff122309ac3a1e8fa9313946a40d14998013663f25e` |
| `r3_worker_plan.csv` | `1782b6d6655a6102525d4c883678a8dddf9fb4f856cc5b10641fe37a36ea0454` |
| `r2_oracle_final_manifest.csv` | `a894e13af00781578e8e0a722e117e8b8d77325a4791e6ab2afa925897e1c1dc` |

R3 provides exactly 25 fit-capable architectures and their observed design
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

- All 25 R3 fit-capable architectures.
- 12 `tau0` values: `1e-20`, `1e-15`, `1e-10`, `1e-8`, `1e-6`, `1e-4`,
  `1e-2`, `1`, `100`, `1000`, `10000`, and `100000`.
- Three fixtures at the canonical reservoir seed.
- `25 x 12 x 3 = 900` workers.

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
preferred launch uses up to 12 free physical cores when that still preserves the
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
separate Normal Bridge M1 median-AL lane from the frozen 216-row plan. Only
the eventual all-stage, all-model scenario closeout should be integrated.

## Implementation qualification

The production binder reads the verified R3 terminal artifacts and freezes
exactly 25 architectures, 12 global scales, three canonical-seed fixtures, and
900 F1 workers. Its real production preflight passes without protected-row
access. The focused test passes 16 checks, and the exact-additive source guard
passes 35 checks with three mutation rejections. The exact ten-path application
source manifest has SHA-256
`7753af6fb6aad0ef7059ed7b402c84ad37ec41f5e05f3b65330a896c23ad4bc7`.

Before launch, predecessor regressions must pass in their frozen branches, all
new R files must parse, the launcher must pass `bash -n`, the branch must be
committed and synchronized, and the live capacity gate must preserve at least
eight unassigned physical cores.
