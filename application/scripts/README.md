# Application Scripts

This directory will contain executable stages for the GloFAS application.
Scripts should be thin: parse configuration, call functions from
`application/R/`, write run artifacts, and fail with clear messages when an
input contract is violated.

Runtime contract:

```sh
hash -r
which Rscript
Rscript -e 'cat(R.version.string, "\n"); cat("R_HOME=", R.home(), "\n", sep = "")'
```

Expected on Muscat:

```text
Rscript=/home/jaguir26/.local/bin/Rscript
R version 4.6.0 (2026-04-24)
R_HOME=/data/jaguir26/local/opt/R/4.6.0/lib64/R
```

Do not prefix launch commands with legacy R-4.4 `R_LIBS_USER` paths. If a
shell resolves `Rscript` to `/usr/bin/Rscript`, run `hash -r` and verify the
local 4.6.0 runtime before launching any gate or fit stage.

Launch-safety contract:

- `run_all.R --preflight true` is not a dry run. It runs the ordinary workflow
  stages and appends `06_preflight_launch.R` at the end.
- Safe preparation commands are `run_input_design_gate.R`,
  `03_check_model_design.R`, `03_profile_latent_path_al_vb.R`,
  `03_screen_reservoir_design.R`,
  `03_screen_reservoir_candidate_grid.R`, and the test suite. These commands
  must not call `03_fit_models.R`.
- `03_screen_reservoir_candidate_grid.R` accepts scalar `n` for equal-width
  candidates and `n_vector` plus `n_tilde` for vector-width candidates. For
  no-reduction DESN candidates, set `n_tilde[d-1]` equal to the previous layer
  width so the article reservoir generator uses an identity inter-layer state
  map.
- `glofas_median_response_surface_prepare.R` verifies a SHA-pinned p50 anchor
  and materializes either the reviewed 56-candidate alpha/rho/tau campaign or
  the explicit 20-candidate focused alpha/tau refinement. Generated launchers
  use 20 one-thread workers, run a two-block reservoir preflight before each VB
  fit, and invoke complete-batch ranking and guarded cleanup after the scheduler
  exits.
- `glofas_constrained_median_screen_orchestrate.sh` is the resumable runtime
  wrapper used by generated constrained-screen launchers. It records an atomic
  orchestration status and never launches full7 or promotes outputs.
- `glofas_constrained_median_screen_finalize.R` writes hash-bearing
  finalization status, persists a cleanup dry run before deletion, accepts fit
  completion and reservoir-rejection terminal markers, and preserves cleanup
  evidence across interrupted or repeated closeout attempts.
- `glofas_reservoir_preflight_gate.R` normalizes each sampler-free reservoir
  decision. `repair` proceeds with recorded warnings; `reject` becomes a
  terminal early-rejection marker and skips VB.
- `glofas_discrepancy_equivalence_audit.R` consumes only completed, hash-pinned
  retained GloFAS p50 fit/design objects and independently tests why distinct
  discrepancy reservoirs can produce nearly identical forecast paths. It
  loads one candidate at a time, writes compact evidence under an ignored
  output root, and fails before writing `DIAGNOSTIC_COMPLETE.txt` if any
  artifact, cache, alignment, parity, identity, score, or transition contract
  fails. It does not fit, launch, promote, clean, or edit article outputs.

```sh
Rscript application/scripts/glofas_discrepancy_equivalence_audit.R \
  --runtime_root /data/jaguir26/local/src/Article-Q-DESN---Version-2/local_trackers/runtime_configs/glofas_richer_discrepancy_initial_20260827 \
  --output_root local_trackers/runtime_configs/glofas_discrepancy_equivalence_audit_20260827
```
- `glofas_discrepancy_transition_information_audit.R` consumes the completed
  grouped-RHS decision and selected retained p50 bundles. It verifies the
  historical one-step and future static-origin contracts, measures future
  reference/discrepancy design overlap, produces explicitly non-promotable
  no-refit transition counterfactuals, audits issued versus realized-future
  information, and writes a launch-locked screening registry. It never changes
  the fitter or starts a model.

```sh
Rscript application/scripts/glofas_discrepancy_transition_information_audit.R \
  --source_root /absolute/path/to/glofas_discrepancy_grouped_rhs_stage_a_20260828 \
  --output_root local_trackers/runtime_configs/glofas_discrepancy_transition_information_audit_20260828
```
- `03_collect_reservoir_screening_shards.R` merges parallel
  `03_screen_reservoir_candidate_grid.R` shard outputs and writes ranked local
  summaries for selecting candidates after a background screening campaign.
- `03_prepare_diverse_reservoir_pilot_batch_20260525.R`,
  `03_validate_diverse_reservoir_pilot_batch_20260525.R`, and
  `03_summarize_diverse_reservoir_pilot_readiness_20260525.R` prepare and
  validate the current eight-candidate diverse reservoir batch without
  entering `03_fit_models.R`. They are configuration and design gates only.
