# Student-t Final MCMC and Score Closeout

Date: 2026-12-06

## Terminal state

This lane completed the frozen seven-level `student_t_location_scale` packet:
12 fresh MCMC chains, 8 DGP-oracle shards, and 8 VB/MCMC score cells. No
worker failed or was reused. The terminal state is
`STUDENT_T_FINAL_SCORE_COMPLETE_NOT_INTEGRATED`.

This is a scenario-complete scientific candidate. It does not authorize an
article edit, scenario-by-scenario merge, `main` update, dense-grid fit, or
Overleaf publication. The combined eight-scenario packet remains the only
appropriate integration boundary.

## Frozen identities

| Item | Frozen value |
|---|---|
| Scientific branch | `work/joint-qdesn-student-t-location-scale-v1-20261204` |
| Scientific HEAD | `31460efca76482ca596112e6d12a0e20d21b158f` |
| Final-VB branch | `work/joint-qdesn-student-t-final-vb-v1-20261206` |
| Final-VB HEAD | `55d05a630d4b7859d4b013491d388c22750261cd` |
| MCMC/score branch | `work/joint-qdesn-student-t-final-mcmc-score-v1-20261206` |
| Production control commit | `14ae036abb3d020a49fe8f3aa15ae22b38be7e52` |
| Runtime root | `application/cache/joint_qdesn_student_t_final_mcmc_score_v1_20261206` |
| Pinned runtime | R 4.6.0, one numerical thread per worker |

The launcher verified clean, pushed, synchronized source worktrees at the
exact frozen commits. It used two distinct physical cores, left six physical
cores reserved, and recorded 192 GiB free `/data` space and 410 GiB available
memory. Production ran from `2026-12-06T07:01:54Z` through
`2026-12-06T15:34:20Z`.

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
- selected four-layer architecture `22;14;14;22`, 72 retained states, exact
  identity/no layer reduction, and one response lag;
- fixed `tau0 = 100` and `zeta2 = 0.01` for both anchor and innovation blocks;
- direct positive-unbounded inverse-gamma AL scale updates;
- exact M0 exAL updates;
- DGP-integrated finite-grid aCRPS as the primary forecast score;
- oracle quantile-path MAE/RMSE retained only as recovery diagnostics.

The fixed slab is part of the complete posterior target. Numerical starting
values are recorded separately. Every beta block was updated on every MCMC
sweep, and no protected evaluation row entered fitting or selection.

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
finite, all four cells had one target and sampler-control identity with three
distinct initialization identities, and all fit contract crossings were zero.

One joint-exAL chain emitted one CHOLMOD warning and used two sparse precision
repairs at iterations 800 and 1,776. Both repairs used relative jitter
`1e-12`; all resulting draws and functionals remained finite. This is a
documented, narrow numerical repair rather than broad jittering or target
modification.

The DGP oracle used 32,768 simulated paths. Its split-half relative difference
was `0.000700284`, below the frozen `0.003` tolerance. Its horizon-one
empirical-to-analytic relative difference was `0.00152909`, below the frozen
`0.01` tolerance.

## Final forecast scores

The table reports posterior DGP-integrated aCRPS. Lower is better.

| Inference | Model | Mean | Median | 95% interval | Width | Canonical action |
|---|---|---:|---:|---:|---:|---:|
| VB | Independent AL | **0.392593** | 0.392596 | [0.392043, 0.393351] | 0.001308 | 0.389564 |
| VB | Joint AL | 0.393007 | 0.392945 | [0.392513, 0.393613] | 0.001101 | 0.389649 |
| VB | Independent exAL | 0.395639 | 0.395653 | [0.395044, 0.396167] | 0.001122 | 0.393294 |
| VB | Joint exAL | 0.395850 | 0.395837 | [0.395214, 0.396563] | 0.001349 | 0.393390 |
| MCMC | Independent AL | **0.392849** | 0.392824 | [0.392017, 0.394076] | 0.002059 | 0.389483 |
| MCMC | Joint AL | 0.393111 | 0.392989 | [0.392251, 0.394253] | 0.002002 | 0.389561 |
| MCMC | Independent exAL | 0.394350 | 0.394275 | [0.392999, 0.396201] | 0.003202 | 0.391532 |
| MCMC | Joint exAL | 0.394652 | 0.394520 | [0.393283, 0.396781] | 0.003498 | 0.391649 |

Independent AL is the numerical minimum for both VB and MCMC. These are
descriptive winners only. Joint-minus-independent contrasts are `0.0004134`
for VB AL, `0.0002112` for VB exAL, `0.0002613` for MCMC AL, and `0.0003025`
for MCMC exAL. All four marginal intervals overlap. The packet therefore does
not establish formal predictive superiority or equivalence between joint and
independent fits.

AL is descriptively better than exAL under both inference methods. MCMC is
very close to VB for AL and improves both exAL means relative to VB. This
supports retaining the exact-M0 results without treating likelihood-family
differences as formal significance claims.

## Recovery, coherence, and mixing diagnostics

| MCMC model | Forecast oracle MAE | Fit oracle MAE mean | Canonical raw crossings | Contract crossings |
|---|---:|---:|---:|---:|
| Independent AL | 0.058653 | 0.056389 | 0 | 0 |
| Joint AL | **0.054882** | **0.053630** | 0 | 0 |
| Independent exAL | 0.133655 | 0.105133 | 0 | 0 |
| Joint exAL | **0.130754** | 0.105568 | 0 | 0 |

