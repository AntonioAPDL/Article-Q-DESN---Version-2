# JOINT Laplace Bridge full-origin R2 confirmation plan

## Decision

Proceed with one full-origin R2 confirmation after the successful Laplace
Bridge local expansion. Do not repeat architecture expansion, inspect the
protected final-evaluation window, or begin downstream quantile fitting in
this lane.

R1A, R1B, and local expansion evaluated 9,216 architectures over three
unprotected selector fixtures. The unchanged fit-first rules retain 412
fit-capable architectures, including the historical control. R2 resolves the
remaining internal-origin question by evaluating that complete frontier at all
ten internal rolling origins rather than only origins 1, 5, and 10.

This is the narrowest defensible next step. Reopening architecture search would
increase selection multiplicity after the single predeclared expansion, while
advancing directly to RHS or quantile fitting would condition the remainder of
the workflow on a three-origin ranking.

## Frozen authority

| Item | Frozen value |
|---|---|
| Scenario | `laplace_bridge` |
| Scientific branch | `work/joint-qdesn-laplace-r1a-v1-20261209` |
| Scientific HEAD | `613b0c0bccbc60878a2f15863ca6e34ae240bb85` |
| Control branch | `work/joint-qdesn-laplace-r2-v1-20261210` |
| Control parent | `970ebec69778b012cdeac3951c775db113110ffd` |
| Local final manifest | `542f791764d0f6f3240282a2b93a3c8aeca88e5b671116fb0a19ff647ceea1e9` |
| Local final decision | `692bd8e3bbfd3c77ee421cea80fd55f690a8b28e2835a6f48e6a41b98a999801` |
| R2 worker plan | `1a6cfbaa69c460263824b03a676136c1e5976591c25985744dbb4542113de604` |
| R2 candidates | 412 |
| Selector fixtures | 3 |
| Internal origins | 1 through 10 |
| R2 workers | 1,236 |

The control branch descends directly from the tracked local-expansion closeout.
Runtime reuse is forbidden unless the scientific source, worker plan, control
commit, module, and artifact identities all match.

## Preserved scientific contract

R2 changes only internal-origin coverage. It preserves:

- 500 washout, 1,000 internal-fit, 300 internal-calibration, and 990 protected
  final-evaluation rows;
- teacher forcing between rolling origins and recursive 30-step forecasting
  within each origin;
- the Gaussian posterior-predictive-mixture transition operator with one
  shared generated response history per recursive path;
- the K7 finite-grid selector and matched DGP-integrated aCRPS target;
- intercept plus every reservoir layer in the readout, identity inter-layer
  mappings, no dimension reduction, and no raw-input bypass;
- every frozen fixture, DGP seed, reservoir seed, architecture, scaling,
  sparsity, leakage, radius, lag, and state budget in the R2 plan; and
- the Laplace fit-first, functional, warning, joint-backend, and
  baseline-improvement rules.

The 990-row final evaluation remains unavailable to selection. R2 is internal
validation, not test-set comparison or article promotion.

## Execution design

1. Verify the completed local decision, final manifest, R2 plan, source
   identities, fixture hashes, exact cardinalities, and protected-path
   exclusions.
2. Build a separate immutable three-worker oracle bank, one worker per
   selector fixture, covering all ten internal origins. Preserve the existing
   three-origin oracle bank byte-for-byte.
3. Score all 412 frozen candidates on all three fixtures, producing exactly
   1,236 terminal R2 workers.
4. Retain contract-disqualified numerical outcomes in the denominator and
   prohibit favorable retries. Stop on infrastructure, provenance, schema, or
   manifest failures.
5. Reapply the unchanged fit-first rules after every worker is terminal.
6. Freeze a 64-candidate R3 frontier containing the historical authority, the
   numerical winner, observed role representatives, up to 16 score-ranked
   diversity strata, and score-ranked fill.
7. Cross each frontier candidate with all three fixtures and reservoir-seed
   offsets `0`, `101`, and `202`, producing exactly 576 frozen R3 workers.
8. Stop at `R2_COMPLETE_R3_FROZEN_NOT_LAUNCHED`.

R3 execution, RHS pruning, median/tail VB, four final VB cells, corrected AL
MCMC, exact-M0 exAL MCMC, protected evaluation, article projection, and
integration are outside this branch.

## Reproducibility and resources

The scorer runs only from the clean synchronized scientific worktree under R
4.6.0. The additive control branch provides orchestration and tests but cannot
alter the scorer. Every worker publishes atomically after verifying its own
manifest. Reuse additionally requires the exact control commit, branch, module
hash, plan hash, and scientific commit.

Execution is Muscat-only on 1-12 distinct physical cores with one numerical
thread per worker at nice level 10. At least eight physical cores, 80 GiB free
on `/data`, and 128 GiB available memory must remain. RNNC, K-grid, PriceFM,
GloFAS, article, Overleaf, and other scenario lanes cannot be stopped or changed
to create capacity.

## Verification gates

Before launch:

1. parse every new R entry point and shell-check the launcher;
2. pass the focused R2 contract test;
3. pass the real production-root frozen-input preflight without running a
   worker;
4. pass Laplace R1A, R1B, and local-expansion regressions in their own frozen
   worktrees;
5. pass every predecessor source guard and the exact additive R2 guard with
   mutation tests;
6. pass `git diff --check` and clean `0/0` branch synchronization; and
7. pass fresh host, affinity, core-reserve, disk, and memory checks.

After launch, monitor oracle completion, worker affinity, first finite scores,
warnings, protected-row counts, failure markers, manifest verification, and
the controller exit receipt.

## Completion boundary

This lane is complete only when all three full-origin oracle workers and all
1,236 R2 workers are terminal, no infrastructure worker failed, final manifests
verify, the 64-candidate/576-worker R3 plan is frozen but unlaunched, protected
rows remain zero, and every frozen identity matches.