- Any configuration with `execution.final_launch.enabled: true` must pass
  `--confirm_final_launch true` before `run_all.R` or `03_fit_models.R` can
  enter the fit stage.
- Multi-quantile application synthesis is prepared in two steps. First,
  `10_prepare_glofas_multiquantile_launch.R` writes ignored per-quantile
  runtime configs and manifests under `local_trackers/runtime_configs/`;
  it does not launch fits. Second,
  `10_synthesize_glofas_quantile_runs.R` consumes completed per-quantile
  runs, combines their prediction tables by shared `model_id`, applies
  monotone quantile synthesis, scores check loss, interval score, and
  finite-grid aCRPS, and writes manuscript-facing figures and provenance.
  This keeps expensive fitting separate from article-facing synthesis.
- `11_evaluate_glofas_hybrid_synthesis.R` is a no-refit diagnostic layer for
  completed multi-quantile synthesis runs. It builds predeclared raw/Q-DESN
  hybrid candidates, reapplies monotone synthesis, reports both independent
  and monotone check loss, writes crossing and isotonic-adjustment diagnostics,
  and creates comparison figures. Its outputs are decision evidence only until
  an explicit promotion step is approved.
- `12_make_glofas_multiquantile_diagnostic_figures.R` is a no-refit plotting
  pass for completed multi-quantile application runs. It reads the saved
  per-quantile VB fit objects and completed synthesis tables, then writes ELBO
  traces, parameter-change traces, convergence/runtime summaries, and
  side-by-side raw/all-Q-DESN/hybrid quantile-path diagnostics.
- `13_make_glofas_pre_cutoff_quantile_history.R` is a no-refit retrospective
  diagnostic. It reads the saved per-quantile VB fit and design objects,
  computes fitted Q-DESN quantile paths for the last pre-cutoff history window,
  and plots those dynamics against the USGS reference path.
- `14_debug_glofas_forecast_quantile_collapse.R` is a no-refit forecast
  debugging bundle for completed multi-quantile application runs. It compares
  fitted-history and forecast linearization designs, checks the posterior-draw
  identity `q_y_draw = q_g_draw - d_g_draw`, summarizes component paths,
  diagnoses cross-quantile crossings and spread collapse, and writes a compact
  readiness report plus diagnostic figures. It is designed for debugging
  forecast construction, not for selecting a final promoted result by itself.
- `15_audit_glofas_forecast_contract.R` is the deeper no-refit forecast
  contract audit. It maps the latent-path forecast contract, verifies
  date/horizon and two-block beta/alpha alignment, compares saved
  first-order future designs with exact no-Jacobian feature rebuilds,
  decomposes component-level crossings, audits reservoir-state shift, and
  writes candidate-fix readiness evidence. Exact draw-subset rebuilds are
  intentionally configurable because they are substantially more expensive
  than ordinary plotting diagnostics.
- `16_audit_glofas_synthesis_and_readout_blocks.R` is a no-refit synthesis
  and readout-block audit. It decomposes forecast-window feature shift by
  beta and alpha readout block, scores diagnostic block-zeroing ablations, and
  stress-tests draw-index-aligned post-hoc monotone synthesis. It does not
  alter independently fitted quantile models.
- `17_prepare_glofas_readout_refinement_gate.R` prepares ignored local
  p05/p50/p95 readout-refinement gate configs and a tmux launcher. It does
  not launch fits; review the generated candidate and launch manifests before
  any explicit launch.
- `18_make_glofas_readout_gate_diagnostic_figures.R` is a no-refit plotting
  pass for completed readout-refinement gates. It writes ELBO traces,
  parameter-change traces, convergence summaries, and independent/monotone
  synthesized quantile-path figures around the cutoff for every candidate.
- `19_prepare_glofas_reservoir_only_full7_launch.R` prepares ignored local
  seven-quantile runtime configs for the selected `reservoir_only_m360`
  GloFAS specification. It preserves the gate-winning reservoir-only readout
  contract, writes launch and synthesis manifests, and emits tmux/synthesis
  shell scripts for explicit execution.
- `20_make_glofas_reservoir_only_full7_diagnostic_figures.R` is a no-refit
  plotting and audit pass for the selected reservoir-only full-seven GloFAS
  run. It consumes the completed per-quantile fits plus synthesis tables and
  writes VB traces, score comparisons, interval diagnostics, synthesized
  quantile paths, component-path figures, and crossing-adjustment diagnostics.
- The cancelled run id
  `latent_path_main_al_vb_n1000_m360_20260515_024133` is blocked and should
  never be reused.
- `run_all.R` refuses to reuse a nonempty run directory unless
  `--allow_existing_run_dir true` is supplied for an intentional resume.

The current package-backed fitting gate is the AL-MCMC pilot:

```sh
Rscript application/scripts/03_fit_models.R \
  --config application/config/glofas_discrepancy_al_mcmc_pilot.yaml
```

