# JOINT Regime-Shift Final MCMC and Score Plan

Date: 2026-12-02

Status: implementation and background execution lane

Scenario: `regime_shift` only

## Objective

Complete the frozen selected regime-shift model packet without reopening model
selection. Reuse the eight scientifically compatible D2 MCMC workers, compute
only the four absent AL chains, build a fresh high-precision recursive DGP
oracle, and score the four selected models under VB and MCMC with the common
posterior-predictive-mixture operator.

This lane is deliberately narrower than scenario promotion. The frozen
all-scenario contract defines promotion as selected arm C versus normalized arm
B under the same operator. A compatible four-model arm-B posterior packet does
not currently exist. Therefore this lane closes at
`SELECTED_MODEL_FINAL_SCORE_COMPLETE_BASELINE_NORMALIZATION_PENDING`; it does
not update the article or declare a scenario winner.

## Audited Starting State

| Item | Audited state | Consequence |
|---|---:|---|
| Final VB packet | 17/17 components; four model cells | Reuse without refit |
| D2 MCMC workers | 8/8 complete | Reuse exact frozen artifacts |
| Final MCMC plan | 12 workers | Compute only workers 2, 3, 5, and 6 |
| D2 exAL chains | 6/6 exact M0 | No exAL rerun |
| D2 AL controls | 2/2 corrected unbounded scale | Add chains 2 and 3 per AL model |
| Protected evaluation scores | 0 | Evaluation remains untouched until this lane |
| Internal S1 validation | Complete | Supports preliminary forecast plots only |
| Arm-B operator-normalized baseline | Incomplete | Blocks promotion, not selected-model scoring |

The D2 closeout was
`D2_FUNCTIONAL_PASS_SCALAR_REVIEW_FULL_PLAN_READY`. Quantile-grid functionals
were stable. Scalar gamma/sigma diagnostics remain review evidence rather than
a hard failure when predictive functionals are stable and outputs are finite.

## Frozen Scientific Contract

- Development sample: 1,300 rows.
- Final rolling evaluation: 990 rows.
- Quantiles: 0.05, 0.10, 0.25, 0.50, 0.75, 0.90, 0.95.
- Trapezoidal score weights: 0.025, 0.100, 0.200, 0.250, 0.200, 0.100, 0.025.
- Models: independent AL, joint AL, independent exAL, and joint exAL.
- Inference: VB and three-chain MCMC.
- exAL MCMC: exact `M0_v_collapsed_support_logit`.
- AL scale: corrected direct inverse-gamma update on `(0, Inf)`.
- Forecast operator: posterior predictive mixture.
- Tail completion: exponential tail with slope-cap multiplier 10.
- Posterior allocation: 126 coefficient draws and 16 recursive response paths
  per draw, giving 2,016 particles per cell.
- Independent models: frozen product-posterior coupling.
- Primary score: origin-marginal DGP-integrated finite-grid aCRPS.
- Oracle: eight independently seeded shards with 4,096 paths each.
- Dense-grid fitting, retuning, article editing, and automatic promotion are
  outside scope.

All source commits, scientific files, implementation modules, and plans are
bound by SHA-256 in
`application/config/joint_qdesn_regime_final_mcmc_score_v1.csv`.

## Why This Is the Minimum Correct Continuation

1. The D2 workers were generated from the same frozen model plan, target,
   sampler controls, data, and source commit as the intended final chains.
   Recomputing them would add cost without changing the estimand.
2. Only AL chains 2 and 3 are absent for the independent and joint AL cells.
   The six exAL chains are already exact M0 and must not be rerun because an AL
   completion is needed.
3. The final test target is a recursive multi-horizon distribution. A
   one-step conditional quantile comparison is not a substitute. The
   posterior-predictive-mixture operator propagates one common generated
   response path into the shared reservoir input while preserving coefficient
   uncertainty.
4. A DGP-integrated oracle avoids conditioning the primary comparison on one
   realized evaluation sequence. Realized aCRPS and oracle-quantile errors stay
   visible as secondary diagnostics.
5. Selected-model scores alone cannot satisfy the frozen arm-C-versus-arm-B
   promotion rule. Deferring that contrast is stricter and more reproducible
   than reconstructing a baseline after seeing protected scores.

## Execution Stages

### 1. Preflight and Source Seal

Require:

- Muscat host and pinned R 4.6.0;
- exact frozen scientific and D2 branches, commits, clean states, and upstream
  synchronization;
- clean and synchronized continuation branch;
- verified source and artifact hashes;
- distinct reviewed physical cores, single-threaded BLAS, at least eight
  reserved physical cores, 100 GiB free on `/data`, and 128 GiB available RAM;
