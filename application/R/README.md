# Application R Helpers

This directory will contain application-specific R helpers for the GloFAS
workflow. Keep these files focused on data ingestion, panel construction,
Q-DESN application wrappers, scoring, and manuscript-output generation.

General Q-DESN fitting code should remain in the pinned computational package
or in a clearly documented vendored module if vendoring becomes necessary.

Tracked helper files:

- `00_packages.R`
- `rhs_global_scale_reference.R`: validated reference calculations for the
  regularized-horseshoe global-scale hyperprior. The Gaussian calculation may
  be shared across likelihood families using the same standardized design;
  AL and exAL standardized-location-information variants are available for
  sensitivity specifications. The helper does not select a prior or refit a
  model.
- `joint_qdesn_posterior_contract.R`: canonical posterior-target records for
  shared Q--DESN AL and exAL comparisons. It hashes likelihood, design,
  shrinkage, intercept-prior, support, ordering, scoring, projection, and
  draw-coupling choices separately from chain-specific starting values.
- `launch_control.R`: explicit launch guards for expensive workflows. It blocks
  retired run identifiers, requires `--confirm_final_launch true` before any
  final-launch configuration reaches `03_fit_models.R`, and refuses to reuse
  nonempty run directories unless an intentional resume is requested.
- `artifact_hygiene.R`: report-only inventory helpers for generated `.rds`,
  `.rda`, `.RData`, and large local artifacts under ignored application output
  roots. These helpers never delete files. They include both file-level
  inventories and run-level summaries for deciding which unselected run
  objects can be cleaned after promotion. The GloFAS lifecycle extension is
  fail-closed: it requires explicit terminal run IDs, protects active paths and
  named contenders, hashes every proposed file in the dry run, and rechecks
  both ownership and hashes before deletion.
- `input_contract.R`
- `engine_contract.R`
  plus the inference-support gate for package-backed discrepancy fits. The
  current local-source contract records the pinned exDQLM/Q-DESN source path,
  branch, commit, and package version. The shared 1.0.0 source supplies the
  package Q-DESN feature and readout APIs used by the article-side latent-path
  fitter; the older package-side `qdesn_fit_discrepancy()` export is required
  only for the legacy origin-state bridge.
- `validation_interface_contract.R`: guards for shared validation interface
  tables. The generic guard requires source-registry hashes,
  package/branch/commit provenance, forecast-origin/window metadata, H=100 and
  H=1000 forecast metrics, fit metrics, runtime/status fields, and
  storage-light artifact paths. The final TT500 guard additionally pins exact
  Q--DESN and exDQLM/DQLM interface SHA-256 hashes, checks the TT500 source
  window, rolling-origin `H_{\max}=30` lead grid, source-registry hash,
  package version `1.0.0`, validation branch, artifact commits, and Q--DESN
  scale-repaired forecast paths before the article table builder can consume
  rows. The guards fail loudly on old 0.5.0 validation paths or stale
  `/home/jaguir26/local/src` paths.
- `model_contract.R`: application-model contract helpers. These distinguish
  the frozen `origin_state_bridge` workflow from the target
  `latent_path_ensemble_likelihood` workflow and record source-parameter
  ownership for GloFAS likelihood rows. The block-config resolver preserves the
  legacy shared reservoir specification by default while permitting explicit,
  independently validated reference and discrepancy reservoir, input-lag, and
  readout overrides.
- `feature_contract.R`: normalized readout-feature contract for the GloFAS
  discrepancy model. It parses output and covariate lag specifications,
  separates the reservoir's internal input bias from the readout intercept, and
  validates that fitted and prediction matrices use compatible columns. The
  current large Dec. 25 launch profiles keep the direct input block and horizon
  column disabled, so those parsed lag specifications are inactive unless a
  later config explicitly enables them.
- `register_input_bundle.R`
- `audit_input_bundle.R`
- `build_application_panel.R`
- `covariate_design.R`: model-facing precipitation and soil-moisture covariate
  timeline construction. It excludes GDPC and climate-index columns, tags
  retrospective-realized versus forecast-blended rows, standardizes covariates
  on the retrospective training period, and builds lagged readout blocks when
  the readout contract requests direct covariate lags.
- `build_qdesn_features.R`
- `latent_path_design.R`: latent-path future-state continuation helpers. These
  recompute only the issued-horizon reservoir states given a candidate future
  USGS path and enforce no-leakage checks for post-cutoff USGS inputs. The
  current continuation core supports response-lag reservoir inputs and
  deterministic ppt and soil lagged covariates inside the reservoir recursion.
