# Gaussian-mixture Final MCMC and Score Closeout

Date: 2026-12-07

## Terminal state

This lane completed the frozen seven-level `gaussian_mixture_bridge` packet:
12 fresh MCMC chains, 8 DGP-oracle shards, and 8 VB/MCMC score cells. No
worker failed or was reused. The terminal state is
`GAUSSIAN_MIXTURE_FINAL_SCORE_COMPLETE_NOT_INTEGRATED`.

This is a scenario-complete scientific candidate. It does not authorize an
article edit, scenario-by-scenario merge, `main` update, dense-grid fit, or
Overleaf publication. The combined eight-scenario packet remains the only
appropriate integration boundary.

## Frozen identities

| Item | Frozen value |
|---|---|
| Scientific branch | `work/joint-qdesn-gaussian-mixture-r1a-v1-20261206` |
| Scientific HEAD | `dac5ac0bf680847d8f548e857fafdd4e8a4d84c6` |
| Final-VB branch | `work/joint-qdesn-gaussian-mixture-final-vb-v1-20261207` |
| Final-VB HEAD | `076e08a3260d22aca136b691b7a435421743a037` |
| MCMC/score branch | `work/joint-qdesn-gaussian-mixture-final-mcmc-score-v1-20261207` |
| Production control commit | `d003863ab3eeeaa1cbedbc87d4da17003801e8d3` |
| Runtime root | `application/cache/joint_qdesn_gaussian_mixture_final_mcmc_score_v1_20261207` |
| Pinned runtime | R 4.6.0, one numerical thread per worker |

The launcher verified clean, pushed, synchronized source worktrees at the
exact frozen commits. It used seven distinct physical cores, left six physical
cores reserved, and recorded 183 GiB free `/data` space and 423 GiB available
memory. Production ran from `2026-12-07T22:23:02Z` through
`2026-12-08T01:18:47Z`.

## Preserved scientific contract

- 1,300 development observations and 990 complete rolling-origin evaluation
  rows;
- teacher forcing between origins and recursive propagation within each
  30-step origin;
- posterior-predictive-mixture feedback;
- seven quantiles at `0.05, 0.10, 0.25, 0.50, 0.75, 0.90, 0.95`;
- trapezoidal aCRPS weights `0.025, 0.100, 0.200, 0.250, 0.200, 0.100, 0.025`;
- independent product-posterior coupling per quantile and native joint rows;
- intercept plus all reservoir states in the readout, with no raw input term;
- selected one-layer architecture with 48 states, all 48 states retained,
  exact identity/no layer reduction, and one response lag;
- reservoir parameters `alpha = 0.9072776161`, `rho = 0.8517515627`,
  `pi_w = 0.01`, `pi_in = 0.03`, and input scale `0.05`;
- fixed `tau0 = 100000` and `zeta2 = 0.01` for both anchor and innovation
  blocks;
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

Two joint-exAL chains emitted one CHOLMOD warning each and used five sparse
precision repairs in total at iterations 2,710, 2,723, 3,508, 3,511, and
3,783. Every repair used relative jitter `1e-12`; the third chain needed no
repair. All resulting draws and functionals remained finite. This is a
documented, narrow numerical repair rather than broad jittering or target
modification.

The DGP oracle used 32,768 simulated paths. Its split-half relative difference
was `0.000330441`, below the frozen `0.003` tolerance. Its horizon-one
empirical-to-analytic relative difference was `0.000495816`, below the frozen
`0.01` tolerance.

## Final forecast scores

The table reports posterior DGP-integrated aCRPS. Lower is better.

