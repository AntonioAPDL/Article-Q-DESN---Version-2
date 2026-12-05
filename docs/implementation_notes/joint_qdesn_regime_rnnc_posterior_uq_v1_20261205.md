# RNNC posterior quantile-action uncertainty

## Purpose

The frozen RNNC winner comparison reports predictive quantile point actions.
Its fitted readouts contain paired posterior draws of the ridge prior variance
`lambda` and coefficient vector `beta`, but the final workers retained only
pooled predictive paths. This continuation recovers the same fitted posterior
draws and adds uncertainty summaries that are comparable in interpretation to
the MQ-DESN posterior quantile-action summaries.

This is a post-selection uncertainty audit. It does not reopen RNNC model
selection, modify the protected split, refit MQ-DESN models, or authorize an
article update.

## Frozen source

- Branch: `work/joint-qdesn-regime-rnnc-winner-final-comparison-v1-20261204`
- HEAD: `50d9f2eae0304b28780102061e4db780e47f93c5`
- Selected specification: `rnnc_sf_13__cal_07`
- Final source manifest SHA-256:
  `e179c257f27242b91146d1f54a2cb0f7334355da078cca80a64d440257728ed8`
- Final score SHA-256:
  `2838008be875c39036da9b58fb66b0241a128add4e57b984a80bef8e4cb51659`
- Selected specification SHA-256:
  `c008c8ffb50e0ae0d6b8d0e2c6edde3a95d124d8f9b262afd8fc23626d95979a`

The refit uses the same 100 reservoir seeds, 1,000 warmup iterations, 1,000
retained `lambda` draws, and paired `beta` draws. Each worker must reproduce the
frozen scalar-chain diagnostics to numerical tolerance before its fit objects
are accepted.

## Posterior action contract

The analysis uses 100 product-posterior draws. For each outer draw, one paired
`(lambda, beta)` draw is selected independently for each of the 100 fixed
reservoir members. The selected parameters remain fixed over all rows, forecast
origins, and recursive horizons.

The production UQ plan uses 20 workers with five complete posterior draws per
worker. This is a computational sharding choice only: draw indices, innovations,
quantile actions, and all scientific estimands are invariant to the number of
workers. A superseded 10-worker attempt produced no complete or partial UQ
artifact and is retained only as an execution audit; its verified refit objects
may be copied into the successor runtime because they reproduce the frozen
winner diagnostics to tolerance and are protected by per-worker manifests.

At each row, the predictive distribution is integrated using two antithetic
innovation paths per reservoir member, giving 200 equally weighted particles.
The same innovation design is reused across outer posterior draws so that
numerical integration noise is not mistaken for posterior parameter
uncertainty. Forecast states are teacher-forced only between the 33 origins;
within every 30-step origin the particles evolve recursively.

The reported 95% intervals are therefore conditional on:

- the selected RNNC architecture;
- the 100 fixed, equally weighted reservoir realizations;
- the fitted KDE marginal and its selected bandwidth;
- the frozen training and evaluation split; and
- the two-path antithetic numerical integration rule.

They do not include model-selection uncertainty, KDE estimation uncertainty,
or uncertainty over the reservoir-ensemble distribution itself.

## Required summaries

The final packet contains posterior mean, median, and equal-tail 95% intervals
for:

- fit and forecast quantile paths;
- fit realized finite-grid aCRPS;
- forecast DGP-integrated and realized finite-grid aCRPS;
- per-quantile fit realized check loss;
- per-quantile forecast DGP-expected and realized check loss; and
- fit and forecast oracle quantile RMSE.

The canonical point-action score remains visible as a separate estimand. It is
not the posterior mean score. In general,

`score(E[q | data]) != E[score(q) | data]`.

Because quantile check loss is convex, the score of a posterior-mean quantile
action can be lower than the posterior distribution of draw-wise scores. The
report must use the posterior mean score as the marker associated with a
posterior score interval and show the canonical-action score separately.

An equal-tail interval also does not mathematically have to contain the mean
for every highly skewed distribution. The packet records this check explicitly
for RNNC and all four MQ-DESN MCMC cells.

## Boundaries

- No automatic promotion.
- No article or Overleaf changes.
- No RNNC or MQ-DESN reselection.
- No replacement of the frozen canonical RNNC action.
- Predictive outcome intervals must not be relabeled as posterior credible
  intervals for quantile actions.

## Closeout

The clean 20-worker successor runtime is complete. All 10 posterior-refit
workers and all 20 posterior-UQ workers finished, with zero failed workers.
The final state is `COMPLETE_REVIEW_ONLY`: 100 posterior quantile-action draws,
two antithetic innovation paths per reservoir member, RNNC and MQ posterior
score means inside their corresponding equal-tail 95% intervals, and no
article-promotion authorization.

On the matched regime-shift forecast task, the posterior mean DGP-integrated
finite-grid score is `0.476737` for tuned RNNC with 95% interval
`[0.476534, 0.476955]`, compared with `0.465736` and
`[0.465265, 0.466317]` for the best MQ-DESN. RNNC is therefore 2.36% worse on
the primary forecast score. It is also 1.80% worse on the realized forecast
score and 3.94% worse on the realized fit score. Mean forecast oracle-quantile
RMSE is `0.23593` for RNNC versus `0.12569` for MQ-DESN; mean fit RMSE is
`0.24233` versus `0.11736`.

These results close the requested calibrated RNNC comparison. RNNC remains a
supplementary benchmark rather than a replacement for the selected MQ-DESN,
and no further RNNC screening or posterior simulation is justified by this
task. The analysis atlas is retained in the ignored runtime at
`local_trackers/joint_qdesn_regime_rnnc_posterior_uq_v1_20261205_analysis/`
with its five-file SHA-256 output manifest.
