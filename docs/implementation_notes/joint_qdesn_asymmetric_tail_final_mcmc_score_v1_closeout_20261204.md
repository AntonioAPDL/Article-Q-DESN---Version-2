# Asymmetric-Tail Final MCMC and Score Closeout

Date: 2026-12-04

## Terminal state

This lane completed the frozen seven-level `asymmetric_laplace_tail` packet:
12 fresh MCMC chains, 8 DGP-oracle shards, and 8 VB/MCMC score cells. No
worker failed or was reused. The terminal state is
`ASYMMETRIC_TAIL_FINAL_SCORE_COMPLETE_NOT_INTEGRATED`.

This is a scenario-complete scientific candidate. It does not authorize an
article edit, scenario-by-scenario merge, `main` update, dense-grid fit, or
Overleaf publication. The combined eight-scenario packet remains the only
appropriate integration boundary.

## Frozen identities

| Item | Frozen value |
|---|---|
| Scientific branch | `work/joint-qdesn-asymmetric-tail-r1a-v1-20261203` |
| Scientific HEAD | `4fae1006d8b67622c61853e05d085e8fb32e0165` |
| Final-VB branch | `work/joint-qdesn-asymmetric-tail-final-vb-v1-20261204` |
| Final-VB HEAD | `f8cc18eff6ada2f41358f7ae9a07229e65a24a93` |
| MCMC/score branch | `work/joint-qdesn-asymmetric-tail-final-mcmc-score-v1-20261204` |
| Production control commit | `65c8c1fe6ccee70a121b892daea88f4d3ca74a9b` |
| Runtime root | `local_trackers/joint_qdesn_asymmetric_tail_final_mcmc_score_v1_20261204` |
| Pinned runtime | R 4.6.0, one numerical thread per worker |

The launcher verified clean, pushed, synchronized source worktrees at the
exact frozen commits. It used 11 distinct physical cores, left 6 physical
cores reserved, and recorded 201 GiB free `/data` space and 417 GiB available
memory. Production ran from `2026-12-04T22:12:34Z` to approximately
`2026-12-05T00:11:58Z`.

## Preserved scientific contract

- 1,300 development observations and 990 complete rolling-origin evaluation
  rows;
- teacher forcing between origins and recursive propagation within each
  30-step origin;
- posterior-predictive-mixture feedback;
- seven quantiles at `0.05, 0.10, 0.25, 0.50, 0.75, 0.90, 0.95`;
- trapezoidal aCRPS weights `0.025, 0.100, 0.200, 0.250, 0.200, 0.100, 0.025`;
- independent product-posterior coupling per quantile and native joint rows;
- intercept plus all reservoir layers in the readout, with no raw input term;
- `tau0 = 1e6`, learned slab variance, and the frozen selected architecture;
- direct positive-unbounded inverse-gamma AL scale updates;
- exact M0 exAL updates;
- DGP-integrated finite-grid aCRPS as the primary forecast score;
- oracle quantile-path MAE/RMSE retained only as recovery diagnostics.

The VB-derived slab value `0.294623327747991` remained an initialization, not
part of the posterior target. Target, sampler-control, and initialization
hashes were recorded separately. Every beta block was updated on every MCMC
sweep.

## Execution health

| Stage | Expected | Completed | Failed | Remaining |
|---|---:|---:|---:|---:|
| MCMC chains | 12 | 12 | 0 | 0 |
| DGP-oracle shards | 8 | 8 | 0 | 0 |
| Score cells | 8 | 8 | 0 | 0 |
| Total worker units | 28 | 28 | 0 | 0 |

AL retained 750 draws per chain after 2,000 iterations, 500 burn-in
iterations, and thinning by 2. exAL retained 1,500 draws per chain after
4,000 iterations, 1,000 burn-in iterations, and thinning by 2. All draws were
finite. No worker warning, precision repair, bounded-scale update, protected
row load during fitting, or protected-score computation during fitting was
observed.

The DGP oracle used 32,768 simulated paths. Its split-half relative difference
was `0.000164805`, below the frozen `0.003` tolerance. Its horizon-one
empirical-to-analytic relative difference was `0.000478747`, below the frozen
`0.01` tolerance.

## Final forecast scores

The table reports posterior DGP-integrated aCRPS. Lower is better.

| Inference | Model | Mean | Median | 95% interval | Width | Canonical action |
|---|---|---:|---:|---:|---:|---:|
| VB | Independent AL | 0.365772 | 0.365760 | [0.365285, 0.366341] | 0.001055 | 0.363402 |
| VB | Joint AL | **0.365748** | 0.365752 | [0.365201, 0.366348] | 0.001147 | 0.363231 |
| VB | Independent exAL | 0.369245 | 0.369220 | [0.368663, 0.369950] | 0.001287 | 0.367404 |
| VB | Joint exAL | 0.369606 | 0.369620 | [0.368995, 0.370195] | 0.001201 | 0.367838 |
| MCMC | Independent AL | 0.365904 | 0.365920 | [0.364969, 0.366850] | 0.001881 | 0.363206 |
| MCMC | Joint AL | **0.365835** | 0.365830 | [0.364738, 0.367143] | 0.002405 | 0.363219 |
| MCMC | Independent exAL | 0.367455 | 0.367432 | [0.366061, 0.369061] | 0.003001 | 0.365253 |
| MCMC | Joint exAL | 0.367808 | 0.367819 | [0.366022, 0.369565] | 0.003544 | 0.365707 |

