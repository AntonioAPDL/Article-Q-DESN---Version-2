# JOINT Regime-Shift Nested K73 AL/VB Sensitivity Plan

Date: 2026-12-03

Status: implemented and launch-ready one-shot continuation lane; background
execution only after all source, test, Git, and capacity gates pass

## Decision

Fit one exploratory **K=73** joint AL/VB MQ-QDESN for the `regime_shift`
scenario. K73 divides each interval of the completed K19 grid into four equal
parts. It therefore contains every K19 and K7 level and also contains the K37
midpoint grid.

K73 is preferable to an arbitrary K70, K75, or K100 because exact nesting makes
the shared-grid comparisons unambiguous. It is large enough to test whether the
K19/K37 behavior persists under a materially finer grid without incurring the
roughly week-scale dense factorization expected near K100.

This is a grid-density sensitivity, not model selection, automatic promotion,
or an article replacement.

## Independence From Active K37

The K73 lane uses only the completed K19 packet and finalized DGP-oracle packet.
It does not read, stop, modify, or depend on the active K37 runtime. No partial
K37 output enters K73 initialization, scoring, or decisions.

This makes K37 and K73 independently reproducible continuations of the same
frozen K19 source. Once both are complete, a separate read-only audit may compare
their shared levels. That later audit is not part of this run.

## Frozen Inputs

- Scenario: `regime_shift` only.
- Model: joint MQ-QDESN with AL loss under VB.
- Development rows: 1,300.
- Rolling evaluation rows: 990.
- Readout dimension: 72.
- Forecast operator: posterior predictive mixture.
- Posterior allocation: 126 coefficient draws and 16 recursive paths per draw,
  giving 2,016 particles.
- DGP oracle: eight finalized shards and 32,768 paths; no new DGP simulation.
- DESN architecture, response lags, reservoir seed, input scaling, pure-reservoir
  readout, RHS scales, slab, AL-scale prior, and convergence controls: unchanged.
- K19 source branch: `work/joint-qdesn-regime-dense19-vb-al-v1-20261202` at
  `c4f29de43e2337692df7529e0bde15c383e30c3d`.
- Oracle source branch: `work/joint-qdesn-regime-final-mcmc-score-v1-20261202`
  at `a5f8d76c96e88a449a689531c2e8213bcc0ebd78`.

All source artifacts and numerical modules are bound by SHA-256. Both source
worktrees must be clean and synchronized before launch.

## Grid Contract

For each adjacent K19 pair `(tau_i, tau_{i+1})`, K73 includes the points at
fractions `0`, `1/4`, `1/2`, and `3/4`, followed by the final K19 endpoint.
Consequently:

- K73 has 73 levels over `[0.05, 0.95]`;
- K19 occurs at indices `1, 5, 9, ..., 73`;
- K37 occurs at indices `1, 3, 5, ..., 73`;
- K7 is retained exactly;
- 54 levels are new relative to K19; and
- frozen trapezoidal weights sum to 0.90.

The executable contract verifies these identities from the numeric grid rather
than trusting labels.

## Prior Interpretation

The executable model preserves the selected finite indexed-innovation prior:
`tau0=200000` and `zeta2=64` for the anchor and adjacent-index innovations. No
unvalidated spacing rescaling is introduced.

Adding levels adds innovation blocks, so this is sensitivity of the declared
finite model. It is not a claim that the prior converges to a continuous
quantile-process prior. The output records that limitation in
`prior_grid_audit.csv`.

## Fitting Procedure

1. Reuse all 19 completed independent AL components exactly.
2. Initialize each of the 54 new levels by linear interpolation of the
   bracketing K19 posterior means and covariance matrices.
3. Fit those 54 level-specific AL/VB components.
4. Stack all 73 components and fit one joint K73 AL/VB model.
5. Require every component and the joint fit to be finite and converged.
6. Preserve the 1,600-iteration ceiling, `1e-5` tolerance, and 10 RHS inner
   updates. No result-dependent extension or retuning is permitted.

