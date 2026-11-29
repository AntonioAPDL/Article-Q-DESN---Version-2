# JOINT recursive predictive-mixture protected confirmation v1

## Decision and scope

The frozen development audit found that the current recursive mean-state
operator, rather than the fitted conditional quantile readouts, explains most
of the persistent-heavy-tail multi-step forecast failure. A finite-quantile
posterior predictive mixture with exponential tail completion reduced
DGP-integrated aCRPS in all six development cells. This plan confirms that
operator on new DGP replicates. It does not reopen DESN screening, alter the
selected RHS priors, change the likelihoods, use the article fixture, or start
dense-grid fitting.

## Frozen experiment

- Scenario: persistent heavy tail only.
- Three previously unused DGP seed offsets: 93000, 93001 and 93002.
- Likelihoods: joint AL and joint exAL.
- Frozen prior arms: `v8_prior_098` for AL and `v8_prior_105` for exAL.
- Seven quantiles: 0.05, 0.10, 0.25, 0.50, 0.75, 0.90 and 0.95.
- Three MCMC chains per replicate and likelihood.
- Corrected positive-unbounded AL scale update and exact-M0 exAL.
- The current and candidate operators share 126 chain-balanced coefficient
  draws and 2,016 recursive transition uniforms in every matched cell.

The worker count is 33: three context jobs, six joint VB initializers, 18 MCMC
chains and six paired score jobs. No duplicate baseline-prior fits are needed
because the operator comparison is made within one fitted posterior.

## Promotion rule

AL and exAL are judged separately. The predictive mixture qualifies when its
mean DGP-integrated aCRPS is lower, at least two of three replicates favor it,
contract crossings remain zero, and score functionals do not exceed the frozen
review threshold. Fit is unchanged by construction and is nevertheless
recomputed as an identity check. Scalar parameter mixing is review evidence,
not a hard gate, unless it induces pathological score or quantile functionals.

Interval overlap is descriptive and does not establish predictive
equivalence. A numerical winner without stable matched evidence is not an
article claim.

## Reproducibility and boundaries

Preparation verifies the complete V12 transfer inventory before copying the
minimal frozen source bundle. Every plan is hashed before workers start. Every
worker publishes atomically with a SHA-256 artifact manifest. The finalizer
freezes matched contrasts, likelihood-specific decisions and a whole-runtime
transfer inventory.

The campaign runs only on Jerez under pinned R 4.6.0, one BLAS thread per
worker and at most 15 distinct physical cores. It may not modify main,
article files, Overleaf, historical runtime, or another scientific lane. No
integration is requested until this protected confirmation is closed and the
final all-model article rescoring scope is separately approved.