This pilot writes the discrepancy design, fitted object, fit manifest, and fit
status for one median GloFAS discrepancy model. It should pass before the
article workflow treats larger exAL or VB-LD rows as launchable; unsupported
rows still fail closed at the fit stage.
Prediction rows are written under an explicit forecast contract. For the
current pilot, `prediction_quantiles.csv` records
`pilot_origin_state_glofas_quantile_minus_discrepancy`, together with
`q_g_hat`, `d_g_hat`, `qhat`, the contract version, and the discrepancy feature
strategy. The scoring stage verifies the identity `qhat = q_g_hat - d_g_hat`
for discrepancy rows before computing check loss. This is a point bridge. The
final Bayesian prediction contract must write matched posterior draws satisfying
`q_y_draw = q_g_draw - d_g_draw` in
`tables/posterior_draw_predictions.csv`, with any point summaries computed
afterward.

The posterior-draw dry run is available through:

```sh
RUN_ID=posterior_draw_dryrun_YYYYMMDD
Rscript application/scripts/run_all.R \
  --config application/config/glofas_discrepancy_posterior_draw_dryrun.yaml \
  --run_id "$RUN_ID" \
  --preflight true
```

This is a real small fit, not a sampler-free dry run.

This run writes matched posterior draws for `q_g_draw`, `d_g_draw`, and
`q_y_draw` using `q_g_source = ensemble_bayesian_bootstrap_quantile` and
`discrepancy_feature_strategy = horizon_indexed_origin_state`. The usual
`prediction_quantiles.csv` table is then a posterior-mean summary derived from
the draw table so that the scoring scripts can run without changing their
interface.

The companion AL-VB posterior-draw dry run uses the same contract and a small
DESN:

```sh
RUN_ID=vb_posterior_draw_dryrun_YYYYMMDD
Rscript application/scripts/run_all.R \
  --config application/config/glofas_discrepancy_vb_posterior_draw_dryrun.yaml \
  --run_id "$RUN_ID" \
  --preflight true
```

This is a real small fit, not a sampler-free dry run.

This run is the article-side gate for the approximate posterior draws returned
by the AL-VB discrepancy fitter. It should pass before the larger Dec. 25 VB
profile is used for real-data analysis.

The first diagnostic scientific pilot uses:

```sh
RUN_ID=mcmc_diagnostic_dec25_YYYYMMDD
Rscript application/scripts/run_all.R \
  --config application/config/glofas_discrepancy_mcmc_diagnostic_dec25.yaml \
  --run_id "$RUN_ID" \
  --preflight true
```

This is a real diagnostic fit, not a sampler-free dry run.

This pilot fits raw GloFAS and Q-DESN discrepancy rows at levels 0.10, 0.50,
and 0.90. It writes fit diagnostics, posterior-draw checks, score tables, and
model diagnostic figures. It is intended for inspection before a full
application campaign, not as the final manuscript run.

The Dec. 25 long-history large-specification gate uses:

```sh
RUN_ID=long_history_dec25_input_gate_YYYYMMDD
Rscript application/scripts/run_input_design_gate.R \
  --config application/config/glofas_discrepancy_mcmc_large_dec25.yaml \
  --cutoff_id dec25_2022 \
  --run_id "$RUN_ID" \
  --design_fit_id qdesn_discrepancy_rhs_al_mcmc_large_p50
```

This sequence verifies the long-history GloFAS retrospective, registers the
materialized bundle, rebuilds the panel, and checks the large reservoir design
without launching MCMC. Omit `--design_fit_id` to build designs for every
enabled Q-DESN row.
For the current large Dec. 25 profiles, the panel stage also materializes the
model covariate timeline. It uses only `ppt` and `soil`, tags retrospective
realized and forecast-blended rows, and stores the timeline as an attribute on
`application_panel.rds`. The origin-state bridge profiles keep direct
covariate-lag and direct streamflow-lag blocks disabled in the readout. The
latent-path profiles use the same timeline inside the recursive reservoir
input, with future response lags supplied by the latent USGS path and future
`ppt` and `soil` lags supplied by the deterministic blended-forecast covariate
timeline.

The companion VB profile uses the same gate:

```sh
RUN_ID=vb_large_dec25_input_gate_YYYYMMDD
Rscript application/scripts/run_input_design_gate.R \
  --config application/config/glofas_discrepancy_vb_large_dec25.yaml \
  --cutoff_id dec25_2022 \
  --run_id "$RUN_ID" \
  --design_fit_id qdesn_discrepancy_rhs_al_vb_large_p50
```

This gate checks the same source lineage and design matrix as the MCMC profile
and records the engine inference-support report. The fit stage is stricter:
`03_fit_models.R` must see the pinned shared 1.0.0 engine source and the
article-side latent-path `AL + VB` support before launching required VB rows.
Use a small article-side VB dry run before any large real-data launch.