- `simulate_latent_path.R`: synthetic AL generator for the target latent-path
  ensemble-likelihood model. It produces known-truth panels with output lags,
  precipitation and soil-moisture covariates, retrospective GloFAS rows, and
  issued GloFAS ensemble rows for sampler validation.
- `discrepancy_design.R`
  builds the source-indexed discrepancy design. Version 0.2 uses one feature
  block for the shared quantile and discrepancy readouts. Version 0.3 supports
  separate reference and discrepancy feature blocks, producing stacked designs
  of the form `[X_Y, 0]` for reference rows and `[X_Y, X_D]` for retrospective
  GloFAS rows. Under the latent-path contract,
  `feature_contract.blocks.discrepancy.input_stream` explicitly selects whether
  the separate discrepancy reservoir consumes the retrospective discrepancy
  history (the default) or the same reference/PPT/soil stream as the reference
  reservoir. This does not change the discrepancy likelihood response. A block
  override of `readout.include_input_block: false` removes duplicated direct
  lags while retaining that input inside the reservoir recursion.
- `forecast_contract.R`: prediction-contract validation and row builders for
  issued-horizon GloFAS quantile correction. This file owns the recorded
  pilot relationship `qhat = q_g_hat - d_g_hat` and the final draw-level
  contract `q_y_draw = q_g_draw - d_g_draw`. The default posterior-draw
  contract uses Bayesian-bootstrap quantile draws from the issued GloFAS
  ensemble and posterior draws of the discrepancy readout.
- `fit_qdesn_reference.R`
- `fit_qdesn_discrepancy.R`: legacy origin-state bridge adapter to a
  package-side `qdesn_fit_discrepancy()` API when that export is available.
  The target latent-path ensemble-likelihood workflow does not use this
  adapter for fitting.
- `fit_qdesn_latent_path.R`: data-contract adapter and fail-closed fitter
  for the target latent-path ensemble-likelihood model. It
  separates historical USGS rows, retrospective GloFAS rows, issued ensemble
  rows, and held-out future USGS oracle values before any sampler is enabled.
  In `latent_path_v0.3` it builds separate reference and discrepancy DESN
  feature blocks, with forecast-window discrepancy states driven by the keyed
  GloFAS empirical quantile path minus the latent reference path. It also
  records requested versus effective issued horizons, keyed future GloFAS
  design metadata, and first-order Delta prediction metadata for posterior-draw
  quantiles. Its exact-runtime path compiles immutable future date/lag/member
  maps, caches a persistence discrepancy continuation only when its feature
  stream is static, and exposes a true reference builder for numerical
  canaries. A shared-reference discrepancy stream remains dynamic in the
  latent future path and carries its own validated Jacobian. An optional content-addressed
  reference-feature cache shares only quantile-invariant DESN foundations; it
  validates panel/config/seed/code hashes and never shares mutable VB state.
- `latent_path_vb_al.R`: article-side AL-VB implementation for the
  latent-path ensemble-likelihood model. It keeps a dense debug path for small
  equivalence tests, uses streamed grouped future moments for the production
  path, updates the future USGS latent path with a linearized Delta Gaussian
  step, applies independent regularized-horseshoe states to the beta and alpha
  coefficient blocks, supports a global-scale-only RHS warmup with explicit
  release/convergence diagnostics, and stores the final future-state
  linearization for draw-level prediction. The application adapter defaults to
  25 frozen global-scale iterations; low-level callers must request a warmup
  explicitly. The exact-runtime implementation adds a one-time fixed-row
  pairing certificate, fused paired beta sufficient statistics with an
  explicit fallback, fixed-iteration profiling controls, backend provenance,
  and exact atomic checkpoint/resume. These paths preserve the same dense
  covariance VB approximation; they do not introduce stochastic, mini-batch,
  low-rank, or otherwise approximate inference.
- `latent_path_runtime_backend.R`: fail-closed provenance for bundled R BLAS or
  a child-process-only, hash-pinned OpenBLAS library. It records the effective
  preload, thread controls, reported BLAS/LAPACK libraries, and CPU affinity;
  it never changes system alternatives or the host R installation.
- `latent_path_checkpoint.R`: versioned exact-VB checkpoints containing all
  variational states, traces, RNG state, engine/design/backend contracts, and
  timing accumulators. Writes are round-trip validated, hashed, fsynced, and
  atomically installed while retaining one prior valid checkpoint.
- `figure_provenance.R`
- `plot_input_diagnostics.R`
- `synthesize_quantiles.R`: monotone quantile-grid synthesis and crossing
  diagnostics for independently fitted quantile models.
