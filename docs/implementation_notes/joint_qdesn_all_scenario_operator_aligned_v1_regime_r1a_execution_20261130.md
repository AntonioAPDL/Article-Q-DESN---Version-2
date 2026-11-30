# JOINT regime-shift R1A execution

## Purpose

This continuation implements the first scientific stage of the frozen
all-scenario operator-aligned campaign. It does not alter the candidate
registry, selector fixtures, final evaluation, article, or completed
persistent-heavy-tail packet.

Ignored revision-4 plan SHA-256:
`2850497c462e1ed8b6923e4dc35535b32c8cf6e6ce3fdb8cf7a54f1b08347680`.

## Pre-launch audit

The audit found that the historical regime-shift architecture is present as
the unique `anchor_authoritative_v2` control, but its deterministic tranche is
B. The exact control therefore was not available to the frozen tranche-A
finalizer. A three-worker internal reference plan now evaluates that unchanged
architecture on the same three selector fixtures and origins as R1A.

The historical eight-row VB/MCMC score packet uses
`recursive_mean_state`. Its fitted artifacts may later be eligible for
predictive-mixture rescoring, but the protected 990-row evaluation must not be
opened while architecture or prior selection remains active. The execution
preflight hashes the historical score and backbone sources and records this
deferral explicitly. It does not compute a protected Arm-B score.

The final pre-launch review also found that the inherited broad ridge scorer
fed the conditional predictive mean back into every future response lag. That
operator would reproduce the oversmoothing defect the campaign is intended to
avoid. R1A now uses a Gaussian posterior-predictive-mixture recursion with 16
candidate-independent common response paths and deterministic 32-node
within-component quadrature. Baseline and challenger paths use identical
transition uniforms within each fixture.

A reusable origin-marginal DGP oracle is built before candidate evaluation.
Each of the three protected-row-free selector fixtures receives eight
independent 4,096-path shards. Split-half expected-score stability and
horizon-one analytic agreement are hard gates. The broad-screen primary score
is the resulting known-DGP `origin_marginal_dgp_integrated_acrps`; realized
aCRPS is retained as secondary evidence.

## Implemented stages

- `oracle`: three hashed origin-marginal DGP banks, zero protected rows.
- `r1a_baseline`: three matched internal ridge controls, zero protected rows,
  scored with the same predictive-mixture operator and oracle as R1A.
- `r1a`: 4,096 frozen tranche-A candidates crossed with three fixtures.
- Contract-disqualified numerical candidates terminate with a manifest and
  remain in the denominator; infrastructure and provenance errors fail.
- R1A aggregation ranks by origin-marginal DGP-integrated aCRPS and records
  fit, horizon-one, recursive forecast, realized score, particle sensitivity,
  boundary, stability, runtime, warning, and eligibility fields.
- The finalizer applies the frozen tranche-B triggers and writes exactly one
  next-stage plan. It does not launch it.

## Scheduling contract

The Muscat launcher requires pinned R 4.6.0, a clean synchronized task branch,
reviewed physical CPU IDs, at least 80 GiB free under `/data`, and at least
128 GiB available memory. It permits at most 15 workers, pins one worker to one
physical core, forces all numerical libraries to one thread, and records a
capacity receipt. Four free physical cores are reserved in the reviewed launch
allocation.

## Scientific boundary

R1A is an internal architecture screen. It cannot update the article or claim
a final model winner. The protected Arm-B normalization, nested quantile VB,
exact-M0 exAL MCMC, unbounded-scale AL MCMC, and final score packet remain
downstream gates.

## Launch recovery

The first detached production invocation stopped before R1A because a completed
prerequisite stage emitted one empty pending-worker record. Bash interpreted
that record as worker zero. No prerequisite output or R1A result was changed.
The launcher now emits worker IDs only when the pending set is nonempty, and a
focused regression check protects this zero-work restart boundary. The resumed
launch reuses an artifact only when its manifest, worker-plan hash, and source
commit all match. Because the correction commit changed the source identity, the
three oracle workers, three matched-baseline workers, and one prior stress worker
are recomputed before the still-pending R1A workers. This preserves one exact
source identity across the final aggregate without reopening protected data.
