# RNNC Winner Final Comparison V1

## Purpose

This review-only lane evaluates the already frozen RNNC V2 winner on the exact
1,300-row development and 990-row final-evaluation regime-shift task used by
the four final MQ-DESN MCMC models. It does not reopen RNNC selection, select
on final outcomes, replace an authoritative model, or alter article assets.

## Frozen comparison

- RNNC selection source: `work/joint-qdesn-regime-rnnc-calibration-v2-20261203`
  at `f3746be1ea2d84b77df13dd67c4969a7bce6c082`.
- Frozen RNNC specification: `rnnc_sf_13__cal_07`.
- Final MQ source: `work/joint-qdesn-regime-final-mcmc-score-v1-20261202`
  at `a5f8d76c96e88a449a689531c2e8213bcc0ebd78`.
- Shared quantile grid: `0.05, 0.10, 0.25, 0.50, 0.75, 0.90, 0.95`.
- Shared evaluation: 33 teacher-forced origins, each containing a fully
  recursive 30-step forecast.
- RNNC final refit: 100 reservoir members, ten independently executable
  shards, 20 paths per member, and 1,000 warmup plus 1,000 retained lambda
  draws.

The primary RNNC action is the parameter-mean, type-1 pooled predictive
quantile action. The primary MQ comparator is the final MCMC row with the
smallest canonical DGP-integrated finite-grid aCRPS. All four MQ rows remain
visible numerically.

## Uncertainty interpretation

MQ 95% intervals are posterior credible intervals over quantile actions and
scores. RNNC supplies a coherent pooled predictive distribution, but this
implementation does not produce an analogous posterior distribution over each
reported quantile action. The comparison therefore shows RNNC as a point
action and never relabels reservoir or replicate variability as a Bayesian
credible interval.

## Boundaries

The output is exploratory review evidence. Final evaluation cannot change the
RNNC specification or trigger another screen. No article, Overleaf, main,
K-grid, student-t, PriceFM, or unrelated runtime is modified. Integration is
not authorized by this lane.