- `glofas_fit_recovery.R`: observed-history reconstruction, single-quantile
  scoring, candidate comparison, and guarded artifact cleanup for GloFAS fit
  recovery experiments.
- `glofas_fit_recovery_selection.R`: manifest validation, common-date
  alignment, independent and post-hoc isotonic distributional scoring,
  convergence/warm-start gates, and ranking for the staged GloFAS
  distributional-selection workflow.
- `glofas_discrepancy_equivalence_audit.R`: white-box, no-refit diagnostics
  for architecture-insensitive GloFAS discrepancy forecasts. It certifies
  status and artifact lineage, feature/coefficient alignment, cache isolation,
  serialization, exact discrepancy prediction, posterior identities,
  block/layer contributions, post-fit ablations, state geometry, RHS scales,
  and a fail-closed root-cause decision. It never launches a fit or authorizes
  full7 or article promotion.
- `glofas_discrepancy_tau0_screen.R`: the one-axis p50 screen for relaxing the
  discrepancy RHS global-scale initialization while freezing the FR09 shared-
  input geometry and shared RHS prior. It defines the immutable treatment
  support, exact-design warm-start audit, persistence comparison, FR09
  historical guardrails, warm/cold equivalence rule, and nonautomatic
  selection gate. Existing `tau0=0.1` evidence is reused instead of refit.
- `glofas_discrepancy_transition_information_audit.R`: fixed-feature
  transition operators and pre-screen diagnostics for the GloFAS discrepancy
  model. It distinguishes the legacy static-origin adjustment from damped and
  cumulative innovation mappings, tests transformed designs and Jacobians,
  audits historical/future target semantics and future-block identifiability,
  labels current-event information provenance, and emits a launch-locked draft
  registry. No helper in this file changes the production fit contract.
- `glofas_constrained_median_screening.R`: deterministic expansion of reviewed
  two-block p50 screening spaces, including linked DESN profiles with exact
  cardinality checks and score-balanced prior-expansion anchors; block-specific
  config materialization, SHA-pinned baseline verification, semantic warm-start
  policy, historical-fit constraints, and forecast check-loss ranking. The FR09 template can first be
  run with `--audit_only true`, which verifies the promoted evidence and frozen
  engine while producing no candidates. Median fits are never labeled as
  distributional CRPS; eligible candidates still require diagnostic review, a
  cold p50 confirmation, and a full multi-quantile refit before promotion.
- `glofas_median_response_surface_campaign.R`: deterministic construction of
  the 56-fit alpha/rho/tau response-surface campaign around the completed
  Stage-A leader. It verifies the anchor evidence, creates linked and
  block-specific subdesigns, preserves warm/cold canaries as distinct
  numerical treatments, and enforces the 150-iteration/20-core contract.
- `glofas_median_structural_campaign.R`: deterministic construction of the
  bounded structural memory/geometry campaign, including block-asymmetric
  designs and no-reduction deep reservoirs.
- `glofas_screening_program_closeout.R`: fail-closed verification of phase
  counts, immutable ranking hashes, leaders, promotion gates, and the paired
  mechanism decision across all completed constrained-median campaigns. It
  never launches a fit.
- `hybrid_quantile_synthesis.R`: no-refit raw/Q-DESN hybrid-candidate
  builders for completed multi-quantile GloFAS synthesis runs. These helpers
  are diagnostic and do not promote article-facing outputs by themselves.
- `score_forecasts.R`: check loss, interval score, and finite-grid aCRPS
  helpers. Multi-quantile workflows can report both independent and monotone
  check loss so synthesis corrections remain explicit.
- `reservoir_screening.R`: sampler-free D-ESN reservoir diagnostics and
  early-rejection helpers. These inspect recurrent-layer stability, leaky
  effective radii, state degeneracy, saturation, correlation redundancy,
  effective rank, conditioning, empirical two-block initial-condition
  forgetting, optional cheap validation, and seed-level aggregation. The
  helpers are advisory by default and do not launch VB or
  MCMC; `application/scripts/03_screen_reservoir_design.R` is the standalone
  pre-stage that writes screening tables for a fresh run id. Absolute and
  relative effective ranks are serialized together. The default v1 policy
  retains low relative rank as a hard rejection; a prospective campaign may
  set `low_effective_rank_action = "repair"` without reinterpreting prior runs.
- `make_manuscript_outputs.R`
- `promote_application_outputs.R`: promotion guards and provenance-map helpers
  used by `scripts/08_promote_application_outputs.R`. Final-launch promotion
  refuses ignored local configs by default and can promote storage-light run
  provenance snapshots with the article-facing outputs.
