# Asymmetric-Tail Final MCMC and Score Plan

Date: 2026-12-04

## Decision

Complete the selected seven-level asymmetric-Laplace-tail candidate with one
fresh, protected MCMC and scoring packet. This lane does not reopen DESN
screening, retune priors, fit a dense quantile grid, replace article authority,
or publish anything.

The completed final-VB packet is the only initializer source. All 12 MCMC
chains are computed fresh because no historical chain has the same complete
posterior target: the nearest regime-shift implementation fixed the RHS slab
and used different shrinkage values, whereas this candidate uses a learned
slab and `tau0 = 1e6`.

## Frozen Inputs

| Input | Frozen identity |
|---|---|
| Scientific branch | `work/joint-qdesn-asymmetric-tail-r1a-v1-20261203` |
| Scientific HEAD | `4fae1006d8b67622c61853e05d085e8fb32e0165` |
| Final-VB branch | `work/joint-qdesn-asymmetric-tail-final-vb-v1-20261204` |
| Final-VB HEAD | `f8cc18eff6ada2f41358f7ae9a07229e65a24a93` |
| Final-VB closeout SHA-256 | `1c12b0c48eace058b7fa40fa79fc2e0bcd188deb70a9d47ac8704254ee869aed` |
| Design SHA-256 | `d3b24a6bc989fc6c9bd7dc9ac2c07752ca0965dbd8ecfc331dae698a371b1e5e` |
| Fixture SHA-256 | `2a8c8507bd10e2dffe9023f1726c30074aaefdfa60dcd364f292606d6c5a69c7` |
| Selected-spec SHA-256 | `fcf76192339764771722c2eb3b9e23967ed9e5048051ef00bb23d817183eeb6f` |
| VB packet SHA-256 | `95f458e61776786677b9fb9bc06f218f22b951c93b57da0ce7975360bf81b8f3` |
| MCMC plan SHA-256 | `27d08445ae4d4562e55846685a39309bd51123610c531497512dc63861761dfa` |

The launcher requires both source worktrees to be clean, pushed, synchronized,
and at these exact commits. Tracked predictive-mixture, DGP-oracle, and score
modules are independently pinned by SHA-256 in the execution contract.

## Scientific Contract

- Scenario: `asymmetric_laplace_tail` only.
- Fit window: 1,300 development observations.
- Final evaluation: 990 fixed rolling-origin rows, untouched during selection.
- Quantile grid: `0.05, 0.10, 0.25, 0.50, 0.75, 0.90, 0.95`.
- aCRPS quadrature weights: `0.025, 0.100, 0.200, 0.250, 0.200, 0.100, 0.025`.
- Models: independent AL, joint AL, independent exAL, and joint exAL Q-DESN.
- Forecast operator: posterior predictive mixture, teacher forcing between
  rolling origins and recursive propagation within each multi-step origin.
- Reported action: the frozen finite-grid quantile action after the monotone
  contract; raw crossings remain diagnostic evidence.
- Primary score: DGP-integrated finite-grid aCRPS, reported with posterior mean,
  median, 95% interval, and canonical-action score.
- Independent models: frozen product-posterior coupling per quantile.
- Joint models: native joint posterior rows.

## Posterior Target and Sampler

The selected RHS prior uses `tau0 = 1e6`. The slab variance is learned under
the inverse-gamma hyperprior with shape 2 and rate 4. Its finite VB-derived
`zeta2 = 0.294623327747991` is only an MCMC initialization. It is excluded from
the complete posterior-target hash and included in the separate initialization
hash. Therefore changing a numerical start cannot change the target or support.

AL chains use the corrected direct inverse-gamma scale conditional on positive,
unbounded support `(0, Inf)`. exAL chains use exact M0
`M0_v_collapsed_support_logit`. The complete target hash, effective sampler
control hash, and chain-specific initialization hash are recorded separately.

Each model has three chains:

| Likelihood | Iterations | Burn-in | Thin | Retained per chain |
|---|---:|---:|---:|---:|
| AL | 2,000 | 500 | 2 | 750 |
| exAL | 4,000 | 1,000 | 2 | 1,500 |

Scalar mixing is review evidence rather than an automatic hard gate. Finite
draws, compatible target and kernel identities, valid score functionals, and
nonpathological fit/forecast behavior remain mandatory.

## Execution Stages

1. Verify source commits, source hashes, manifests, final-VB decision, Git
   cleanliness, pinned R 4.6.0, disk, memory, and physical-core availability.
2. Localize immutable inputs into a new ignored runtime and create a fit-only
   design containing zero protected evaluation rows.
3. Freeze a 12-worker MCMC plan, 8-worker DGP-oracle plan, and 8-worker score
   plan with SHA-256 receipts.
4. Run 12 fresh MCMC chains and fail closed on nonfinite draws, target/kernel
   incompatibility, wrong exAL method, bounded AL scale, or contract crossings.
5. Run 8 independent oracle shards with 4,096 paths each and require the
   split-half and analytic horizon-one precision checks to pass.
6. Score four VB and four MCMC cells with 126 coefficient draws and 16 recursive
   paths per draw, for 2,016 forecast particles per cell.
7. Produce the final 8-row score summary, four joint-minus-independent
   contrasts, descriptive winners, functional diagnostics, and verified
   manifests.
8. Close with `ASYMMETRIC_TAIL_FINAL_SCORE_COMPLETE_NOT_INTEGRATED` and retain
   explicit blocks on scenario promotion and article promotion.

Total production work is 28 worker units: 12 MCMC, 8 oracle, and 8 score.

## Resource Policy

Run on Muscat only. Use at most 12 distinct physical cores, one numerical
worker per core and one BLAS thread per worker. Leave at least six physical
cores, 128 GiB of available memory, and 80 GiB of free `/data` space. The
launcher rejects occupied sibling cores and writes a capacity receipt before
production work begins. A bounded dynamic queue assigns the next worker to the
first released selected core, avoiding a batch barrier while preserving the
one-worker-per-physical-core rule. It never stops or modifies unrelated jobs.

The initial launch audits exposed an inherited batch barrier and then a
long-job ordering inefficiency immediately after workers started. Both attempts
were interrupted before any worker published a `DONE` artifact, their ignored
runtimes were removed, and no output was accepted. The frozen launcher uses a
dynamic queue and schedules all six longer exAL chains before the shorter AL
chains. These are orchestration corrections, not changes to a completed
scientific result.

## Qualification

Required checks include:

- focused target, kernel, initialization, plan, health, and production-source
  tests;
- exact-additive source guard against the frozen final-VB parent;
- AL unbounded-scale regression;
- exact-M0 exAL regression;
- recursive predictive-mixture and DGP-oracle tests;
- asymmetric-tail final-VB and S1 scientific regressions;
- R parse, Bash syntax, `git diff --check`, clean Git state, and synchronized
  upstream.

The source guard preserves the complete final-VB source manifest byte for byte
and authorizes only this lane's declared additive application files.

## Failure and Resume Rules

Workers publish atomically through temporary directories and `DONE` markers.
A failed worker writes `FAILED` and cannot be treated as complete. Frozen plans
are verified before each stage. A rerun may resume only the same worker under
the same plan and source identities; it may not alter seeds, budgets, priors,
or selection. Any target or source mismatch requires a new versioned lane.

## Boundaries

Do not modify the frozen scientific or final-VB worktrees. Do not use partial
results, retune from the protected evaluation, splice favorable rows, change
non-Laplace scenarios, edit article files, update Overleaf, merge `main`, or
start dense-grid fitting. Integration is considered only after the complete
packet is reviewed and a separate final handoff is frozen.