- ignored, new runtime and plot destinations.

Any mismatch fails closed before an evaluation row is read or a worker starts.

### 2. Preliminary Visual Audit

Produce one diagnostic PDF from already completed evidence:

- early, middle, and late 120-row training windows for all seven true and
  estimated quantiles under each of the four VB models;
- corresponding D2 MCMC fit summaries, explicitly labeling the one-chain AL
  controls and three-chain exAL summaries;
- three representative internal-validation fixtures, each showing recursive
  30-step forecasts at origins 1, 5, and 10 for the selected and historical
  specifications against the appropriate origin-marginal truth.

The PDF must state that the final 990-row test has not yet been scored. It is a
diagnostic artifact, not promotion evidence.

### 3. Localize and Freeze

Copy the fixture, full and fit-only designs, selected specification, VB packet,
MCMC plan, and eight reusable D2 workers into a new ignored runtime. Verify
every copied manifest. Freeze separate plans for:

- four remaining AL chains;
- eight oracle shards;
- eight score cells (four models by two inference methods).

Each plan receives its own SHA-256 receipt.

### 4. Parallel Computation

Launch the four AL MCMC workers and eight DGP oracle shards through one bounded
physical-core queue. Every numerical process receives one physical core,
single-threaded BLAS, CPU affinity, and reduced scheduling priority.

MCMC hard gates:

- exact frozen chain budget and seeds;
- finite retained draws;
- target and sampler identity compatible within each model;
- distinct initialization identities across chains;
- corrected unbounded AL update;
- exact M0 for exAL;
- zero contract crossings;
- no protected rows loaded during fitting;
- beta updated every sweep.

Functional R-hat/ESS and scalar mixing are reported. They trigger review, not
automatic deletion or favorable draw selection.

Oracle gates:

- eight complete finite shards;
- exact forecast-map identity;
- split-half relative difference at most 0.003;
- horizon-one empirical/analytic relative difference at most 0.01.

### 5. Predictive-Mixture Score Packet

After both finalizers pass, run all eight score cells. For each cell retain:

- posterior score draws and mean, median, and 95% interval;
- canonical-action DGP-integrated and realized aCRPS;
- oracle-quantile MAE/RMSE;
- fit MAE/RMSE draws and intervals;
- raw and contract crossings;
- recursive forecast paths and posterior quantile actions;
- state saturation and tail-cap diagnostics;
- score and forecast-functional convergence diagnostics for MCMC.

Report joint-minus-independent contrasts and descriptive minima. Overlapping
marginal intervals are not a formal equivalence test.

### 6. Closeout Boundary

The successful terminal status is:

`SELECTED_MODEL_FINAL_SCORE_COMPLETE_BASELINE_NORMALIZATION_PENDING`

It means the selected four-model packet is complete. It does not authorize:

- replacing the current scenario authority;
- claiming selected-versus-baseline superiority;
- modifying article tables, figures, prose, or Overleaf;
- launching a dense quantile grid;
- retuning after inspecting final test scores.

The next scientific gate is a separately frozen arm-B baseline-normalization
decision. That work must either identify compatible pre-existing posterior
evidence or predeclare a minimal baseline refit before using the selected packet
for promotion.

## Reproducibility Outputs

The ignored runtime records:

- source binding and tracked hash audit;
- immutable worker plans and receipts;
- reused-worker registry;
- capacity receipt and orchestration logs;
- per-worker manifests and DONE/FAILED markers;
- MCMC target, sampler, initialization, and functional audits;
- oracle bank and convergence diagnostics;
- score summaries, contrasts, paths, draws, decisions, and final manifests.

The tracked branch contains only implementation, contract, tests, scripts, and
this plan. Runtime objects and the diagnostic atlas remain ignored.

## Verification Record Before Launch

The following focused suites pass under pinned R 4.6.0:

- regime final VB;
- regime exAL diagnostic and exact-M0 sentinel;
- recursive predictive mixture;
- protected predictive-mixture scoring;
- recursive DGP oracle;
- stronger-window scoring;
- this final MCMC/score continuation, including production source hashes.

A disposable production-source preparation also verifies the eight localized
worker manifests byte for byte and freezes only MCMC worker IDs 2, 3, 5, and 6
for computation.

Several historical source-guard tests currently reject the accumulated
scientific delta on the frozen D2 parent itself, before this continuation is
added. They retain old exact-delta assumptions from intermediate branches.
This lane does not weaken or rewrite those historical guards. Any later
integration must reconcile them as a separate, scoped composition update while
preserving their original manifests and mutation checks.
