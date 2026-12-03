# JOINT Regime-Shift Nested K37 AL/VB Sensitivity Plan

Date: 2026-12-03

Status: implemented continuation lane; one-shot background execution only after all gates pass

## Decision

Use **K=37**, not an arbitrary K=40 or K=50. K37 is obtained by bisecting every
interval of the completed K19 grid. It therefore contains every K19 level and,
by construction, every original K7 level. This nesting permits exact shared-grid
comparisons without interpolation at the headline comparison points.

This is a grid-density sensitivity experiment. It is not a new model-selection
round, an article replacement, or evidence that larger K should improve forecast
accuracy. The completed K19 run was essentially tied with and slightly worse
than K7 on shared forecast metrics. K37 is justified only as a final check of
score quadrature and finite-grid model stability.

## Scientific Questions

The lane answers three separate questions:

1. **Model-grid effect on K19:** does a fitted K37 joint model change forecast
   quality when both actions are scored only at the 19 shared levels?
2. **Model-grid effect on K7:** does the fitted K37 model change the original
   seven reported quantiles?
3. **Quadrature versus refitting:** how much does the score change when the
   frozen K19 action is linearly interpolated and rescored at K37, and how much
   additional change comes from actually fitting K37?

The first comparison is primary. The second is a compatibility diagnostic. The
third prevents a quadrature change from being misreported as a model gain.

## Frozen Inputs

- Scenario: `regime_shift` only.
- Likelihood and inference: joint AL under VB only.
- Development rows: 1,300.
- Rolling evaluation rows: 990.
- Forecast operator: posterior predictive mixture.
- Posterior allocation: 126 coefficient draws and 16 recursive paths per draw.
- DGP oracle: the finalized eight shards and 32,768 paths; no new DGP simulation.
- DESN architecture, response lags, reservoir seed, input scaling, pure-reservoir
  readout, RHS scales, slab, AL scale prior, and convergence controls: unchanged.
- Source K19 branch: `work/joint-qdesn-regime-dense19-vb-al-v1-20261202` at
  `c4f29de43e2337692df7529e0bde15c383e30c3d`.
- Oracle branch: `work/joint-qdesn-regime-final-mcmc-score-v1-20261202` at
  `a5f8d76c96e88a449a689531c2e8213bcc0ebd78`.

Every source object and numerical module is bound by SHA-256 in the tracked
configuration. Both source worktrees must be clean and synchronized.

## Grid Contract

The original K7 and completed K19 grids remain unchanged. K37 contains K19 at
indices 1, 3, 5, ..., 37. Its 18 new levels are the exact interval midpoints.
Trapezoidal weights are frozen and sum to 0.90 over `[0.05, 0.95]` for all three
grids.

K37 is preferable to K40 or K50 because those sizes would generally omit some
existing levels or require irregular insertions. A nonnested grid would mix
changes in density, locations, and weights.

## Prior Interpretation

The executable model preserves the selected finite indexed-innovation prior:
`tau0=200000` and `zeta2=64` for the anchor and adjacent-index innovations.
It does not introduce an unvalidated spacing-dependent rescaling.

This preservation is reproducible but has an important interpretation: adding
index points adds innovation blocks. Therefore K37 is sensitivity of the
declared finite model, not proof of convergence to a continuous-quantile prior.
The output records this limitation in `prior_grid_audit.csv`. A future
continuous-grid prior would require a separate derivation, contract, and test
campaign; it must not be invented after viewing these results.

## Fitting Procedure

1. Reuse all 19 completed independent AL components exactly.
2. Initialize each of the 18 midpoint components by linear interpolation of the
   bracketing K19 posterior means and covariances.
3. Fit only those 18 midpoint AL components.
4. Stack all 37 components and fit one joint K37 AL/VB model.
5. Require every component and the joint fit to be finite and converged.
6. Preserve the 1,600-iteration ceiling, `1e-5` tolerance, and 10 RHS inner
   updates. No result-dependent extension or retuning is allowed.

The K37 coefficient dimension is exactly `37 * 72 = 2664`. One numerical worker
is used because the joint fit is the dominant dense linear-algebra operation.

## Forecast and Score Procedure

The frozen K19 predictive mixture is reconstructed with its original beta-draw
and propagation seeds. Reconstructed canonical and posterior metrics must match
the completed K19 packet to `1e-10` before any K37 comparison is accepted.

The K37 model then uses the same propagation uniforms. Outputs include:

- K37 projected to K19 versus fitted K19 on K19 weights;
- K37 projected to K7 versus the original K7 action on K7 weights;
- fitted K37 versus interpolated K19 on identical K37 weights;
- interpolated K19 at K37 versus fitted K19 at K19 as a quadrature diagnostic;
- canonical actions and posterior mean, median, and 95% posterior score intervals;
- paired posterior deltas using common random numbers, explicitly not formal tests;
- oracle-path MAE/RMSE, realized aCRPS, DGP-integrated aCRPS, and normalized
  crossing rates;
- state saturation, tail caps, objective behavior, warnings, and source
  reproduction receipts.

Scores on different grids are not treated as direct model comparisons. The
authoritative comparison is always made on a common score grid.

## Promotion Boundary

Automatic promotion is forbidden. K7 and K19 remain unchanged regardless of
the numerical K37 result. K37 MCMC, independent-model fitting, exAL fitting,
article editing, and Overleaf activity are outside scope.

The scientifically expected outcomes are:

- **Stable:** shared-grid differences are negligible and K37 confirms grid
  convergence. Stop increasing K.
- **Worse:** K37 degrades shared-grid performance. Retain K7/K19 and stop.
- **Unexpectedly better:** record the descriptive result, but require a new
  predeclared confirmation before any promotion or broader rollout.

No outcome authorizes selecting a favorable grid after inspecting protected
evaluation scores.

## Execution and Resource Gates

- Muscat and pinned R 4.6.0 only.
- One physical core, explicit CPU affinity, single-threaded BLAS, and `nice 10`.
- At least eight physical cores remain unallocated.
- At least 100 GiB free on `/data` and 128 GiB available RAM.
- Clean synchronized control and source branches.
- Fresh ignored runtime and orchestration directories.
- Source preflight, preparation manifest, focused tests, real-data component
  smoke, dense-backend smoke, and launcher syntax pass before launch.

The expected wall time is substantially larger than K19. Dense factorization
cost can grow superlinearly with coefficient dimension, so K37 may require most
of a day on one core. It must be left in a background `tmux` session and must
not consume extra cores merely to shorten a sensitivity experiment.

## Terminal Artifacts

The ignored runtime must contain component and joint packets, score draws,
canonical summaries, posterior intervals and deltas, common-grid comparisons,
forecast paths, oracle and forecast diagnostics, source reproduction,
prior-grid audit, objective diagnostics, provenance, warnings, and verified
worker/final manifests.

Successful terminal status:

`DENSE37_VB_AL_COMPLETE_EXPLORATORY_REVIEW_READY`

This status means the one-shot sensitivity is available for scientific review.
It does not mean promotion, article integration, or authorization of another
grid expansion.
