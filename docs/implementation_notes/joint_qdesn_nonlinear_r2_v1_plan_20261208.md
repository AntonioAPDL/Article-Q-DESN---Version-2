# JOINT nonlinear full-origin R2 confirmation plan

## Decision

Proceed to one full-origin R2 confirmation only after the running
`nonlinear_reservoir_friendly` local-expansion lane closes successfully and
freezes its exact R2 plan. Do not repeat architecture expansion, inspect the
protected final-evaluation window, or begin downstream quantile fitting in this
lane.

The completed R1A/R1B screen contains 8,192 architectures and 24,576 matched
candidate-fixture evaluations. It found 2,603 fit-capable candidates and 1,522
baseline-improving candidates, but 28 of the top 32 eligible architectures
touched a declared search boundary. The one authorized 1,024-candidate local
expansion therefore resolves the boundary question. R2 resolves the separate
question of internal-origin stability by scoring the frozen frontier at all ten
internal rolling origins rather than the broad-screen subset 1, 5, and 10.

This ordering is deliberate. Reopening hyperparameter search would increase
selection multiplicity after the predeclared local expansion, while advancing
directly to quantile models would condition the remainder of the workflow on a
three-origin ranking. Full-origin confirmation is the narrowest defensible next
step.

## Frozen authority

| Item | Frozen value |
| --- | --- |
| Scenario | `nonlinear_reservoir_friendly` |
| Scientific branch | `work/joint-qdesn-nonlinear-r1a-v1-20261207` |
| Scientific HEAD | `1694af33d5da5179d3108a919927550a96be7a91` |
| Control branch | `work/joint-qdesn-nonlinear-r2-v1-20261208` |
| Control parent | `f4d3faee6ce07492e65ca1f96a78c3dc2e0aa075` |
| Local final manifest | `9bf361d7592aa2ab14ffe16720c8320bd2b2bccb3c9df8571f590bd49c13bf2b` |
| Local final decision | `5cd993cb4065a1fada54cb8b9f8276fa0cc02b4a38b1c1bb302e44c0af67497f` |
| R2 worker plan | `936c5f1f2ff2ccd487a16652e2433c4283b8ad0b25e22799b1d86761ad31f25c` |
| R2 candidates | 1,024 |
| Selector fixtures | 3 |
| Internal origins | 1 through 10 |
| R2 workers | 3,072 |

The control branch descends directly from the tracked local-expansion closeout
commit. Runtime reuse is forbidden unless all source, plan, control-module,
and artifact identities match exactly.

## Scientific contract

R2 changes only the internal-origin coverage. It preserves:

- 500 washout, 1,000 internal-fit, 300 internal-calibration, and 990 protected
  final-evaluation rows;
- teacher forcing between internal rolling origins and recursive 30-step
  forecasting within each origin;
- the Gaussian posterior-predictive mixture transition operator with one
  shared generated response history per recursive path;
- the K7 finite-grid selector and matched DGP-integrated ACRPS target;
- intercept plus every reservoir layer in the readout, identity
  layer-to-readout mappings, no dimension reduction, and no raw-input bypass;
- the frozen fixtures, DGP seeds, reservoir seeds, architectures, scaling,
  sparsity, leakage, radii, lags, and state budgets in the R2 plan; and
- the nonlinear fit-first, functional, warning, joint-backend, and
  baseline-improvement rules.

The 990-row protected evaluation remains unavailable to selection. R2 is an
internal validation stage, not a test-set comparison and not an article
promotion.

## Execution design

1. Verify the completed local-expansion decision, final manifest, R2 plan,
   source identities, fixture hashes, candidate cardinalities, and protected
   path exclusions.
2. Create a separate immutable three-worker oracle bank, one worker per
   unprotected selector fixture, covering all ten internal origins. Preserve
   the existing three-origin oracle bank byte-for-byte.
3. Score all 1,024 frozen candidates on all three fixtures, producing exactly
   3,072 terminal R2 workers.
4. Keep contract-disqualified numerical outcomes in the denominator and
   prohibit favorable retries. Stop on infrastructure, provenance, schema, or
   manifest failures.
