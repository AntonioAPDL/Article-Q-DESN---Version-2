# JOINT recursive predictive-mixture v1 closeout

## Status

`DEVELOPMENT_STAGE_COMPLETE_QUALIFIED_FOR_SEPARATELY_FROZEN_PROTECTED_CONFIRMATION`

This stage changes no fitted model, sampler, selected prior, article fixture,
table, figure, or article authority. It evaluates a forecast operator on the
three frozen V12 development contexts only.

## Frozen inputs

- Source branch: `work/joint-qdesn-persistent-tail-v12-adaptive-gaussian-m0-20261128`
- Source HEAD: `cf20d51731f0013372b5ac17b7d59322cee24511`
- Source runtime tag: `joint_qdesn_persistent_tail_v8_joint_prior_calibration_20261126_r9`
- Source transfer-inventory SHA-256: `c51ff870bba94fdb84f7329bcbde6c9eb0b801a2b4be5f5c828bd873a383e5ec`
- Development contexts: `5, 6, 7`
- AL arm: `v8_prior_098`
- exAL arm: `v8_prior_105`
- Quantile grid: `0.05, 0.10, 0.25, 0.50, 0.75, 0.90, 0.95`

## Implemented operator

The deployable operator treats the seven fitted conditional quantiles as a
finite transition distribution. Within each posterior coefficient draw it
propagates 16 complete recursive response/state paths. It then marginalizes
future-state uncertainty within that draw and reports one marginal quantile
action. The 95% score interval is formed across 126 chain-balanced posterior
draws, not across inner response paths. The canonical action additionally
integrates across posterior draws.

Two finite-grid completions were evaluated with common random numbers:

1. Endpoint clamping outside the fitted grid.
2. Piecewise-linear interpolation with exponentially completed tails.

The exponential completion was selected. Its tail slopes are inferred from
the adjacent fitted quantiles and guarded at ten training-response standard
deviations. No evaluated tail slope reached that guard.

## Sentinel findings and corrections

The sentinel checks stopped two invalid implementations before production:

1. The V12 design stores forecast rows in `calibration_local`, while the
   inherited generic audit expected `score_local`. The new wrapper validates
   the explicit row map and then performs the unchanged teacher-forced audit.
2. The initial particle lag buffer omitted the observation at the forecast
   origin and began one time step too early. This was corrected before any
   worker was accepted. A real-fixture test now compares vectorized and scalar
   raw features/states at all ten rolling origins.

After correction, teacher-forced reconstruction has maximum absolute error
zero and fixed-coefficient horizon-one quantiles reproduce the current
operator to `4.22e-15` under both tail rules.

## Development results

| Likelihood | Current mean-state score | Predictive-mixture score | Mean reduction | Favorable contexts |
|---|---:|---:|---:|---:|
| AL | 0.519132 | 0.504589 | 2.80% | 3/3 |
| exAL | 0.521580 | 0.506068 | 2.97% | 3/3 |
| Combined | 0.520356 | 0.505329 | 2.89% | 6/6 |

All reported contract crossing counts are zero. The selected posterior score
interval widths range from `0.00870` to `0.01223` for AL and from `0.00500` to
`0.00899` for exAL. Every fixed-coefficient 1024-versus-2048 particle relative
score difference is below `0.00019`, compared with the frozen `0.0025`
tolerance. Reservoir saturation is zero and every generated quantity is
finite.

These are development-context improvements, not evidence from unused
protected DGP replicates. They qualify the operator for confirmation; they do
not justify article replacement or a predictive-equivalence claim.

## Verification

- Six expected workers; six complete; zero failed; zero running.
- Worker artifact manifests: pass for all six workers.
- Closeout manifest: 12/12 files hash-verified.
- Whole-runtime transfer inventory: 88/88 files hash-verified,
  8,532,491 inventoried bytes.
- Muscat and Jerez transfer-inventory SHA-256:
  `3c2a91b6eb9eb90be5b6cb2c10a54bf23e4d6a84671fd640a27aed2eb1859bfe`.
- Closeout-manifest SHA-256:
  `97bcd6a712c35d2da06e05de8493750f787ae85c911a050e454408e447da4e12`.
- Diagnostic-atlas SHA-256:
  `8ce15f628ec905f08a92452a4373e53e2e2b07c0c28adba8688222cbe980ec94`.
- Focused operator, experiment, inherited recursive-design, real-source,
  scoped source-guard, and integrated source-guard tests: pass.
- Source-guard mutation rejections: 5 scoped and 35 integrated.
- `git diff --check` and script parsing: pass.

The repository-wide suite stops on the pre-existing
`APPENDIX_COMPRESSION_INVALID` receipt for
`application/R/joint_qdesn_stronger_window_campaign.R`. The identical failure
was reproduced at untouched V12 HEAD `cf20d517...`; this lane does not modify
that source or its appendix receipts.

## Frozen artifacts

- Runtime root:
  `application/cache/joint_qdesn_recursive_predictive_mixture_v1_20261128`
- Decision:
  `closeout/decision.csv`
- Matched contrasts:
  `closeout/matched_candidate_contrasts.csv`
- Posterior score intervals:
  `closeout/posterior_score_summary.csv`
- Particle convergence:
  `closeout/particle_convergence_audit.csv`
- Diagnostic atlas:
  `closeout/predictive_mixture_diagnostic_atlas.pdf`
- Whole-runtime inventory:
  `transfer_inventory.csv`

All runtime paths remain ignored and must not be committed.

## Required next stage

Freeze a separate protected-confirmation contract before generating or
inspecting new DGP outcomes. Use three previously unused DGP replicates, the
same fitted-model contract, the corrected recursive lag geometry, the selected
exponential-tail predictive mixture, exact M0 for exAL, and the corrected
unbounded-scale AL kernel. Compare the current and candidate operators with
common posterior draws and common transition uniforms. Promotion requires a
lower mean DGP-integrated aCRPS, at least two of three favorable replicates per
likelihood, no material fit deterioration, zero contract crossings, stable
quantile/score functionals, and complete manifests. Scalar mixing remains
review evidence unless forecast functionals are pathological.

Do not edit article assets, use an article fixture for selection, start a dense
quantile grid, or merge this development stage independently of the eventual
protected closeout.
