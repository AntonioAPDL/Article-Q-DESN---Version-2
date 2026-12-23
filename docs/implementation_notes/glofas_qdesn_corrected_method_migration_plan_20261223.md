# GloFAS Q-DESN corrected-method migration plan

Date: 2026-12-23

## Decision

Qualify the accepted GloFAS authority against the corrected independent and
joint Q-DESN methodology without changing its statistical target. Do not run a
blanket refit. The accepted authority remains immutable unless a focused check
demonstrates a target-changing or numerically material defect in an executed
route.

The qualification is source- and contract-based. It is not a new model search,
a protected-window comparison, a forecast recalibration exercise, or an
article promotion.

## Pinned evidence

| Surface | Pinned identity |
|---|---|
| Application handoff | SHA256 `800a4555469d29af9bf7885e8e5e57cbbfd3829df0cf517fa7c799bbaefa1bd6` |
| Article authority | `ce54c280153723f97a2ad46dce33cedefbd8a505` |
| Search III Parts 1-3 | `e2a3be97853b1af9c8cb269a3e065336ca5590f3` |
| Accepted Part 4 source | `60daab261d52eec0ae24060babe186d618303e2b` |
| Final scientific acceptance | `499e5ff3652246df5ef11f157ac299c2970f9e87` |
| Rejected November target | `fa6a4e33c6d352d65cf99dd3e59b66a1b4c498a6` |
| Current authority | `tables/glofas_hybrid_current_authority.json` |

## Findings that govern implementation

1. Executed Search III and accepted Part 4 sources already use the
   regularized-horseshoe global conditional shape `(d + 1) / 2` for every
   audited shrinkage block. This correction does not justify refitting.
2. The corrected exAL sigma-gamma transition is an MCMC correction. Accepted
   GloFAS quantile fits are structured CAVI/VB, so the current authority is not
   invalidated by that MCMC issue.
3. Part 4 is a coupled two-source latent-path model. The static univariate
   research fitter is not a drop-in replacement. Numerical safeguards can be
   adapted, but priors, likelihood, forecast operator and calibration policy
   cannot be silently imported.
4. The accepted Part 4 Gaussian path bank is a declared prior-defining object,
   not merely an initializer. Its hash remains fixed. Dependency fits transfer
   starting moments only; fixed prior hyperparameters and target state remain
   unchanged.
5. The ongoing V98 research campaign is not a released application library.
   Its unfinished scores and calibration inventory cannot gate or replace the
   accepted GloFAS authority.
6. Bias correction and estimator UQ require multiple issue-time-valid GloFAS
   origins. The current single protected issue cannot support those additions.

## Minimal implementation

### Contract and source qualification

Add a read-only application module that verifies the handoff and authority
hashes, reads exact Git blobs used by Search III and Part 4, confirms corrected
RHS shapes and the future corrected MCMC scale transition, binds the accepted
design/path-prior/member-weight/truth-exclusion contracts, and emits a
component-level reuse/refit decision.

### Target and initialization separation

Define a canonical target fingerprint containing only statistical quantities:
likelihood, quantile grid, prior hyperparameters, design identity, path-prior
identity, member weights, future-Y treatment and reporting action. Initial
values, iteration counters, convergence state and schedules are excluded.
Tests must show that different initializers have the same target hash and a
prior change has a different target hash.

### Randomness registry

Create deterministic namespaces for reservoir construction, fit randomness,
normal-driver paths, future MCMC chains and future bootstrap work. Preserve the
single shared 500-path Normal-RHS driver bank across quantile readouts; this is
deliberate model coupling, not a seed collision. Do not reissue accepted
results merely to rename seeds.

### Focused regression set

Run only tests that cover the questioned surface: function-level RHS reference
calibration, RHS global shape, structured exAL inference/dispatch, precision
repair with no-repair parity, GloFAS unit-member mathematics/policy/engine
guards, the article-authority mutation guard, and the new migration contract.
The migration contract reads exact accepted Git blobs and therefore replaces
the historical Part 4 integration-state guard. That older guard is designed to
accept exactly its original eight-path merge delta and correctly rejects later
composed branches, so it is not a valid test of the current accepted authority.
Likewise, the RHS calibration assertions are run without the unrelated article
appendix checks that share their legacy test file. The full repository suite
and full model campaigns have poor marginal value for this qualification.

### Decision rule

The controller may terminate with exactly one scientific action:

- `REUSE_ACCEPTED_GLOFAS_AUTHORITY_NO_PRODUCTION_REFIT` when every check passes;
- `SELECTIVE_REFIT_REQUIRED` only when a failed check maps to an executed route;
- `MIGRATION_UNRESOLVED` for missing provenance or ambiguous target identity.

No model fit, scoring run, calibration, UQ, forecast replacement or article
promotion is authorized by this controller.

## Selective refit closure if a real defect is found

| Defect class | Minimum action |
|---|---|
| Scoring only | Rescore immutable actions on the same mask |
| Forecast operator only | Reissue from sufficient retained fits and histories |
| Independent VB solver defect | Refit affected levels, descendants, joint descendant and forecasts |
| Joint-only VB defect | Refit affected joint family and forecasts only |
| Part 4 coupled update defect | Refit affected Part 4 family only; preserve Search III |
| Prior, likelihood, weighting or path-law change | New experimental target; never overwrite authority |
| MCMC-only defect | Fresh affected chains; no action on current VB authority |

Normal screening and reservoir selection remain frozen unless a demonstrated
defect changed the evidence used to select them.

## Execution and resource policy

Run focused checks in at most four one-thread workers. Muscat has 64 logical
CPUs and an unrelated eight-worker research campaign; four qualification
workers are conservative and sufficient. Each worker pins BLAS/OpenMP to one.
The tmux controller records per-test logs and hashes, aggregates only after all
checks finish, and exits instead of occupying the server artificially.

The run is restart-safe: completed terminal evidence is immutable and is not
overwritten. A failure stops before model computation.

## Deferred work

- Reassess research methods only after V98 is formally released and scored.
- Add prospective bias correction only after a multi-origin,
  availability-timestamped replay archive exists.
- Treat block-bootstrap UQ as a separately versioned estimator.
- Keep the rejected November target and recursive quantile-mixture alternative
  as adverse or experimental evidence, never silent authority replacements.

## Acceptance

Qualification is complete when focused tests, source/authority checks, target
invariance and RNG checks pass and the machine-readable decision is
`REUSE_ACCEPTED_GLOFAS_AUTHORITY_NO_PRODUCTION_REFIT`.