5. Reapply the unchanged nonlinear fit-first selection rules after all workers
   are terminal.
6. Freeze a 64-candidate R3 frontier containing the historical authority, the
   numerical winner, observed candidate-role representatives, up to 16
   score-ranked diversity strata, and score-ranked fill.
7. Cross each frontier candidate with all three fixtures and reservoir-seed
   offsets `0`, `101`, and `202`, creating exactly 576 frozen R3 workers.
8. Stop at `R2_COMPLETE_R3_FROZEN_NOT_LAUNCHED`.

R3 execution, RHS pruning, median/tail VB, four final VB cells, corrected AL
MCMC, exact-M0 exAL MCMC, protected evaluation, article projection, and
integration are outside this branch.

## Reproducibility

The scientific scorer runs only from its clean, synchronized frozen worktree
under R 4.6.0. The additive control branch supplies orchestration and tests but
cannot alter the scorer. Worker reuse requires exact equality of scientific
HEAD, worker-plan hash, control HEAD, control branch, and control-module hash.
Oracle reuse additionally requires the oracle-plan and oracle-artifact hashes.

Each worker writes into a temporary directory, verifies its local manifest,
writes `DONE`, and publishes atomically. The finalizer verifies every worker
identity, transition seed, forecast operator, path count, protected-row count,
and artifact manifest before ranking or freezing R3.

The nonlinear module uses scenario-specific `app_joint_nonlinear_r2_*`
symbols. It does not reuse the Gaussian R2 module's generic names, avoiding
symbol collisions when all scenario lanes are eventually integrated.

## Resource policy

Execution is Muscat-only. The launcher may use 1-12 distinct physical cores,
one numerical thread per worker at nice level 10. It must leave at least eight
physical cores outside the union of active and selected work, require at least
80 GiB free on `/data`, and require at least 128 GiB available memory. CPU
affinity is explicit and checked before both oracle and R2 stages.

RNNC, K-grid, PriceFM, article, Overleaf, and unrelated scientific lanes are
independent. They cannot be stopped, modified, or overwritten to create
capacity for R2.

## Verification gates

Before launch:

1. parse every new R entry point and shell-check the launcher;
2. pass the focused nonlinear R2 contract test;
3. pass production frozen-input preflight without executing a worker;
4. pass nonlinear R1A, R1B, and local-expansion regression tests in their
   appropriate frozen worktrees;
5. pass each predecessor source guard and the exact additive R2 guard,
   including mutation tests;
6. pass `git diff --check` and verify clean `0/0` synchronization of control
   and scientific branches; and
7. pass fresh host, CPU-affinity, physical-core reserve, disk, and memory
   audits.

After launch, monitor oracle completion, worker affinity, first finite scores,
warnings, protected-row counts, failure markers, final manifest verification,
and the explicit launcher exit receipt.

## Downstream decision tree

If R2 completes cleanly, launch only the frozen R3 reservoir-seed confirmation.
R3 must choose a seed-robust architecture under the same fit-first and
recursive-validation contract. The selected architecture can then enter the
established sequence: normal RHS pruning, nested K7 quantile VB, independent
and joint AL/exAL VB, compatible MCMC initialized from VB, and the protected
eight-cell score packet. AL uses the corrected positive-unbounded scale update;
every exAL chain uses exact M0. Mixing diagnostics are review evidence unless
score and quantile functionals or fit/forecast paths are pathological.

After nonlinear closes, continue separately through `laplace_bridge` and
`normal_bridge`. Do not integrate any scenario independently. Build one
combined 32-row packet and one final integration only after all eight scenarios
have closed under compatible contracts.

## Completion boundary

This lane is complete only when all three full-origin oracle workers and all
3,072 R2 workers are terminal, no infrastructure worker failed, final
manifests verify, the 64-candidate/576-worker R3 plan is frozen but unlaunched,
protected rows remain zero, and all frozen identities match. Until then, no
R3 launch or downstream scientific promotion is authorized.