- `application_output_registry.R`: current-output selection helpers for the
  manuscript-facing GloFAS application. These read a promotion manifest and
  write stable TeX aliases, a compact score table, and a hash-checked
  selection manifest so future promoted runs can replace the current reference
  run without hard-coded manuscript paths.
- `post_fit_analysis.R`: post-fit posterior-draw summaries, method-aware
  diagnostics, figures, and descriptive/proper forecast metrics for completed
  GloFAS discrepancy Q-DESN runs. This helper treats the saved fit and design
  objects as authoritative and does not refit the model.
- `launch_readiness.R`: preflight checks for completed pilot or dry-run
  directories before any final application launch.
- `joint_qdesn_recursive_mean_design.R`,
  `joint_qdesn_recursive_dgp_oracle.R`, and
  `joint_qdesn_recursive_mean_score_packet.R`: forecast-only reconstruction
  of the completed corrected JOINT fits. Posterior quantile-function paths
  generate recursive response-dependent designs, those designs are summarized
  before a separate readout draw is applied, and forecasts are scored against
  an origin-marginal recursive DGP oracle. These modules never refit a model.
  The v2 stability audit alternates diagnostic halves within each MCMC chain,
  reports between-chain state-score sensitivity separately, and extends the
  numerical state integral when either stability criterion fails.
- `glofas_quantile_integrity.R`: shared fail-closed contracts for exact
  tau-keyed initializer transfer, multi-tau coefficient extraction, relative
  full-state movement, corrected scalable-exAL local moments, terminal
  convergence certificates, and the promotable fixed-200 iteration policy.
  RHS convergence uses expected inverse auxiliary/global scales and induced
  prior precision; bookkeeping counters remain diagnostics only. Named RHS
  change diagnostics identify the controlling block, component, coordinate,
  and auxiliary-versus-prior-precision movement without changing an update.
- `glofas_quantile_root_cause_diagnostics.R`: no-refit decomposition of raw
  versus inferential RHS movement and held-moment fixed-point replay helpers.
- `glofas_part3_partitioned_rhs.R`: partitioned reference/discrepancy RHS
  updates and a bounded fixed-moment inner solver that deepens the same
  coordinate map without changing priors or likelihood terms.
- `glofas_quantile_certification_restart.R`: same-target certification-restart
  adapters for the small set of fixed-200 GloFAS fits that finish without a
  terminal full-state certificate. It restores saved global/RHS/covariance
  state, labels deterministic reconstruction of legacy local factors, verifies
  prior invariance, and maintains separate segment and cumulative traces.
- `glofas_forecast_operator_diagnostics.R`: retained-fit counterfactuals for
  stochastic recursion, conditional-mean recursion, frozen endogenous lags,
  and explicitly non-deployable teacher forcing. The helper reuses aligned
  parameter and innovation draws and reports state saturation and path drift;
  it never refits or selects a model.
- `glofas_search3_rainy_season.R`: frozen October-March Search III contracts,
  deterministic 40-candidate reference/discrepancy manifests, phase-balanced
  selection, fixed-200 Normal RHS controls, and locked temporal confirmation.
  Numerical fitting delegates to the audited Search II Normal engine.
- `glofas_search_phase2.R` and `glofas_post_search2_workflow.R`: the audited
  Search II engine and manifest-driven downstream component contracts,
  including fixed Dec-25 geometries and model-specific RHS calibration.
- `glofas_normal_driver_bank.R`, `glofas_external_driver_forecast.R`, and
  `glofas_part4_normal_driver_prior.R`: truth-free, date-aligned recursive
  Normal driver paths and the Gaussian driver prior used by Part 4 quantile
  models. Future USGS remains scoring-only.
- `glofas_search3_runtime_contract.R` and `glofas_search3_final_closeout.R`:
  frozen Search III dependency contracts and the complete Part 1-4 numerical,
  provenance, calibration, and six-page vector-figure closeout gates.
- `glofas_part4_exal_inner_audit.R`: retained-state quadrature and local-factor
  diagnostics. The corrected exAL implementation preserves complete local
  factors and excludes only a diagnostic discontinuous indicator from the
  operative quadrature stopping norm, without changing the posterior target.
- `glofas_recursive_quantile_mixture.R`: protected recursive quantile-mixture
  operator, matched Part 3 USGS/discrepancy copula paths, and the stabilized
  500-path Gaussian moment match used only by the Part 4 alternative runtime.