All reported forecast paths are noncrossing before and after the monotone
contract. Posterior fit draws contain occasional raw crossings, especially for
independent exAL, but every fit contract crossing count is zero. These are
coherence diagnostics, not the forecast-selection criterion.

Score rank R-hat values are `1.0349`, `0.9860`, `1.0352`, and `1.0464` for
independent AL, joint AL, independent exAL, and joint exAL, respectively. The
corresponding maximum quantile-functional R-hat values are `1.0503`, `1.0624`,
`1.0615`, and `1.0602`. No model triggered the predeclared functional-review
gate. Fit-functional R-hat values were at most `1.0201`.

A separate review-only scalar audit found maximum gamma/sigma rank R-hat
`1.1005`, maximum folded R-hat `1.0899`, minimum bulk ESS `27.0`, and minimum
tail ESS `34.6`. The weaker scalar ESS is not ignored, but it does not make the
score or quantile functionals unstable and was never a hard rejection rule.

## Descriptive historical comparison

The tracked pure-DESN v2 reference table is
`tables/joint_qdesn_pure_desn_v2_forecast_score_summary.csv`, SHA-256
`9dacd530801674de5baa32624b38225dbb35ef1f3424548b34519b8fa78c16f0`.
This is a descriptive comparison, not hash-perfect supersession evidence,
because the selected architecture, prior, and protected score packet differ.

| MCMC model | Reference mean | New mean | Mean reduction | Reference width | New width | Width reduction |
|---|---:|---:|---:|---:|---:|---:|
| Independent AL | 0.397270 | 0.392849 | 1.11% | 0.004072 | 0.002059 | 49.42% |
| Joint AL | 0.398301 | 0.393111 | 1.30% | 0.004126 | 0.002002 | 51.48% |
| Independent exAL | 0.400014 | 0.394350 | 1.42% | 0.006408 | 0.003202 | 50.03% |
| Joint exAL | 0.401354 | 0.394652 | 1.67% | 0.006716 | 0.003498 | 47.92% |

All four MCMC means improve and all four score intervals are approximately
halved. The residual joint/independent width differences are small and do not
indicate overspread: joint is slightly narrower for AL and about 9% wider for
exAL, while all functional diagnostics remain stable.

## Reproducibility receipts

| Artifact | SHA-256 |
|---|---|
| Final score summary | `b3a2f0f895a9ef98e7bcab16fbf9972b3a16fed8be6b2bddda59388e7acb7d8a` |
| Joint-independent contrasts | `af25cef0ca85a9cf21cdcb52ea56a0eaf110ee709c7d007c6994cd0309576e14` |
| MCMC functional diagnostics | `de063cab8179865bc85b966065d1b7e10972388bd1763077b2f8cadaba391d7a` |
| Scalar mixing review | `1e21c4e2ded8c6942fbc78ca400acb6c3becf6269de225713a4a3146fd5efcbc` |
| MCMC final manifest | `7edbc4bfa14a42c8a995031c14b358f51722a28b287fcc3117db5ff931b731d1` |
| Oracle final manifest | `202904062b345ef55423338d58fe4860cba832b553dfbd89b96ba252ba480961` |
| Score final manifest | `8a4c6d436297b97d8714ce36cbc9dba473f10e7383d32195d8316d400cb45925` |
| Final decision | `f7894519002b4ef60b62c066b7265c76d277fcf352a3618eea6da3c417d22027` |
| Transfer inventory | `9e1e975440e8ee70713f155ad53dfca70b00a5f1e56a51271b086479c22334d7` |

All 28 worker artifact manifests were independently reverified: 180 listed
artifacts and 354,661,684 listed bytes matched their recorded sizes and
SHA-256 hashes. The preparation and three final manifests also matched every
listed file. The transfer inventory verifies 271 retained files and
718,039,889 bytes. The retained ignored runtime occupies approximately 686
MiB.

## Verification completed

- final MCMC/score focused test: 31 checks against frozen production sources;
- exact-additive source guard: 34 checks;
- final-VB regression: 21 checks;
- Student-t S1, T1, M1, R3, and RHS-frontier regressions: pass;
- AL unbounded-scale regression: pass;
- exact-M0 exAL recovery regression: pass;
- recursive DGP-oracle regression: pass;
- protected predictive-mixture regression: pass;
- all 32 runtime manifests: 209 listed entries, zero hash or size failures;
- transfer inventory: 271 files, zero hash or size failures;
- Bash syntax, R parsing, and `git diff --check`: pass;
- final runtime health: 28/28 complete, 0 failed, 0 remaining;
- source branch clean and synchronized before production: pass.

## Decision and next action

The Student-t packet is scientifically complete and should be retained as the
candidate for eventual all-scenario promotion. No additional tuning, MCMC
extension, forecast-policy experiment, or dense-grid fit is justified before
the combined audit.

Do not integrate this lane separately. Freeze its branch and ignored runtime,
then begin the next case-specific campaign in the declared order:
`gaussian_mixture_bridge`. Use the generic operator-aligned funnel, preserve
the same protected rolling-origin contract, perform case-specific selection,
and require a new four-cell VB/MCMC/oracle/score closeout. After all eight
scenarios close, build one combined 32-row packet and only then prepare the
single final integration handoff.

`SCENARIO_COMPLETE_RETAIN_FOR_COMBINED_FINAL_INTEGRATION`
