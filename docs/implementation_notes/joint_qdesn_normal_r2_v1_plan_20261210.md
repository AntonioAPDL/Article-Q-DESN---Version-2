# JOINT Normal Bridge full-origin R2 confirmation plan

## Decision

Proceed with one full-origin R2 confirmation after the successful Normal
Bridge local expansion. Do not repeat architecture expansion, inspect the
protected final-evaluation window, or begin downstream quantile fitting in
this lane.

R1A, R1B, and local expansion evaluated 9,216 architectures over three
unprotected selector fixtures. The unchanged fit-first rules retain 421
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
| Scenario | `normal_bridge` |
| Scientific branch | `work/joint-qdesn-normal-r1a-v1-20261210` |
| Scientific HEAD | `e70124a1da864fa547e75fdcbf5efcdf5e15bfc3` |
| Control branch | `work/joint-qdesn-normal-r2-v1-20261210` |
| Control parent | `7310175b6b4150fceabc28e02adf5e347714147d` |
| Local final manifest | `f8555b910cce98e525abc43ce78da53a78eaebdf9cdcbe07906fb56bb3dce35c` |
| Local final decision | `c3d9a7df2283f1cc59594f593fdc9855cfba2aca4a053ea1f23bfebe470a375d` |
| R2 worker plan | `f1ab21335ff7d1896274c3234e241b6b5533261554fc4cb305f95af3878dc499` |
| R2 candidates | 421 |
| Selector fixtures | 3 |
| Internal origins | 1 through 10 |
| R2 workers | 1,263 |

The control branch descends directly from the tracked local-expansion closeout.
Runtime reuse is forbidden unless the scientific source, worker plan, control
commit, module, and artifact identities all match.

The terminal R2 worker evidence later showed that the historical authority is
finite, functionally valid, and joint-backend eligible, but does not satisfy
the unchanged full-origin fit safeguard. The corrected finalizer therefore
retains it in R3 strictly as a reporting reference. Numerical winners and
promotion candidates continue to come only from the fit-capable eligible set.
The prior three-origin local-expansion winner
`normal_bridge__aoa_local1_v1_0256` is retained under the same reference-only
rule so R3 can measure whether its failure of the full-origin fit safeguard is
stable across reservoir seeds. Neither reference consumes a promotion slot in
the eligible ranking or can become the numerical winner.
The 1,263 completed worker artifacts remain bound to executing control commit
`c28489625ac4ddcd457988ff59a01a1ac9036725` and module SHA-256
`7ec0657a9b2cb1a7d388fef6f92117f01536cf7e1a667a9c6d1f677a049af9d7`;
the analysis correction cannot relabel or recompute them.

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
- the Normal fit-first, functional, warning, joint-backend, and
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
3. Score all 421 frozen candidates on all three fixtures, producing exactly
   1,263 terminal R2 workers.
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
4. pass Normal R1A, R1B, and local-expansion regressions in their own frozen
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
1,263 R2 workers are terminal, no infrastructure worker failed, final manifests
verify, the 64-candidate/576-worker R3 plan is frozen but unlaunched, protected
rows remain zero, and every frozen identity matches.
