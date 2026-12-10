# Laplace Bridge Final MCMC and Score Closeout

## Terminal state

The selected `laplace_bridge` continuation completed all 12 fresh MCMC
chains, eight DGP-oracle shards, and eight VB/MCMC score cells. The terminal
runtime state is `LAPLACE_FINAL_SCORE_COMPLETE_NOT_INTEGRATED`.

This lane did not reopen architecture or prior selection, reuse historical
chains, inspect protected outcomes before selection froze, retune from final
scores, modify another scenario, edit article assets, merge `main`, or publish
Overleaf. Scenario and article promotion remain explicitly unauthorized.

## Frozen identities

| Item | Value |
|---|---|
| Scientific scenario | `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_laplace_r1a_v1_20261209/application/cache/joint_qdesn_laplace_rhs_frontier_v1_20261210/scenarios/laplace_bridge` |
| Scientific branch and HEAD | `work/joint-qdesn-laplace-r1a-v1-20261209` at `613b0c0bccbc60878a2f15863ca6e34ae240bb85` |
| Final-VB branch and HEAD | `work/joint-qdesn-laplace-final-vb-v1-20261210` at `dfdeaec326aca6a2a87cd380cc52a39808b497ce` |
| MCMC/score branch | `work/joint-qdesn-laplace-final-mcmc-score-v1-20261210` |
| Production control commit | `864b43c2145b1d1e552e80c59c6b6a2aa0b3750c` |
| Runtime | `application/cache/joint_qdesn_laplace_final_mcmc_score_v1_20261210` in the MCMC/score worktree |
| Execution | R 4.6.0, one numerical thread per worker, physical CPU affinity |

The selected architecture is `laplace_bridge__aoa_local1_v1_0577`: four
layers of width `12;12;12;12`, all 48 reservoir states retained, three
response lags, no exogenous lags, and an intercept plus every reservoir state
in the readout. Raw inputs are excluded and no state reduction is applied.
Shared leakage is `0.9999`; layer spectral radii are
`0.7392390104;0.7111335437;0.6830280768;0.6549226100`; input scale is
`0.002`. Normal and quantile RHS scales are both `0.01`, and the slab scale is
fixed at `0.1`. Joint anchor and adjacent-difference blocks preserve
`selected_fixed_slab_anchor_innovation_v1`.

The production launch used logical CPUs `16-27`, representing 12 distinct
physical cores, and retained 16 unselected physical cores. At launch `/data`
had 166 GiB free and 457 GiB of memory was available.

## Execution health

| Stage | Expected | Complete | Failed | Remaining | Status |
|---|---:|---:|---:|---:|---|
| Final VB components | 17 | 17 | 0 | 0 | pass |
| MCMC chains | 12 | 12 | 0 | 0 | pass |
| DGP-oracle shards | 8 | 8 | 0 | 0 | pass |
| Score cells | 8 | 8 | 0 | 0 | pass |
| Total production units after final VB | 28 | 28 | 0 | 0 | pass |

AL used 2,000 iterations, 500 burn-in iterations, thinning by two, and the
corrected direct inverse-gamma scale update on positive unbounded support.
Each AL chain retained 750 draws and completed in 1,626--1,709 seconds. exAL
used 4,000 iterations, 1,000 burn-in iterations, thinning by two, and exact
M0 (`M0_v_collapsed_support_logit`). Each exAL chain retained 1,500 draws and
completed in 3,760--4,010 seconds.

All retained draws are finite. Every chain updated beta on every sweep. There
were zero warnings, zero precision repairs, zero fit-contract crossings, and
no protected score computation during fitting. Target and effective
sampler-control identities match within every three-chain model cell, while
all three initialization identities remain distinct.

## Oracle qualification

The oracle combines 32,768 recursive DGP paths over 990 evaluation rows. Its
DGP-integrated score is `0.3524586`. The split-half relative difference is
`0.0006318`, below the frozen `0.003` tolerance. The horizon-one empirical
versus analytic relative difference is `0.0016151`, below the frozen `0.01`
tolerance. The oracle gate passes.

## Final scores

All rows use posterior-predictive-mixture recursion and the common seven-level
finite-grid aCRPS contract. Lower scores are better.