For the latent-path ensemble-likelihood profile, run the structure profiler
before any manuscript-scale VB launch:

```sh
RUN_ID=latent_path_covaware_full_vb_safe_profile_YYYYMMDD
Rscript application/scripts/03_profile_latent_path_al_vb.R \
  --config application/config/glofas_latent_path_al_vb_dec25_full.yaml \
  --run_id "$RUN_ID" \
  --future_laplace true \
  --save_design false
```

The profiler writes dense-covariance memory estimates and skips heavy dense
future-row moment updates by default when the estimated storage exceeds the
configured limit. The current Dec. 25 covariate-aware profile is held until the
future-row moment update is streamed or otherwise structured.

The right-sized latent-path micro-pilot is the end-to-end gate between the
two-horizon smoke and the large median-only pilot:

```sh
RUN_ID=latent_path_micro_pilot_1p0p0_YYYYMMDD_HHMMSS
Rscript application/scripts/run_input_design_gate.R \
  --config application/config/glofas_latent_path_al_vb_dec25_micro_pilot.yaml \
  --cutoff_id dec25_2022 \
  --run_id "${RUN_ID}_design_gate" \
  --design_fit_id qdesn_latent_path_rhs_al_vb_micro_pilot_p50

Rscript application/scripts/run_all.R \
  --config application/config/glofas_latent_path_al_vb_dec25_micro_pilot.yaml \
  --run_id "$RUN_ID" \
  --preflight true
```

This run uses real Dec. 25 inputs, seven forecast horizons, posterior-draw
prediction output, and the shared 1.0.0 engine source. It should pass cleanly
before the large latent-path pilot or main launch is attempted.

After the large VB design gate and synthetic VB checks pass, the median-only
large VB pilot can be run with:

```sh
RUN_ID=vb_large_dec25_p50_pilot_YYYYMMDD
Rscript application/scripts/run_all.R \
  --config application/config/glofas_discrepancy_vb_large_dec25_p50_pilot.yaml \
  --run_id "$RUN_ID" \
  --preflight true
```

This pilot fits only `p0 = 0.50` with the large DESN and RHS prior. It is the
first serious VB application fit, not a full three-quantile launch.

The main Dec. 25 latent-path AL-VB application launch is intentionally guarded.
Do not use this command for testing:

```sh
RUN_ID=latent_path_main_al_vb_n1000_m360_YYYYMMDD_HHMMSS
Rscript application/scripts/run_all.R \
  --config application/config/glofas_latent_path_al_vb_dec25_main.yaml \
  --run_id "$RUN_ID" \
  --preflight true \
  --confirm_final_launch true
```

The command above starts the real fit. Run the safe input/design gate, design
checker, profiler, and test suite first.

Completed posterior-draw runs can be post-processed without refitting:

```sh
Rscript application/scripts/07_post_analysis.R \
  --config application/config/glofas_discrepancy_vb_large_dec25_p50_pilot.yaml \
  --run_id vb_large_dec25_p50_pilot_20260512_142839
```

The post-analysis stage writes posterior summaries for the fitted USGS
quantile path, the GloFAS discrepancy path, source-specific scale parameters,
method-aware diagnostics, coefficient forest plots, and forecast-window
metrics. It uses the posterior-draw identity
`q_y_draw = q_g_draw - d_g_draw`; retrospective discrepancy diagnostics use
`GloFAS - USGS` to match that sign convention. When
`post_analysis.run_after_outputs: true` is set, `run_all.R` executes this stage
after `05_make_outputs.R`.

Workflow stages:

- `00_register_input_bundle.R`
- `00_materialize_from_source_registry.R`
- `00_audit_glofas_retrospective_history.R`
- `00_audit_generated_artifacts.R`
- `00_check_inputs.R`
- `00_audit_input_bundle.R`
- `01_build_panel.R`
- `02_make_input_figures.R`
- `03_check_model_design.R`
- `03_fit_models.R`
- `04_score_models.R`
- `05_make_outputs.R`
- `06_preflight_launch.R`
- `07_post_analysis.R`
- `08_promote_application_outputs.R`
- `10_prepare_glofas_multiquantile_launch.R`
- `10_synthesize_glofas_quantile_runs.R`
- `11_evaluate_glofas_hybrid_synthesis.R`
- `12_make_glofas_multiquantile_diagnostic_figures.R`
- `13_make_glofas_pre_cutoff_quantile_history.R`
- `14_debug_glofas_forecast_quantile_collapse.R`
- `15_audit_glofas_forecast_contract.R`
- `run_input_design_gate.R`
- `run_all.R`

Each script should write its stage status into the current run directory.
The registration stage is usually run when a new local input bundle is placed
under `application/data_local/`; `run_all.R` assumes that registration has
already produced `application/manifests/input_manifest.csv`.

## GloFAS Fit-Recovery Transition Audit

