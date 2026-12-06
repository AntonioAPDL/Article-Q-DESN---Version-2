# Student-t JOINT Q-DESN downstream execution plan

Date: 2026-12-05

## Objective

Continue the completed `student_t_location_scale` architecture search through
case-specific RHS calibration and, only after each evidence gate closes, through
median-AL calibration, tail qualification, matched confirmation, final VB, and
fresh compatible MCMC. This scenario remains development evidence until all
eight scenarios are complete; it must not be integrated into the article on its
own.

## Frozen scientific starting point

The scientific scorer is frozen at commit
`31460efca76482ca596112e6d12a0e20d21b158f` on branch
`work/joint-qdesn-student-t-location-scale-v1-20261204`. The completed R3
campaign has 576 terminal workers, no failures, and no contract
disqualifications. Its immutable evidence is:

| Artifact | SHA-256 |
| --- | --- |
| `r3_final_manifest.csv` | `e0df6b38c08b8b03356d153c65a78c49c0bf187f1101e10782f7303885e1fb24` |
| `r3_decision.csv` | `88cd5a29abc7d039a399dc6b24181503c0e97b8ae473314c917924c8a5878db7` |
| `r3_selected_architecture.csv` | `d0e8ff3d4ffb5556ca0a5b2032f22d9777e885f45e402e6833ec4cf42064175f` |
| `r2_oracle_final_manifest.csv` | `1051288c692420051c0a2d396e43e09f61f9e1512f3e578932594ff3ee566114` |

R3 selected `student_t_location_scale__aoa_local1_v1_0601`: one reservoir
layer with width 48, one response lag, `alpha=0.9999`,
`rho=0.4391728683`, recurrent/input inclusion probabilities
`0.002660494875` and `0.01962850205`, and input scale `0.015`. The readout
contains an intercept and all reservoir states, excludes raw inputs, and applies
no state reduction. Its integrated validation score is `0.394102399962`; its
three-seed score range is `0.000063135326`. The previous R2 incumbent
`student_t_location_scale__aoa_local1_v1_0437` is retained only as sensitivity
evidence because its third seed made it ineligible.

## Scientific contract

The architecture, fixtures, origins, DGP oracle, response transformation,
reservoir seeds, and forecast operator are frozen. Model selection uses only
three unprotected selector fixtures, three predeclared reservoir-seed offsets,
and all ten internal rolling origins. Teacher forcing is used between origins;
each 30-step origin is recursively forecast with the posterior-predictive
mixture operator. Evaluation/protected rows and article results remain closed.

RHS and later likelihood hyperparameters are case-specific. No winner from the
asymmetric-tail or regime-shift scenarios is imported. A challenger may advance
for any supported positive mean improvement; there is no arbitrary practical
improvement floor. It must still retain finite state and score functionals,
respect the frozen fit-capability limits, and show repeated support rather than
a single favorable context.

Convergence warnings are review evidence, not automatic rejection. Nonfinite
functionals, pathological forecasts, target incompatibility, protected-row
access, or manifest failure are hard failures.

## Executable stages

### H1: broad normal-RHS global-scale calibration

Evaluate 12 `tau0` values:
`1e-20, 1e-15, 1e-10, 1e-8, 1e-6, 1e-4, 1e-2, 1, 100, 1000, 10000, 100000`.
Each value is evaluated in all nine fixture-seed contexts, yielding 108
workers. The four best fit-capable scales advance. The normal-RHS VB budget is
500 iterations with a 50-iteration minimum and tolerance `1e-3`.

### H2: matched slab calibration

For each of the four H1 scales, compare the learned slab with fixed
`zeta2` values `0.01, 0.10, 0.25, 1, 4, 16, 64` in the same nine contexts.
This yields 288 workers. A fixed slab is support-eligible only when its matched
mean score improves over the learned slab, at least five of nine contexts favor
it, and at least two of three seed-level means favor it. The ranking winner is
retained if no fixed slab earns repeated support. The three strongest eligible
profiles define the immutable M1 plan.

This branch can execute H1 and H2 only. H2 writes and hashes the 216-row M1
plan but cannot execute it.

### M1 through final evidence

Create a separate continuation branch after H2 closes and verifies. Evaluate
the three selected RHS profiles with AL scale multipliers
`0.001, 0.01, 0.10, 0.50, 1, 2, 10, 100` across the same nine contexts.
Then proceed sequentially through fresh-fixture tail qualification (T1), matched
authority confirmation (S1), and the four final VB cells:

- independent AL;
- joint AL;
- independent exAL;
- joint exAL.

Use nested, model-compatible VB initializers. Run fresh MCMC only after all VB
cells and compatibility checks pass. AL must use the corrected positive,
unbounded scale conditional. Every exAL chain must use exact M0. The planned
budgets are AL `2000` iterations with `500` burn-in and thinning `2`, and exAL
`4000` iterations with `1000` burn-in and thinning `2`, with three chains per
cell. Imperfect scalar mixing does not block a scientifically stable cell, but
nonfinite draws, incompatible target/kernel identities, unstable quantile or
score functionals, or pathological fit/forecast behavior do.

Finally, produce the DGP oracle and all eight score cells (VB and MCMC for the
four model cells), paired contrasts, crossing diagnostics, uncertainty
summaries, and a hash-verified scenario closeout. Promotion is model-specific:
retain a new result whenever its mean target metric improves and its fit and
functional diagnostics remain defensible. Do not force one likelihood or one
jointness decision across scenarios.

## Reproducibility and resource policy

Each stage freezes its worker plan before launch, records source and control
commit/branch identities, pins module and plan hashes in every worker, writes
atomic worker directories with per-worker manifests, and produces a verified
final manifest. Reuse requires matching scientific commit, plan hash, control
commit, control branch, and control-module hash.

Run with pinned R 4.6.0, one physical core per worker, and one BLAS thread per
worker. Use at most 15 physical workers, leave at least three physical cores
free, require at least 128 GiB available memory and 80 GiB free on `/data`, and
re-audit live capacity immediately before each launch. Active K-grid, RNNC,
PriceFM, article, and unrelated JOINT lanes are immutable neighbors.

## Decision sequence

1. Verify the frozen R3 and oracle manifests and exact source identities.
2. Run focused tests, additive-source guard, R3 regressions, and shell/R parse
   checks under pinned R 4.6.0.
3. Launch H1 only after the live capacity gate passes; verify all 108 workers.
4. Review H1 scores, fit limits, seed stability, and frozen H2 plan.
5. Launch H2 only after H1 closeout verifies; verify all 288 workers.
6. Review matched slab contrasts and the frozen M1 plan.
7. Continue in separately frozen branches, one evidence gate at a time, through
   M1, T1, S1, final VB, final MCMC, oracle scoring, and scenario closeout.
8. Retain the closed Student-t packet for the eventual combined 32-row,
   eight-scenario integration. Do not perform an intermediate article merge.

## Stop conditions

Stop before launch or advancement if a pinned hash changes, a worktree is dirty
or unsynchronized, a plan cardinality differs, protected rows are referenced,
capacity falls below the contract, a worker target/kernel identity is
incompatible, or a final manifest fails verification. A capacity stop is a
wait condition; it does not authorize reducing scientific coverage.
