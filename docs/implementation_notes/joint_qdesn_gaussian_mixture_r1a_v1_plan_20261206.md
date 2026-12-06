# Gaussian-Mixture Bridge R1A Plan

Date: 2026-12-06

## Decision

The Student-t campaign is terminal, scientifically audited, committed, and
pushed. The next justified action is the case-specific R1A screen for
`gaussian_mixture_bridge`. This lane prepares and launches only the first
adaptive-funnel stage. It does not integrate a scenario, use protected rows
for selection, copy the Student-t winner, start dense-grid work, or modify the
article.

The implementation is an additive wrapper around the frozen generic
operator-aligned engine. Reusing that byte-pinned engine preserves the common
scientific task while allowing the Gaussian-mixture case to select its own
DESN architecture and later RHS scale.

## Completed Predecessor Gate

| Item | Required identity |
|---|---|
| Predecessor branch | `work/joint-qdesn-student-t-final-mcmc-score-v1-20261206` |
| Predecessor HEAD | `88b84a4ac0543d4bf0742d94435ae88cfb2f49b9` |
| Terminal status | `STUDENT_T_FINAL_SCORE_COMPLETE_NOT_INTEGRATED` |
| MCMC workers | 12/12 complete, 0 failed |
| Oracle workers | 8/8 complete, 0 failed |
| Score cells | 8/8 complete, 0 failed |
| Next declared scenario | `gaussian_mixture_bridge` |

The predecessor decision, three final manifests, score summary, status file,
and tracked closeout are pinned by SHA-256 in the successor contract. The
successor derives the tracked closeout from the predecessor's verified Git
root, not from assumptions about whether its ignored runtime is under
`application/cache` or `local_trackers`.

## Frozen Scientific Contract

- scenario: `gaussian_mixture_bridge`;
- DGP/article seed: `202607203`;
- selector seed base: `202631200`;
- canonical reservoir seed: `202609250`;
- 500 washout rows;
- 1,300 development rows, split into 1,000 fit and 300 internal calibration
  rows;
- 990 final evaluation rows excluded from every selection decision;
- seven quantiles: 0.05, 0.10, 0.25, 0.50, 0.75, 0.90, and 0.95;
- trapezoidal finite-grid aCRPS weights summing to 0.9;
- teacher forcing only when advancing the rolling origin;
- recursive posterior-predictive-mixture propagation within each 30-step
  origin;
- intercept plus all reservoir layers in the readout, with no raw input term;
- exact identity/no dimension reduction between reservoir layers and readout;
- 8,192 deterministic architecture candidates, with 4,096 in tranche A;
- three development-only selector fixtures;
- exact M0 exAL updates in later MCMC stages;
- corrected positive-unbounded AL scale updates in later MCMC stages;
- scalar mixing as review evidence unless score or quantile functionals are
  unstable.

The historical matched control is the frozen Gaussian-mixture authority from
`tables/joint_qdesn_pure_desn_v2_selected_backbones.csv`, corresponding to the
registry anchor sourced from `gaussian_mixture_bridge__ridge_028`. It is a
control, not an automatic winner.

## R1A Workload

R1A executes serial stages with parallel workers inside each stage:

1. Three DGP-oracle workers establish reusable expected-score banks.
2. Three matched historical-control workers normalize the comparison under
   the same operator and fixtures.
3. 12,288 tranche-A workers evaluate 4,096 architectures across the three
   selector fixtures.
4. The finalizer writes the deterministic R1A decision and any explicitly
   justified successor plan.

The launcher does not start R1B, local expansion, R2, R3, RHS, quantile VB,
MCMC, scoring, article work, or integration. Those stages remain gated on the
R1A evidence.

## Selection and Expansion Rules

Primary selection uses development-only recursive Gaussian screening scores.
Fit competence, horizon-one behavior, median and tail recovery, numerical
health, architecture diversity, and boundary concentration are retained as
qualification evidence.

Tranche B is justified only if a frozen R1 trigger fires, including inadequate
fit competence, winner instability, insufficient architecture diversity, or
top-rank concentration at a searched boundary. At most one separately frozen
local expansion is allowed. A small positive improvement is eligible later,
but only after matched confirmation; overlapping intervals neither block a
candidate nor establish equivalence.

## Qualification Gates

Before production launch, require all of the following:

1. The Gaussian branch descends exactly from the pushed Student-t closeout.
2. The generic campaign source is clean and synchronized at
   `aee8181eab15dcd7c87b8733a5af43550cebeb01`.
3. Every generic runtime, predecessor packet, and inherited-software hash
   matches the successor contract.
4. Candidate count, uniqueness, tranche balance, seed mapping, historical
   anchor, identity reductions, and pure-DESN readout checks pass.
5. The predecessor's three final manifests verify every artifact.
6. Focused tests, production-source verification, source-guard mutations,
   inherited generic regressions, R parsing, Bash syntax, and
   `git diff --check` pass under R 4.6.0.
7. The implementation branch is committed, pushed, clean, and synchronized.
8. At least nine physical cores are genuinely free on Muscat, so the campaign
   can use one or more distinct physical cores while reserving at least eight.
9. At least 80 GiB are free on `/data` and 128 GiB memory is available.

The launcher may use at most 15 distinct physical cores. Every worker has
explicit CPU affinity, niceness 10, and one BLAS thread.

## Reproducibility and Monitoring

The ignored runtime is
`application/cache/joint_qdesn_gaussian_mixture_r1a_v1_20261206`. Preparation
copies the frozen campaign inputs byte-for-byte, writes source and Git receipts,
freezes every worker plan with a SHA-256 receipt, and verifies its own
preparation manifest.

Production runs in a detached tmux session. Initial monitoring must verify the
capacity receipt, launcher process, first worker logs, finite atomic outputs,
and absence of failure markers. A detached monitor may report stage health,
but it cannot alter plans or auto-launch a downstream stage.

Broad screening retains compact metrics, warnings, timing, and manifests.
Heavy final posterior objects are not produced by R1A. No active or historical
RNNC, K-grid, PriceFM, article, main, or Overleaf work is modified.

## Stop Conditions

Stop before launch on any source drift, predecessor mismatch, dirty or
unsynchronized worktree, manifest failure, protected-row leakage, candidate
cardinality change, test failure, insufficient physical-core reserve, low disk
or memory, or an existing unverified runtime. Diagnose and version a correction
instead of silently changing scientific controls.

## After R1A

Audit the R1A decision and complete the funnel one frozen stage at a time:
R1B or one local expansion only when triggered, R2, R3, normal RHS calibration,
independent AL median calibration, symmetric tail calibration, five-context
sealed selection, four final VB cells, fresh compatible AL/exAL MCMC, DGP
oracle, and an eight-cell score packet. Do not integrate separately. The only
integration target is the eventual combined eight-scenario packet.