| Inference | Model | Mean | Median | 95% interval | Width | Canonical action |
|---|---|---:|---:|---:|---:|---:|
| VB | Independent AL | **0.411979** | 0.411972 | [0.411640, 0.412319] | 0.000679 | 0.410027 |
| VB | Joint AL | 0.412054 | 0.412046 | [0.411740, 0.412441] | 0.000701 | 0.409957 |
| VB | Independent exAL | 0.414132 | 0.414125 | [0.413922, 0.414467] | 0.000545 | 0.412627 |
| VB | Joint exAL | 0.413960 | 0.413950 | [0.413767, 0.414157] | 0.000390 | 0.412313 |
| MCMC | Independent AL | 0.412302 | 0.412246 | [0.411783, 0.413079] | 0.001296 | 0.410063 |
| MCMC | Joint AL | **0.412301** | 0.412248 | [0.411838, 0.412892] | 0.001053 | 0.409955 |
| MCMC | Independent exAL | 0.412919 | 0.412916 | [0.412145, 0.413877] | 0.001731 | 0.410939 |
| MCMC | Joint exAL | 0.412814 | 0.412727 | [0.412083, 0.414081] | 0.001997 | 0.410669 |

Independent AL is the numerical VB minimum. Joint AL is the numerical MCMC
minimum by only `0.00000120`. These are descriptive winners only. The
joint-minus-independent contrasts are `0.0000748` for VB AL, `-0.0001722`
for VB exAL, `-0.00000120` for MCMC AL, and `-0.0001048` for MCMC exAL. All
four marginal interval pairs overlap. The packet therefore establishes
neither formal predictive superiority nor formal equivalence between joint
and independent fits.

AL is descriptively better than exAL under VB. Under MCMC, exAL moves much
closer to AL and both likelihood-family comparisons have overlapping marginal
intervals. This supports retaining the exact-M0 results without interpreting
the small numerical differences as formal evidence.

## Recovery, coherence, and mixing diagnostics

| MCMC model | Forecast oracle MAE | Fit oracle MAE mean | Mean raw fit crossings | Contract crossings |
|---|---:|---:|---:|---:|
| Independent AL | 0.033334 | 0.048810 | 0.246 | 0 |
| Joint AL | **0.030279** | **0.043742** | 0.000 | 0 |
| Independent exAL | 0.092000 | 0.108945 | 7.056 | 0 |
| Joint exAL | **0.084876** | **0.106043** | 2.167 | 0 |

All reported forecast paths are noncrossing before and after the monotone
contract. Posterior fit draws contain a small number of raw crossings in three
cells, but every fit contract crossing count is zero. These are coherence
diagnostics, not the forecast-selection criterion.

Score rank R-hat values are `0.9966`, `1.0039`, `0.9934`, and `1.0572` for
independent AL, joint AL, independent exAL, and joint exAL, respectively. The
corresponding maximum quantile-functional R-hat values are `1.0595`, `1.0556`,
`1.0422`, and `1.0779`. No model triggered the predeclared functional-review
gate. Fit-functional R-hat values were at most `1.0170`.

A separate review-only scalar audit found maximum gamma/sigma rank R-hat
`1.2046`, maximum folded R-hat `1.0490`, minimum bulk ESS `16.2`, and minimum
tail ESS `47.2`. The weakest scalar is independent-exAL gamma at `tau = 0.25`.
This nuisance-parameter mixing is not ignored, but the associated score,
quantile, and fit functionals are stable and nonpathological. Scalar mixing
was never a hard rejection rule under the frozen contract.

## Descriptive historical comparison

The tracked pure-DESN v2 reference table is
`tables/joint_qdesn_pure_desn_v2_forecast_score_summary.csv`, SHA-256
`9dacd530801674de5baa32624b38225dbb35ef1f3424548b34519b8fa78c16f0`.
This is a descriptive comparison, not hash-perfect supersession evidence,
because the selected architecture, prior, and protected score packet differ.