The fit-recovery workflow compares discrepancy transitions without opening the
sealed 2022-12-25 application cutoff. Prepare a one-candidate, four-cutoff base
with `glofas_fit_recovery_blocked_prepare.R`, then materialize the paired
recursive and persistence-anchored p50 fits with
`glofas_fit_recovery_transition_prepare.R`. The generic bounded scheduler runs
one single-threaded fit per pinned core. The watcher uses
`glofas_fit_recovery_transition_finalize.R`, which first applies the shared
technical and scientific portability gates and then ranks candidates by the
worst primary GloFAS-v3.1 cutoff before mean loss.

The 2021-01-23 GloFAS-v2.1 replay is reported as a source-vintage sensitivity
check and is not pooled silently with the three primary v3.1 cutoffs. All four
replays use explicitly oracle-realized future precipitation and soil moisture,
so they diagnose portability but do not represent operational forecast skill.
The finalizer never starts a seven-quantile run automatically.

## GloFAS Full-Quantile Scientific Audit

`glofas_fit_recovery_full7_scientific_audit.R` closes out a completed
seven-quantile fit on observed history before any promotion decision. It
recomputes the grid-score approximation on both the modeled `log1p` scale and
the original streamflow scale, aligns available historical comparators to the
exact common date grid, audits upper-tail scale and discrepancy support, and
uses the retained p95 fit/design only for two-block readout attribution. The
script writes hashed evidence manifests and either `PROMOTION_BLOCKED.txt` or
`ELIGIBLE_FOR_HUMAN_REVIEW.txt`; neither outcome changes article files.

When the audit isolates a p95 readout failure,
`glofas_fit_recovery_p95_readout_repair_prepare.R` materializes the declared
cold-start candidate set. The feature-ablation candidates keep precipitation
and soil moisture in each reservoir input vector and remove them only from the
direct readout skip block. Run the resulting manifest with the bounded generic
scheduler and use `glofas_fit_recovery_p95_readout_repair_finalize.R` through
the allowlisted watcher. The p95 finalizer ranks only candidates passing
technical, identity, physical-tail, and discrepancy-support gates on common
pre-cutoff dates. It can authorize human review and historical pseudo-cutoff
replay, but never launches full7, promotes outputs, or edits the article.

If the readout fit remains sensitive to early RHS shrinkage updates,
`glofas_fit_recovery_p95_tau_warmup_prepare.R` snapshots the immutable p95
control inputs and materializes the controlled `k=25` and `k=50` global-scale
warmup fits. Only the shared and discrepancy global `tau`/`xi` updates are
frozen; coefficients and local scales continue updating. The paired finalizer
verifies the exact requested/effective release iteration before applying the
same pre-cutoff technical and scientific gates. It also writes global-scale,
coefficient-norm, objective, and parameter-change traces. This sensitivity
stage cannot launch full7 or promote an application result automatically.

## Artifact Lifecycle

The application has a three-layer artifact contract:

```text
application/runs/<run_id>              complete local run archive
application/outputs/generated/<run_id> generated-output staging
tables/ and figures/                   tracked article-facing outputs
```

Scripts through `04_score_models.R` write run-private artifacts under
`application/runs/<run_id>/`. `05_make_outputs.R` writes only storage-light
generated-output candidates under `application/outputs/generated/<run_id>/`.
Most post-fit diagnostic figures are not in that staging directory; they are
written by `07_post_analysis.R` under
`application/runs/<run_id>/figures/post_fit_analysis/`.

Only `08_promote_application_outputs.R` should copy application outputs into
tracked article paths. For final manuscript promotion, the script refuses a
final-launch config that is ignored by git unless
`--allow_ignored_config true` is supplied. The preferred route is to copy the
selected final config into `application/config/` before promotion.

Generated-artifact cleanup is report-only unless a deletion step is explicitly
approved:

```sh
Rscript application/scripts/00_audit_generated_artifacts.R \
  --config application/config/glofas_latent_path_al_vb_dec25_main.yaml \
  --output application/runs/local_audits/generated_artifact_inventory_YYYYMMDD.csv
```

This inventory reports generated `.rds`, `.rda`, `.RData`, and large local
artifacts under ignored application output roots. It does not remove files.

Constrained p50 campaigns have separate strict and forensic closeout paths.
`glofas_constrained_median_screen_resume.sh` retries only failed candidates;
`glofas_p50_structural_closeout_audit.R` performs the paired no-refit
uncertainty audit after strict completion; and
`glofas_reservoir_preflight_policy_audit.R` calibrates a prospective screening
policy without changing recorded decisions. See
`docs/implementation_notes/glofas_structural_closeout_20260823.md` for the
complete gate and retention contract.
`glofas_p50_structural_closeout_watch.py` may supervise a long selective replay:
it waits for a successful resume, reruns strict closeout and both audits, and
cleans only nonprotected heavy artifacts when no cold, full7, or article gate
is active. It never launches a model or edits article files.
`glofas_screening_program_closeout.R` then verifies the cumulative four-phase
contract and writes a frozen decision under the ignored runtime tree. It does
not refit, cold-confirm, launch full7, or update article files.

