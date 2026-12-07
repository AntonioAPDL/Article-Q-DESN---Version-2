# JOINT Gaussian-mixture R2 full-origin confirmation plan

## Decision

Proceed with one ten-origin R2 confirmation of the already frozen
`gaussian_mixture_bridge` frontier. Do not reopen architecture screening,
repeat the local expansion, inspect protected evaluation rows, or launch R3 in
this lane.

R1A, R1B, and the single authorized local expansion evaluated 9,216 unique
architectures over the same three internal selector fixtures. The original
interior winner, `gaussian_mixture_bridge__aoa_v1_0523`, remained rank one at
`0.414319484132`. The best local candidate was rank two at
`0.414374592326`, only 0.013301% higher. Local candidates occupied 16 of the
combined top 32 and materially increased the density of fit-capable candidates,
but did not displace the winner. Another architecture search would therefore
add selection multiplicity without resolving a demonstrated gap.

The remaining selector question is origin stability. Prior ranking used
internal origins 1, 5, and 10. R2 evaluates the frozen 1,024-candidate frontier
over all ten internal rolling origins while keeping the protected 990-row final
evaluation closed.

## Frozen authority

| Item | Frozen value |
| --- | --- |
| Scenario | `gaussian_mixture_bridge` |
| Scientific branch | `work/joint-qdesn-gaussian-mixture-r1a-v1-20261206` |
| Scientific HEAD | `dac5ac0bf680847d8f548e857fafdd4e8a4d84c6` |
| Control parent | `75f495a5b6801b144de9eccce264e9f1d859dfa4` |
| Local final manifest | `1267593129d6bc9e97eff93f8ed31c05674e8ea29095346f581587c5ae1fc1a9` |
| Local final decision | `2f385572700cd4c72a1e6820855963ce26358734d03add33e43cdb13e6ded600` |
| R2 worker plan | `c87ec83d28811bc9733468075d8f126131b55c0fbdebb5bf33bafbf6c0e4da15` |
| R2 candidates | 1,024 |
| Selector fixtures | 3 |
| Internal origins | 1 through 10 |
| R2 workers | 3,072 |

The R2 plan contains one historical authority and 1,023 fit-capable ranked
candidates. Every candidate has exactly one row for each fixture, all fixture
hashes are frozen, and no plan path references final evaluation, Arm B, or an
article fixture.

## Scientific contract

R2 changes only the number of internal validation origins. It preserves:

- 500 washout, 1,000 internal-fit, 300 internal-calibration, and 990 protected
  final-evaluation rows;
- teacher forcing between rolling origins and recursive 30-step forecasting
  within each origin;
- the Gaussian posterior-predictive mixture transition operator with one
  shared generated response history per recursive path;
- the K7 finite-grid score and matched DGP-integrated ACRPS selector;
- intercept plus all reservoir layers in the readout, identity layer mappings,
  no state reduction, and no raw-input bypass;
- the original fit-capability, baseline-improvement, warning, functional, and
  joint-backend gates; and
- the fixed fixtures, reservoir seeds, and architecture signatures already
  recorded in the frozen plan.

The protected evaluation remains unavailable to selection. R2 is therefore a
stronger internal validation stage, not another test-set comparison.

## Execution design

1. Verify the local-expansion closeout, source identities, fixture hashes,
   worker-plan hash, cardinalities, origin contract, and protected-path
   exclusion.
2. Build a separate immutable three-worker oracle bank, one oracle per
   selector fixture, covering all ten calibration origins. The historical
   three-origin oracle bank remains unchanged.
3. Score all 1,024 candidates on all three fixtures, producing exactly 3,072
   terminal R2 workers.
4. Retain contract-disqualified numerical outcomes in the denominator and
   prohibit favorable retries. Infrastructure, identity, or manifest failures
   stop execution.
5. Reapply the frozen Gaussian-mixture fit-first rules after all workers are
   terminal.
6. Freeze a 64-candidate R3 frontier containing the historical authority, the
   numerical winner, observed role representatives, up to 16 score-ranked
   diversity strata, and score-ranked fill.
7. Cross the frontier with all three fixtures and reservoir-seed offsets
   `0;101;202`, yielding a frozen 576-worker R3 plan.
8. Stop at `R2_COMPLETE_R3_FROZEN_NOT_LAUNCHED`.

R3, RHS pruning, quantile VB, MCMC, protected evaluation, article projection,
integration, and Overleaf publication are outside this lane.

## Why this is the optimal next step

The local expansion answered the architecture-boundary question: the current
winner survived a targeted neighborhood containing many competitive models.
The unresolved risk is sensitivity to which internal origins were used for
ranking. Full ten-origin confirmation directly tests that risk without adding
new hyperparameters, new DGP replicates, new likelihoods, or protected-data
exposure.

Launching downstream quantile models now would prematurely condition them on
a three-origin ranking. Repeating architecture screening would be less
efficient and scientifically harder to defend. R2 is therefore the narrowest
stage that materially strengthens the selection evidence.

## Reproducibility and restart safety

Workers execute only from the frozen scientific worktree under pinned R 4.6.0.
Reuse requires exact equality of scientific HEAD, worker-plan hash, control
HEAD, control branch, and R2-module SHA-256. Oracle reuse additionally requires
the oracle artifact hash. Incompatible artifacts are ignored rather than
combined.

Each worker writes into a temporary directory, verifies its artifact manifest,
writes `DONE`, and atomically publishes the directory. The finalizer verifies
all worker identities, transition seeds, operator labels, path counts,
protected-row counts, and manifests before ranking.

The tracked branch is additive and contains controls, tests, documentation,
and an exact source manifest only. Runtime results remain ignored under the
frozen scientific worktree.

## Resource policy

Execution is Muscat-only. The launcher may use 1-12 distinct physical cores,
one numerical thread per worker, at nice level 10. It must retain at least
eight physical cores outside the union of active and selected work, require at
least 80 GiB free on `/data`, and require at least 128 GiB available memory.
RNNC, PriceFM, K-grid, and unrelated scientific lanes cannot be stopped or
modified to create capacity.

## Verification gates

Before launch:

1. parse every new R entry point and shell-check the launcher;
2. pass the synthetic focused R2 test;
3. pass production frozen-input preflight without running a worker;
4. pass Gaussian-mixture R1A, R1B, and local-expansion regressions in their
   appropriate frozen worktrees;
5. pass the exact additive R2 source guard and mutation checks;
6. pass `git diff --check` and verify clean, synchronized control and
   scientific branches; and
7. pass a fresh host, CPU-affinity, disk, memory, and physical-core reserve
   audit.

After launch, monitor oracle completion, R2 process affinity, first finite
scores, protected-row counts, failure markers, final manifest verification,
and the explicit launcher exit receipt.

## Completion boundary

The lane is complete only when all three oracle workers and all 3,072 R2
workers are terminal, no infrastructure worker failed, final manifests verify,
the 64-candidate/576-worker R3 plan is frozen but unlaunched, protected rows
remain zero, and source identities match the contract. No separate integration
is warranted before the complete eight-scenario workflow is ready.