| MCMC model | Reference mean | New mean | Mean reduction | Reference width | New width | Width reduction |
|---|---:|---:|---:|---:|---:|---:|
| Independent AL | 0.451836 | 0.412302 | 8.75% | 0.034378 | 0.001296 | 96.23% |
| Joint AL | 0.460885 | 0.412301 | 10.54% | 0.036268 | 0.001053 | 97.10% |
| Independent exAL | 0.455133 | 0.412919 | 9.28% | 0.041455 | 0.001731 | 95.82% |
| Joint exAL | 0.468730 | 0.412814 | 11.93% | 0.038796 | 0.001997 | 94.85% |

All four MCMC means improve and all four score intervals contract sharply.
The new joint and independent widths are of the same order under each
likelihood family. This resolves the historical overspread concern for this
candidate packet without requiring a post hoc forecast-policy change or an
MCMC extension.

## Reproducibility receipts

| Artifact | SHA-256 |
|---|---|
| Final score summary | `cb440dcd0a4f7eb41a020950a3a597dddc533cbd00de04029a06bec0f7d8cbb8` |
| Joint-independent contrasts | `c4499be140ca1cab2d5d1ad07943489a40762e852e3d92914f20e40e128618e6` |
| MCMC functional diagnostics | `0e5924984f36171fc9336c7158dbfa00b1a7b51c568b00ebacdad2c7b34ff7ae` |
| Scalar mixing review | `152c2053c4f24a9e6db5e41b6e7099923193ec2ce1b8c3d77b2abc167593a14f` |
| MCMC final manifest | `c01d3effa8e998c3414e6f91913b64caac55b934017a635b9d2d29f97c4ba65a` |
| Oracle final manifest | `1901265020271b438a09d7199ce5563692c7d11a0ee6e6d6513716834dba70a3` |
| Score final manifest | `ec8bc250b8684f6deae8a6fd5348940e19542d60913ee7efb8dd64b47008d560` |
| Final decision | `383b30568268bd4e3417df7aea7514219b17ea32a4c09716a6699eeee19eca81` |
| Transfer inventory | `0596c0664cd0f5cc4f620eaabaed01c2a8c983161849531d64cb165ef12ec7a1` |

All 28 worker artifact manifests were independently reverified: 180 listed
artifacts and 335,113,149 listed bytes matched their recorded sizes and
SHA-256 hashes. The preparation and three final manifests also matched every
listed file. The transfer inventory verifies 271 retained files and
693,107,119 bytes. The retained ignored runtime occupies approximately 662
MiB.

## Verification completed

- final MCMC/score focused test: 31 checks;
- exact-additive source guard: 34 checks;
- final-VB regression: 21 checks;
- Gaussian-mixture S1, T1, M1, R3, and RHS-frontier regressions: pass;
- AL unbounded-scale regression: pass;
- Student-t final-MCMC exact-M0 regression: pass;
- recursive DGP-oracle regression: pass;
- recursive predictive-mixture and protected-v1 regressions: pass;
- all 28 worker manifests: 180 listed entries, zero hash or size failures;
- preparation and final manifests: 29 listed entries, zero failures;
- transfer inventory: 271 files, zero hash or size failures;
- Bash syntax, R parsing, and `git diff --check`: pass;
- final runtime health: 28/28 complete, 0 failed, 0 remaining;
- source branches clean and synchronized before production: pass.

## Decision and next action

The Gaussian-mixture packet is scientifically complete and should be retained
as the candidate for eventual all-scenario promotion. No additional tuning,
MCMC extension, forecast-policy experiment, or dense-grid fit is justified
before the combined audit.

Do not integrate this lane separately. Freeze its branch and ignored runtime,
then begin the next declared case-specific campaign:
`nonlinear_reservoir_friendly`. Preserve the operator-aligned funnel and
protected rolling-origin contract, perform case-specific selection, and
require a new four-cell VB/MCMC/oracle/score closeout. After all eight
scenarios close, build one combined 32-row packet and only then prepare the
single final integration handoff.

`SCENARIO_COMPLETE_RETAIN_FOR_COMBINED_FINAL_INTEGRATION`