The shared-reference-input discrepancy-prior sensitivity campaign is prepared
and launched with:

```sh
Rscript application/scripts/glofas_discrepancy_tau0_screen_prepare.R
Rscript application/scripts/glofas_discrepancy_tau0_screen_preflight.R
application/scripts/glofas_discrepancy_tau0_screen_launch.sh
```

This campaign reuses the completed discrepancy `tau0=0.1` cold fit, runs only
the new `0.3, 1, 3, 10` levels plus one `tau0=1` cold canary, and changes no
DESN geometry, inputs, readout membership, seeds, or shared RHS prior. The
preflight validates hashes, exact-design warm compatibility, and candidate-
specific prior reinitialization before any fit starts. The finalizer ranks
forecast-window p50 check loss and direct discrepancy error subject to the
frozen FR09 history guardrails. It cannot promote a fit, launch all seven
quantiles, change article files, or clean retained evidence.
For cleanup planning across runs, use the run-level inventory:

```sh
Rscript application/scripts/00_audit_generated_artifacts.R \
  --config application/config/glofas_latent_path_al_vb_dec25_d1n300_tau3em3_main1000.yaml \
  --inventory_level run \
  --output application/runs/local_audits/generated_run_artifact_inventory_YYYYMMDD.csv
```

The run-level inventory reports run size, heavy-object size, readiness status,
generated-output staging status, and whether a run has promoted outputs.

The prelaunch dry run should be executed before the final application launch:

```sh
RUN_ID=prelaunch_dryrun_YYYYMMDD
Rscript application/scripts/run_all.R \
  --config application/config/glofas_discrepancy_prelaunch_dryrun.yaml \
  --run_id "$RUN_ID" \
  --preflight true
```

The resulting `launch_readiness_report.csv` is a gate, not a manuscript result.
This prelaunch command still fits the configured small dry-run rows; it is not
a sampler-free check.

After a completed application run has passed required launch-readiness checks,
promote only storage-light article-facing outputs into the repository-level
`tables/` and `figures/` directories:

```sh
Rscript application/scripts/08_promote_application_outputs.R \
  --config application/config/glofas_latent_path_al_vb_dec25_main.yaml \
  --run_id latent_path_main_al_vb_n1000_m360_20260515_221729 \
  --output_slug latent_path_main_al_vb_n1000_m360_20260515_221729
```

The promotion script refuses runs with required readiness failures by default,
copies generated manuscript tables and PDFs, copies post-fit diagnostic tables
and figures, promotes storage-light provenance snapshots, and writes
`tables/glofas_application_promotion_manifest__*.csv` with source paths,
promoted paths, hashes, run id, config path, Article git SHA, and Q-DESN engine
SHA provenance. Heavy posterior draw tables stay in
`application/runs/<run_id>/tables/`.

After promotion, select exactly one promoted run as the current manuscript-facing
application output set:

```sh
Rscript application/scripts/09_select_application_outputs.R \
  --promotion_manifest tables/glofas_application_promotion_manifest__latent_path_d1n300_m100a092r097_tau3em3_main1000_20260523_160355.csv
```

This writes `tables/glofas_application_current_outputs.tex`,
`tables/glofas_application_current_score_summary.tex`,
`tables/glofas_application_current_score_summary.csv`, and
`tables/glofas_application_current_selection_manifest.csv`. The manuscript
uses these current-output aliases instead of hard-coding run-specific promoted
file names. To replace the application run later, promote the new run and
regenerate the current-output registry from its promotion manifest.

The corrected seven-level JOINT comparison has one phase-aware entry point:

```sh
application/scripts/launch_joint_qdesn_corrected_article_comparison.sh --preflight
JOINT_ARTICLE_CONFIRMATION_ALLOW_PRODUCTION=VB \
  application/scripts/launch_joint_qdesn_corrected_article_comparison.sh --launch-vb
JOINT_ARTICLE_CONFIRMATION_ALLOW_PRODUCTION=MCMC \
  application/scripts/launch_joint_qdesn_corrected_article_comparison.sh --launch-mcmc
application/scripts/launch_joint_qdesn_corrected_article_comparison.sh --finalize-score
```

Run these commands only from the synchronized corrected JOINT branch on Jerez.
The preflight creates no fitted result. The two production phases require
distinct environment authorizations, enforce the 50-worker ceiling and
one-thread policy, and cannot reuse the historical Jerez runtime. Final score
materialization is unavailable until all 160 workers and all posterior-target
hash gates pass.

The isolated Muscat adaptation uses:

```sh
application/scripts/launch_joint_qdesn_corrected_article_comparison_muscat.sh --preflight
```