| Inference | Model | Mean score | 95% interval | Width | Canonical score | Fit MAE |
|---|---|---:|---:|---:|---:|---:|
| VB | Independent AL | 0.357331 | [0.356729, 0.357883] | 0.001153 | 0.355278 | 0.062787 |
| VB | Joint AL | 0.357210 | [0.356737, 0.357760] | 0.001023 | 0.355261 | 0.057946 |
| VB | Independent exAL | 0.357784 | [0.357285, 0.358274] | 0.000989 | 0.356200 | 0.122021 |
| VB | Joint exAL | 0.357983 | [0.357471, 0.358647] | 0.001176 | 0.356398 | 0.123356 |
| MCMC | Independent AL | 0.357442 | [0.356139, 0.358666] | 0.002527 | 0.355142 | 0.069516 |
| MCMC | Joint AL | 0.357499 | [0.355967, 0.359064] | 0.003097 | 0.355306 | 0.063963 |
| MCMC | Independent exAL | 0.357163 | [0.355572, 0.358653] | 0.003080 | 0.355173 | 0.099078 |
| MCMC | Joint exAL | 0.357271 | [0.355967, 0.358754] | 0.002788 | 0.355332 | 0.097957 |

Every posterior mean and median lies inside its reported 95% interval. All
eight canonical forecasts have zero raw and zero contract crossings. No
forecast used a tail-slope cap, and no reservoir-state saturation was
detected.

## Matched v2 comparison

The current tracked v2 comparison source is
`tables/joint_qdesn_pure_desn_v2_forecast_score_summary.csv`, SHA-256
`9dacd530801674de5baa32624b38225dbb35ef1f3424548b34519b8fa78c16f0`.
This is a descriptive matched comparison and is not itself an authorization
to replace article authority.

| Inference | Model | v2 mean | Selected mean | Improvement | Width change |
|---|---|---:|---:|---:|---:|
| VB | Independent AL | 0.360356 | 0.357331 | 0.84% | -30.59% |
| VB | Joint AL | 0.362632 | 0.357210 | 1.50% | -27.04% |
| VB | Independent exAL | 0.363624 | 0.357784 | 1.61% | -51.96% |
| VB | Joint exAL | 0.364135 | 0.357983 | 1.69% | -21.73% |
| MCMC | Independent AL | 0.361286 | 0.357442 | 1.06% | -51.52% |
| MCMC | Joint AL | 0.362709 | 0.357499 | 1.44% | -31.05% |
| MCMC | Independent exAL | 0.362678 | 0.357163 | 1.52% | -51.16% |
| MCMC | Joint exAL | 0.362622 | 0.357271 | 1.48% | -48.05% |

All eight selected cells improve the matched v2 posterior mean and all eight
interval widths contract. This comparison supports scenario-level review but
does not justify selective row promotion or a separate Laplace integration.

## Scientific interpretation

Joint AL is the descriptive VB minimum, while Independent exAL is the
descriptive MCMC minimum. The paired joint-minus-independent differences are
small:

| Inference | Family | Joint minus independent | Marginal 95% intervals overlap |
|---|---|---:|---|
| VB | AL | -0.000120 | yes |
| VB | exAL | 0.000199 | yes |
| MCMC | AL | 0.000057 | yes |
| MCMC | exAL | 0.000108 | yes |

Overlapping marginal intervals do not establish formal predictive
equivalence. They show that the descriptive joint/independent differences are
small relative to posterior score uncertainty.

The prior concern about broadly overspread joint-score uncertainty is not
present. At MCMC, the Joint AL interval is 22.5% wider than Independent AL in
relative terms, but the absolute difference is only `0.000570`, both widths
are 31--52% below their matched v2 values, and the means and intervals are
coherent. Joint exAL is 9.5% narrower than Independent exAL. There is no
cross-family pattern of pathological joint overspread.

Joint MCMC improves development fit MAE relative to independent MCMC by
`0.005553` for AL and `0.001120` for exAL, yet its recursive score is slightly
worse in both families. This confirms that a strong one-step fit is necessary
for screening but does not alone determine the multi-horizon recursive
winner. MCMC exAL fits less closely than MCMC AL but forecasts slightly better
under the primary score; this is descriptive evidence, not a likelihood-wide
claim.

Posterior fit draws retain raw pre-contract crossing evidence: mean counts are
`7.93`, `0.07`, `20.62`, and `2.16` for Independent AL, Joint AL,
Independent exAL, and Joint exAL, respectively. Every fit draw has zero
crossings after the monotone contract, and every canonical forecast has zero
raw crossings. These diagnostics remain visible and were not used to splice
or discard posterior rows.