The joint coefficient dimension is exactly `73 * 72 = 5256`. The current VB
engine stores and inverts a dense covariance, so the joint stage dominates
runtime.

## Forecast and Score Procedure

The frozen K19 predictive mixture is reconstructed with its original beta-draw
and propagation seeds. Its canonical and posterior metrics must reproduce the
completed K19 packet within `1e-10` before K73 evidence is accepted.

The K73 model uses common propagation uniforms. Outputs include:

- K73 projected to K19 versus fitted K19 on the same K19 weights;
- K73 projected to K7 versus the original K7 action on the same K7 weights;
- fitted K73 versus linearly interpolated K19 on identical K73 weights;
- interpolated K19 at K73 versus fitted K19 at K19 as a quadrature diagnostic;
- canonical actions and posterior mean, median, and 95% score intervals;
- paired posterior deltas using common random numbers, explicitly not formal
  predictive-equivalence tests;
- DGP-integrated aCRPS, realized aCRPS, oracle-path MAE/RMSE, and normalized
  crossing rates; and
- forecast, oracle, objective, warning, prior, and provenance diagnostics.

Scores evaluated on different grids are not treated as direct model
comparisons. Headline model comparisons always use a common grid.

## Promotion Boundary

Automatic promotion is forbidden. K7 and K19 remain unchanged regardless of
the K73 result. MCMC, independent dense-grid comparators, exAL, article edits,
and Overleaf operations are outside scope.

Interpretation is predeclared:

- **Stable:** negligible shared-grid differences support stopping grid growth.
- **Worse:** retain K7/K19 and stop.
- **Unexpectedly better:** record descriptively and require a separately frozen
  confirmation before promotion.

No outcome authorizes selecting K73 merely because its protected-evaluation
number is favorable.

## Execution and Resource Gates

- Muscat and pinned R 4.6.0 only.
- Exactly one low-priority physical core with explicit CPU affinity.
- Single-threaded BLAS and `nice 10`.
- At least eight physical cores remain unallocated after admitting K37 and K73.
- At least 100 GiB free on `/data` and 128 GiB available RAM.
- Clean synchronized control and source branches.
- Fresh ignored runtime and orchestration directories.
- Source preflight, preparation manifest, focused regressions, real-data
  component smoke, full-dimension backend smoke, forecast-operator smoke,
  parser checks, and launcher syntax must pass before launch.

The expected wall time is approximately two to five days on one core, depending
on the VB iteration count. The 1,600-iteration ceiling could take materially
longer. Runtime estimates are operational guidance, not a reason to alter the
frozen convergence contract after launch.

## Terminal Artifacts

The ignored runtime must contain the K73 packet, component summaries, score
draws, canonical summaries, posterior intervals and deltas, common-grid
comparisons, forecast paths, oracle and forecast diagnostics, K19 reproduction,
prior-grid audit, objective diagnostics, provenance, warnings, and verified
worker and final manifests.

Successful terminal status:

`DENSE73_VB_AL_COMPLETE_EXPLORATORY_REVIEW_READY`

That status means the sensitivity is ready for scientific review. It does not
mean promotion, article integration, or authorization of another grid.

## Prelaunch Verification

The implementation was verified under pinned R 4.6.0 before launch:

- all 26 frozen source artifacts passed SHA-256 verification;
- the prepared design reproduced 1,300 fit rows and 990 evaluation rows;
- the focused K73 test passed 22 checks with the production source paths;
- K19, K37, final-VB, final-MCMC-score, predictive-mixture, and DGP-oracle
  regression tests passed;
- one inserted K73 AL component completed a finite production-shaped smoke;
- one complete joint AL/VB update passed at the exact coefficient dimension
  `73 * 72 = 5,256`;
- R parsing, launcher shell syntax, and `git diff --check` passed.

The full-dimension smoke required 446 seconds on one physical core. This is a
backend qualification measurement, not a production runtime estimate, because
the complete run first fits 54 inserted components and then iterates the joint
update to the frozen convergence criterion.