Every v3 R invocation is pinned with `taskset -c 0-24`; VB and MCMC retain
separate phase authorizations and a maximum of 25 single-thread workers. The
preflight fails before creating its runtime unless the effective affinity maps
to 25 distinct physical cores and all competing PriceFM, GloFAS, Phase182,
historical JOINT, and corrected JOINT processes are absent.

When Muscat is intentionally shared with the frozen PriceFM R97 shard and
GloFAS Part 4 continuation, use the v4 launcher from its dedicated branch:

```sh
JOINT_ARTICLE_CONFIRMATION_CAPACITY_APPROVED=MUSCAT_11_PHYSICAL_SHARED \
  application/scripts/launch_joint_qdesn_corrected_article_comparison_muscat_11core.sh --run-all
```

The launcher pins every R process to `1-9,16,24`, caps both queues at 11
single-thread workers, runs preflight before VB, requires all 136 VB components
before MCMC, requires all 160 MCMC workers before score finalization, and keeps
the runtime ignored. Its shared-capacity preflight proves the non-overlapping
11/20/1 physical-core allocation and permits only the exact audited PriceFM and
GloFAS process families.

The recursive mean-design JOINT forecast lane is launched only from its
dedicated Jerez branch with:

```sh
JOINT_RECURSIVE_MEAN_ALLOW_PRODUCTION=JEREZ_8_PHYSICAL \
JOINT_RECURSIVE_MEAN_CPU_LIST=<eight-audited-logical-cpus> \
  application/scripts/launch_joint_qdesn_recursive_mean_forecast.sh --run-all
```

The launcher verifies the transferred corrected-v4 runtime, freezes recursive
DGP oracle banks, runs three design-class sentinels, and then processes all 64
VB/MCMC forecast reconstructions through an eight-slot affinity queue.
Set `JOINT_RECURSIVE_MEAN_CONTRACT` and
`JOINT_RECURSIVE_MEAN_RUNTIME_ROOT` explicitly for the v2 recovery campaign;
the detached controller propagates and records the selected contract.

The post-Search-II GloFAS integrity correction is deliberately narrower than a
new screen. `409_seal_glofas_post_search2_evidence.py` hashes the completed r8
and Part 4 evidence without modifying it. `410_prepare_*`, `411_launch_*`, and
`412_check_*` prepare, execute, and certify exactly 19 affected quantile fits
and their 19 forecasts under fixed 200/200 iterations, a 20-iteration beta
freeze, exact tau-keyed warm starts, and three terminal full-state checks.
`413_launch_glofas_part4_joint_continuation.py` separately runs hash-chained
five-sweep continuation batches for the two Part 4 joint fits, capped at 20
cumulative outer sweeps. It can create a new immutable controller contract from
a completed external checkpoint through paired `--resume-fit-path` and
`--resume-trace-path` arguments; specifying only one fails closed.
`420_guard_glofas_part4_checkpoint_handoff.py` can retire an exact frozen
controller process group only after its active worker writes a complete,
hashable checkpoint, preventing an automatic superseded batch from starting.
`414_run_glofas_forecast_operator_diagnostics.R` and
`415_run_glofas_discrepancy_predictability_audit.R` are no-refit diagnostics;
their outputs cannot be promoted as forecast authority.

Search III uses scripts `427`-`432`. The preparer freezes shared leakage-safe
packets and creates one immutable runtime per stage; workers `428`/`429` fit
and score one cell; `430` enforces one thread per worker; `431` withholds the
confirmation aggregate until all 432 cells close; and `432` executes the full
Ridge A/B/guardrail, RHS-prior, RHS-architecture, and confirmation DAG. The
controller waits for the preceding GloFAS closeout and a live resource gate
before starting at most 20 Muscat workers.

Strict closeout remains the default. When an audited overlap is scientifically
independent and resources have been verified, `432` accepts
`--allow-compatible-closeout-overlap`. That mode admits only one exact Part 4
joint-exAL continuation worker paired with its known tmux session; any AL or
quantile worker, extra matching process, unpaired session, or unknown closeout
activity still fails closed. `--max-total-workers` separately caps Search III
plus the admitted worker against physical CPU cores, memory, disk, and load.

The follow-on certification restart is a separate, minimal campaign.
`416_prepare_glofas_quantile_certification_restart.py` audits and hash-binds
only the nine iteration-200 fits lacking a terminal certificate.
`417_run_glofas_quantile_certification_restart.R` performs one same-target
200-sweep restart segment, `418_launch_*` gates each replacement forecast on a
fit-specific `.certified` marker, and `419_check_*` distinguishes completed,
certified, blocked, pending, and failed states. Preparation does not launch the
campaign; execution remains an explicit operator decision.

