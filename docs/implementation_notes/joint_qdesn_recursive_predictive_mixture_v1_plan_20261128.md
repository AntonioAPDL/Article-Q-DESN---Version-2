# JOINT recursive predictive-mixture operator v1

## Purpose

This lane tests whether the poor persistent-heavy-tail multi-step forecasts are
caused by the historical operation that averages recursive reservoir designs
before evaluating posterior-mean quantile readouts. It performs no screening,
VB optimization, MCMC sampling, architecture change, prior change, article
replacement, or dense-grid fitting.

The frozen V12 oracle-input audit established that the selected conditional
readouts are accurate when supplied the realized response history. Mean
realized-conditional quantile MAE fell from 0.502 to 0.047 for AL and from
0.509 to 0.084 for exAL. The remaining experiment therefore targets only the
forecast transition operator.

## Scientific definition

The generalized-Bayes posterior supplies seven conditional quantiles but not a
unique observation likelihood. The experiment defines a separate, explicit
quantile-transition completion. Each particle uses one posterior coefficient
draw for the complete path, constructs a monotone finite-grid conditional
quantile function, draws one scalar response shared by all quantile readouts,
and updates its own reservoir state.

Future-response and state-path uncertainty is integrated inside each posterior
draw. One marginal forecast action and score are produced per coefficient
draw. Posterior score intervals are then formed across coefficient draws, so
inner trajectory randomness is not misreported as posterior uncertainty.

The historical endpoint clamp is compared with a continuous exponential-tail
completion anchored by the 0.05/0.10 and 0.90/0.95 quantiles. Piecewise-linear
interpolation and the existing isotonic contract are preserved inside the
reported grid.

## Frozen source

- Source branch: `work/joint-qdesn-persistent-tail-v12-adaptive-gaussian-m0-20261128`.
- Source HEAD: `cf20d51731f0013372b5ac17b7d59322cee24511`.
- Runtime tag: `joint_qdesn_persistent_tail_v8_joint_prior_calibration_20261126_r9`.
- Transfer-inventory SHA-256:
  `c51ff870bba94fdb84f7329bcbde6c9eb0b801a2b4be5f5c828bd873a383e5ec`.
- Development contexts: 5, 6 and 7.
- Selected AL arm: `v8_prior_098`.
- Selected exAL arm: `v8_prior_105`.

## Experiment sequence

1. Reproduce each frozen historical canonical score within `1e-10`.
2. Preserve the oracle-input result as a diagnostic upper bound only.
3. With posterior-mean coefficients, compare mean conditional quantiles,
   empirical response quantiles and predictive-mixture quantiles using common
   recursive uniforms.
4. Evaluate nested particle counts 256, 512, 1,024 and 2,048.
5. Repeat the predictive mixture with 126 chain-balanced posterior draws and
   16 inner state paths per draw.
6. Compare endpoint-clamped and exponential-tail completions.
7. Select one common operator across AL and exAL by matched DGP-integrated
   finite-grid aCRPS, requiring improvement in at least two of three contexts
   for each likelihood and stable 1,024-versus-2,048 fixed-coefficient scores.

The selected operator may qualify only for a separately frozen protected
confirmation. It cannot change article authority from this development run.

## Verification

- Analytic Gaussian AR(1) multi-step particle recovery.
- Quantile/CDF inverse consistency and exact finite-grid anchors.
- Vectorized reservoir updates against the scalar reference implementation.
- Exact horizon-one identity for fixed coefficients.
- Zero contract crossings and finite state trajectories.
- Chain-balanced posterior selection and fixed coefficient identity along each
  recursive path.
- Source and output manifests with SHA-256 verification.
- Existing recursive-mean, exact-M0 and persistent-tail regressions unchanged.

## Boundaries

The lane must not modify samplers, fitted posterior artifacts, V12 runtime,
article files, Overleaf, `main`, or another scientific lane. Runtime output is
ignored. Integration is deferred until a protected confirmation and final
all-model rescoring are complete.