## MCMC diagnostics

Score rank R-hat ranges from `0.9991` to `1.0024`; maximum forecast-quantile
functional R-hat ranges from `1.0344` to `1.0921`. Across the 12 retained fit
functionals, maximum rank R-hat is `1.0283`, maximum folded R-hat is `1.0187`,
minimum bulk ESS is `132.3`, and minimum tail ESS is `128.3`. No model cell
triggers the frozen functional-review threshold. Scalar gamma and scale
behavior remains review evidence rather than an automatic hard gate, as
declared before launch, but no score or quantile functional is pathological.

## Reproducibility receipts

| Artifact | SHA-256 |
|---|---|
| MCMC/score module | `4905b016f696bd8238fd3b95bdf72b6a7da798172fd61d3fdded75b1ba4bc8fa` |
| Frozen execution contract | `50416fffd6638907b36a9eec9eca758c0bf6e447f3820d0eb1f26df3bc1a1e2e` |
| Exact-additive source manifest | `b46c4bd21854299326ba04aca515b55281df8e555b46b5e8b8c2997dc4d6a5c1` |
| MCMC final manifest | `57f43e694404b0e1439373acae2eeb4745d0b916155ea35986387673f70b0570` |
| Oracle final manifest | `c85049eaa73a196b87c07194f7c1271c8d893bc2da660c028a6f2de80bbf2f2c` |
| Score final manifest | `3d09b92758a886e375417793e588a9dc70f7410c86fd46607b5f7cbca0e486b3` |
| Final score summary | `ec2aae2dc837e73a064e066f38ba5b18a45c632aceb7684bf784d674bd9751be` |
| Joint/independent contrasts | `9692d1b8cf9a93e63a2cc8f3cfd645d55786eae87c99bec0414f23b9171f0629` |
| MCMC functional diagnostics | `e50d4d7d6e03fe8fa9c65afeb3dbf77a2b173b81865690c948560d6fc0742093` |
| Oracle diagnostics | `cb8e27cfe9c64824f2a2baca99186068d36accce4417c256e4d418ccc20770c5` |
| Manifest verification ledger | `00c6043514600b10ff49890fb55078367770c4f03a6048ba8fc22ffa61f4d24a` |
| Score interval/coherence audit | `d3af8997528717dc0789c1c71dc58246d83c2ae6bfabac24d0e8d33e479292c4` |
| Matched v2 comparison | `47550898fc65719a0580ed15be445bf2e02326cd53ac7b1097c8a8a503e1b7f5` |
| Runtime health summary | `bbea306dbc59bacec96846cc55c78dbedfcf9c6e914656175539561034294a59` |
| Transfer inventory | `e6d31943d23c69347a034bfe466024b7017112beb71a2448a420d92ce05c1957` |

All 32 runtime manifests and all 209 declared entries verify by size and
SHA-256. The transfer inventory independently verifies 274 files and
694,078,425 listed bytes. The retained ignored runtime occupies approximately
663 MiB. No active process, temporary worker directory, failed worker, or
stale launch lock remains.

## Verification completed

- focused target, kernel, initialization, and production-source test: 31 checks;
- exact-additive source guard: 34 checks and three mutation rejections;
- Laplace final-VB, S1, T1, M1, R3, and RHS-frontier regressions: pass;
- corrected AL unbounded-scale regression: pass;
- exact/structured exAL and exAL dispatch regressions: pass;
- recursive DGP-oracle regression: pass;
- predictive-mixture and protected-source regressions: pass;
- R parse, Bash syntax, and `git diff --check`: pass;
- runtime health: 28/28 complete, zero failed, zero remaining;
- source branches clean and synchronized before production: pass.

## Decision and next action

Freeze this branch and ignored runtime as complete Laplace Bridge
scenario-review evidence. The matched v2 improvements, coherent uncertainty,
and clean diagnostics justify carrying the full four-cell MCMC block into the
later combined-campaign review. Do not integrate Laplace separately.

Continue the same fit-first, protected recursive-validation, final-VB,
corrected-AL/exact-M0 MCMC, oracle, and score protocol for the remaining
scenario. Only after all eight scenarios close should the combined 32-row
MCMC packet be assembled and one final integration decision be made.