Exact follow-on segments use `423_run_glofas_quantile_certification_continuation.R`
with the manifest-driven `424_launch_*` scheduler and `425_check_*` artifact
checker. The runner accepts only complete exact-state sources whose cumulative
iteration count is a positive multiple of 200; each job freezes its own source
and target counts. `426_prepare_glofas_quantile_selective_continuation.py`
prepares the narrow mixed-source campaign: Part 2 independent AL tails continue
from 600 to 800, while the contracting Part 1/2 joint exAL fits continue from
400 to 600. It deliberately excludes joint AL fits and launches a forecast only
after the corresponding fit writes a terminal `.certified` marker.

The post-Search-III root-cause lane is narrower still.
`435_audit_glofas_quantile_root_cause.R` hashes and diagnoses terminal Part 1-4
joint fits without refitting them, separates bookkeeping movement from
inferential RHS movement, and validates the bounded RHS solver on retained Part
4 states. `437_check_glofas_quantile_root_cause_audit.py` independently verifies
the manifests, adopted geometries, issue classifications, and real-state solver
gate. `436_prepare_glofas_part1_joint_al_semantic_confirmation.py` prepares
exactly one geometry-compatible Part 1 joint-AL continuation from 400 to 600
iterations. It reuses the generic `423`-`425` runner, scheduler, and checker,
creates no forecast job, and rejects incomplete checkpoints, prior drift,
discontinuous traces, or hash mismatches.
The 600-iteration confirmation completed with stable coefficients and paths but
missed the semantic certificate because the coupled RHS state remained above
tolerance. `438_prepare_glofas_part1_joint_al_final_confirmation.py` therefore
authorizes at most one final exact-state continuation from 600 to 800. Its
fail-closed trend gate requires monotone terminal contraction and records an
explicit hard quarantine at 800 if the fit remains uncertified. The final lane
also writes the RHS block, component, and coordinate controlling each update;
it never creates a forecast job.

The historical controllers above are retained for reproducibility, not for a
new production launch. The completed Search III dependency closure is prepared
and checked by `439_prepare_glofas_search3_dependency_closure.py` and
`440_launch_glofas_search3_dependency_closure.py`. The separate
`440_audit_glofas_part4_exal_terminal.R` and scripts `441`-`444` audit the
corrected exAL local-state and quadrature certificate. The two distinct `440`
paths are intentional frozen source filenames; neither replaces the other.

`445_build_glofas_search3_final_closeout.R` and
`446_check_glofas_search3_final_closeout.R` assemble and independently verify
the completed Part 1-4 evidence. Their authority has strictly converged Joint
AL and Joint exAL comparators, a Part 2 no-score boundary, and a descriptive
seven-family issued-window comparison. Article integration may check and
project this frozen evidence, but must not execute a screen, fit, continuation,
forecast, or calibration worker.

`449_build_glofas_search3_promotion_reconciliation.R` and
`450_check_glofas_search3_promotion_reconciliation.R` supersede the rejected
November same-family article packet without modifying the article. They
authenticate the bounded global-path root-cause decision, rebuild the Search
III projection in an isolated ignored tree, require byte identity with its
reviewed assets, seal hash-rebound Normal-RHS driver banks, and create the
coordinator replacement map and handoff. They never fit, forecast, score raw
future truth, switch tracked aliases, or publish to Overleaf.

`451_build_glofas_part4_corrected_target_qualification.R` and
`452_check_glofas_part4_corrected_target_qualification.R` qualify the completed
October coherent Normal-driver target against the rejected November same-family
target before any integration. The builder authenticates all 18 retained fits,
the exact 4.0 GB design hash, target manifests, convergence gates, source
lineage, scores, and paths. It produces an ignored evidence packet and PDF;
it never fits, selects, changes article aliases, or publishes.

`453_build_glofas_part4_hybrid_authority_handoff.R` and
`454_check_glofas_part4_hybrid_authority_handoff.R` build and verify the final
compact coordinator transaction. They retain Search III Parts 1-3, project the
qualified October Part 4 result, and exclude the rejected November display
layer without editing the live article or selecting from the protected window.

`455_build_glofas_final_scientific_acceptance.R` and
`456_check_glofas_final_scientific_acceptance.R` add the fail-closed scientific
acceptance boundary required before controlled promotion. They join the
structural root-cause decision, coherent recursive-driver audit, corrected
Part 4 qualification, frozen Parts 1--3 scores and exact committed article
payload. The packet distinguishes weaker valid exAL results from inference
failures and keeps the unavailable Part 2 post-cutoff retrospective score
explicitly not evaluable. These scripts never fit or retune a model.

`457`--`460` implement and diagnose the bounded Part 1/2 recursive
quantile-mixture alternative. `461_run_glofas_part3_recursive_qmix.R` extends
that mechanism to matched two-component Part 3 paths. `462` prepares a new,
non-overwriting Part 4 runtime whose future-USGS prior is moment-matched from
the 500-path Part 3 joint-AL bank, and `463` launches only the 16 quantile jobs
under the original dependency graph. The accepted Normal models and article
authority are never rerun or replaced by this protected alternative lane.