Joint AL is the numerical minimum for both VB and MCMC. These are descriptive
winners only. The joint-minus-independent mean contrasts are `-0.0000243`
for VB AL, `0.0003611` for VB exAL, `-0.0000682` for MCMC AL, and `0.0003532`
for MCMC exAL. All four marginal score intervals overlap. The packet therefore
does not establish formal predictive superiority or equivalence between joint
and independent fits.

AL is descriptively better than exAL under both inference methods. MCMC changes
the AL means by less than `0.00014` relative to VB and improves each exAL mean
by about `0.00179`. This supports the exact-M0 continuation without turning
the AL/exAL comparison into a formal significance claim.

## Recovery and coherence diagnostics

| MCMC model | Forecast oracle MAE | Fit oracle MAE mean | Canonical raw crossings | Contract crossings |
|---|---:|---:|---:|---:|
| Independent AL | 0.079295 | 0.075347 | 0 | 0 |
| Joint AL | **0.076621** | **0.067730** | 0 | 0 |
| Independent exAL | 0.128135 | 0.097180 | 0 | 0 |
| Joint exAL | 0.131790 | 0.096977 | 0 | 0 |

All reported canonical actions are noncrossing before and after the monotone
contract. Posterior fit draws contain small raw-crossing counts, but the
maximum fit contract crossing count is zero for every model. These are
coherence diagnostics, not the forecast-selection criterion.

Score rank R-hat values are `1.0020`, `0.9867`, `1.0338`, and `0.9949` for
independent AL, joint AL, independent exAL, and joint exAL, respectively.
The corresponding maximum quantile-functional R-hat values are `1.0414`,
`1.0611`, `1.0541`, and `1.0516`. No model triggered the predeclared
functional-review gate. Scalar mixing remains review evidence rather than an
automatic rejection rule.

## Descriptive historical comparison

The tracked pure-DESN v2 reference table is
`tables/joint_qdesn_pure_desn_v2_forecast_score_summary.csv`, SHA-256
`9dacd530801674de5baa32624b38225dbb35ef1f3424548b34519b8fa78c16f0`.
This is a descriptive comparison, not hash-perfect supersession evidence,
because the selected architecture, prior treatment, and forecast packet are
not identical.

| MCMC model | Reference mean | New mean | Mean reduction | Reference width | New width | Width reduction |
|---|---:|---:|---:|---:|---:|---:|
| Independent AL | 0.415977 | 0.365904 | 12.04% | 0.052507 | 0.001881 | 96.42% |
| Joint AL | 0.380476 | 0.365835 | 3.85% | 0.027987 | 0.002405 | 91.41% |
| Independent exAL | 0.432277 | 0.367455 | 15.00% | 0.068572 | 0.003001 | 95.62% |
| Joint exAL | 0.373684 | 0.367808 | 1.57% | 0.018228 | 0.003544 | 80.56% |

The new packet improves the mean score for all four models and removes the
previously concerning score-interval overspread. The small residual width
differences between joint and independent fits are not pathological: joint is
about 28% wider for AL and 18% wider for exAL, but all widths are below
`0.00355` and all score functionals are stable.

## Reproducibility receipts

| Artifact | SHA-256 |
|---|---|
| Final score summary | `ffa14a7d4e63cbb84cd1779a0316bc763f7b00ca29ae2ba938956fd0f842a162` |
| Joint-independent contrasts | `e6e8a43a208479668f4acac5b2ce80353b4b53837c20bff198201b50fcfb7209` |
| MCMC functional diagnostics | `647e7f5ff20b0be5577283dadf744f921b482569f20871f2d61af459f9022263` |
| MCMC final manifest | `21ab06cf921457944087724bb689a68a47649750ca3d5b0bf2e5eba6295b9d58` |
| Oracle final manifest | `9ab3514dea3638e225181540925669a41e675d2bf6d10450d84183293e9b9842` |
| Score final manifest | `dd8d0e75729ae4c3ae0ba44207b3e3dc5244aab06150701297f0fec6fcddad54` |
| Final decision | `1e1203c9bad3efd32c072ad3c0688257c08b002e0c55d9e99d8278c14ccc0e88` |

All 28 worker artifact manifests were independently reverified: 180 listed
artifacts and 312,237,565 listed bytes matched their recorded sizes and
SHA-256 hashes. The three final manifests also matched every listed file.
The retained ignored runtime occupies approximately 641 MiB.

## Verification completed

- final MCMC/score focused test: 28 checks without production sources and 30
  checks against the frozen production sources;
- exact-additive source guard: 34 checks;
- AL unbounded-scale regression: pass;
- exact-M0 exAL recovery regression: pass;
- recursive DGP-oracle regression: pass;
- protected predictive-mixture regression: pass;
- final-VB regression: 20 checks;
- asymmetric-tail S1 regression: 16 checks;
- four-dispatch real-source smoke for independent/joint AL/exAL: pass;
- Bash syntax, R parsing, and `git diff --check`: pass;
- final runtime health: 28/28 complete, 0 failed, 0 remaining;
- source branch clean and synchronized before production: pass.

## Decision and next action

The asymmetric-tail packet is scientifically complete and should be retained
as the candidate for eventual all-scenario promotion. No additional tuning,
MCMC extension, forecast-policy experiment, or dense-grid fit is justified for
this scenario before the combined audit.

Do not integrate this lane separately. Freeze its branch and ignored runtime,
then begin the next case-specific campaign in the declared order:
`student_t_location_scale`. Apply the same fit-first architecture search,
protected rolling-origin validation, final four-cell VB fit, fresh compatible
MCMC, DGP-oracle score packet, and scenario closeout. After all eight scenarios
close, build one combined 32-row packet and only then prepare the single final
integration handoff.

`SCENARIO_COMPLETE_RETAIN_FOR_COMBINED_FINAL_INTEGRATION`
