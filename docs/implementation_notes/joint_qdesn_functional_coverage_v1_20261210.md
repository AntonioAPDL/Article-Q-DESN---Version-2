# JOINT functional uncertainty coverage diagnostics

## Purpose

This lane adds supplementary calibration diagnostics for the posterior
quantile functions in the updated JOINT simulation study. It covers the four
MQ-DESN cells (independent/joint by AL/exAL), both VB and MCMC, and the RNNC
reference whenever its posterior action packet is available.

The same lane also audits the separate, article-authoritative TT500
single-quantile study. That study contains DQLM, exDQLM, Q-DESN AL-RHS, and
Q-DESN exAL-RHS fits under VB and MCMC for three DGP families and three
quantile levels. It is not inferred from the independent arm of the MQ study.

The diagnostic target is the known DGP quantile function, not the realized
response. A point is covered when the known DGP quantile lies inside the
equal-tailed 95% marginal posterior credible interval for the estimated
quantile action.

## Scientific contract

- Training uses the known one-step conditional DGP quantile at each fitted
  time point.
- Recursive forecasting uses the origin-marginal multi-step DGP quantile at
  each origin and horizon. It must not be replaced by the one-step conditional
  truth.
- Coverage is reported per quantile and as both equal-tau and trapezoid-weighted
  pooled summaries.
- Pooled coverage aggregates marginal pointwise bands. It is not a 95%
  simultaneous band for the complete quantile function.
- Independent MQ packet cells are labeled `single_quantile` because their
  seven marginal posteriors were fitted separately. Their pooled result is a
  descriptive aggregation, not a joint posterior region.
- Rolling coverage is a trailing empirical rate. The quantile intervals are
  95% credible bands, but the rolling rate is not given a second, misleading
  credible band. The primary window is 90 rows; 30- and 150-row sensitivities
  are retained in CSV output.
- Forecast coverage is also summarized by horizon and by teacher-forced
  rolling origin.
- These diagnostics cannot select a model, reopen tuning, or promote article
  results.

## Refit decision

No model refit is required. Standard completed MQ score workers already retain
the 990 by 7 by 126 posterior forecast-quantile arrays. Their matching fit
arrays are reconstructed from the exact VB seeds or MCMC chain/product-draw
coupling used by the score worker. RNNC retains 100 posterior fitted and
forecast quantile actions directly.

The persistent-heavy-tail packet is the sole storage exception. Its score
worker computed but did not retain posterior forecast actions. Existing MCMC
replays are hash-verified and copied; four VB forecast actions are replayed
deterministically from the frozen posterior packet, seeds, forecast operator,
and DGP design. This is forecast-only post-processing and does not refit,
retune, or rescore a model.

The TT500 study likewise requires no refit. Its 72 article cells expand into
152 criterion-specific source scopes: 72 fit authorities and 80 distinct
forecast authorities after identical MAE/check-loss selections are collapsed.
All 90 replay authorities and all 396 retained fit/forecast path files are
verified before use. VB retains one variational path band. MCMC retention is
storage-light: it preserves exact chain-specific pointwise path bands, but not
pooled pointwise posterior draws. Consequently, TT500 MCMC output reports the
mean chainwise coverage and the chain minimum/maximum. Reconstructing an exact
pooled-chain credible band would require posterior replay or refitting and is
outside this supplementary diagnostic.

## Current completion boundary

Seven MQ scenarios have final VB/MCMC packets. Normal Bridge is intentionally
recorded as `pending_final_packet`; completion of its T1 screening is not a
substitute for a final posterior-action packet. RNNC posterior actions exist
for all eight scenarios. The runner therefore produces a valid 7/8 MQ plus
8/8 RNNC candidate atlas now and is designed to admit Normal MQ without
changing metric definitions when that final packet closes.

## Outputs

The ignored runtime contains:

- per-cell compressed pointwise fit and forecast coverage;
- per-quantile and pooled coverage, width, and miss-direction summaries;
- trailing rolling coverage at 30, 90, and 150 rows;
- forecast horizon and origin summaries;
- source and output SHA-256 inventories;
- an article-styled multipage atlas and standalone per-tau and pooled figures;
- an explicit final status confirming zero model refits and no article edits.

The TT500 runtime additionally contains the frozen authority plan, the
chain-level and cell-level coverage summaries, compressed pointwise and
rolling diagnostics, the complete source hash inventory, an output manifest,
and a 19-page comparison atlas. Fit, forecast-MAE, and forecast-check-loss
authorities remain separate wherever the article selected different replay
specifications.

All figures remain candidate supplementary diagnostics until all eight MQ
packets are complete and the scientific owner reviews their interpretation.

## Verified candidate execution

The December 10 candidate execution passed both independent checkers:

- MQ: 7 of 8 scenarios and 56 posterior cells;
- RNNC: 8 of 8 scenarios and 8 posterior cells;
- TT500: 152 authority scopes, 312 chain summaries, and 152 cell summaries;
- model refits: zero;
- article or Overleaf writes: zero.

Normal Bridge MQ remains absent because its final posterior-action packet is
not yet complete. Its RNNC diagnostic is present. This asymmetry is shown as a
blank MQ column in the comparison figures rather than filled from an earlier
or nonfinal run.

Across the seven available MQ scenarios, ACRPS-weighted pooled training-path
coverage averages 0.35--0.44 for VB AL and 0.74--0.81 for MCMC AL, depending
on joint versus independent fitting. Recursive forecast coverage for AL is
much nearer nominal: about 0.94 for VB and 0.96 for MCMC. Those forecast bands
are substantially wider than the fitted bands, especially for Persistent
Heavy Tail, so near-nominal forecast coverage must be read together with
sharpness rather than as an unqualified success.

The exAL cells generally under-cover more severely. Their average weighted
forecast coverage is about 0.73 for VB and 0.89 for MCMC. RNNC averages about
0.23 in fit and 0.22 in forecast, with comparatively narrow bands. These are
supplementary warning signals, not grounds to retune or replace a frozen model
inside this lane.

The TT500 results show the same need to pair coverage with width. Some DQLM
forecast summaries approach complete coverage with very wide bands, whereas
the Q-DESN bands are much sharper and their calibration varies by family,
quantile, inference method, and selection authority.

These rates are pathwise empirical diagnostics over dependent time points in
one frozen DGP realization. Generalized-posterior credible bands are not
guaranteed to have repeated-sampling 95% coverage, and the reported rates must
not be presented as a formal calibration theorem or a model-selection score.
