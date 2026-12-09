# Nonlinear Final MCMC and Score Closeout

## Terminal state

The selected `nonlinear_reservoir_friendly` continuation completed all 12
fresh MCMC chains, eight DGP-oracle shards, and eight VB/MCMC score cells. The
terminal runtime state is
`NONLINEAR_FINAL_SCORE_COMPLETE_NOT_INTEGRATED`.

This lane did not reopen architecture or prior selection, reuse historical
chains, retune from protected outcomes, modify another scenario, edit article
assets, merge `main`, or publish Overleaf. Scenario and article promotion
remain explicitly unauthorized.

## Frozen identities

| Item | Value |
|---|---|
| Scientific scenario | `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_nonlinear_r1a_v1_20261207/application/cache/joint_qdesn_nonlinear_rhs_frontier_v1_20261209/scenarios/nonlinear_reservoir_friendly` |
| Scientific branch and HEAD | `work/joint-qdesn-nonlinear-r1a-v1-20261207` at `1694af33d5da5179d3108a919927550a96be7a91` |
| Final-VB branch and HEAD | `work/joint-qdesn-nonlinear-final-vb-v1-20261208` at `2d5bd8a015b7cd089ead376e8ecbab088cf41cb8` |
| MCMC/score branch | `work/joint-qdesn-nonlinear-final-mcmc-score-v1-20261208` |
| Production control commit | `7bb6684c686f64cba59833171162ff519c312ea2` |
| Runtime | `application/cache/joint_qdesn_nonlinear_final_mcmc_score_v1_20261208` in the MCMC/score worktree |
| Runtime | R 4.6.0, one numerical thread per worker, physical CPU affinity |

The selected architecture is
`nonlinear_reservoir_friendly__aoa_v1_0773`: four layers with widths
`8;13;19;24`, all 64 states retained, one response lag, no exogenous lags,
reservoir seed `202609250`, and an intercept plus every reservoir state in the
readout. Raw inputs are excluded and no state reduction is applied.

The quantile RHS scale is `0.1`. The selected learned slab uses the declared
inverse-gamma full conditional with shape `2` and rate `4`; its final-VB value
`0.121259711999946` is only the MCMC initialization. Joint anchor and
adjacent-difference blocks preserve
`selected_learned_slab_anchor_innovation_v1`.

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
Each AL chain retained 750 draws and completed in 1,803--1,882 seconds. exAL
used 4,000 iterations, 1,000 burn-in iterations, thinning by two, and exact
M0 (`M0_v_collapsed_support_logit`). Each exAL chain retained 1,500 draws and
completed in 4,151--4,308 seconds. All draws are finite. Target and effective
sampler-control identities match within each three-chain model cell, while
all three chain initialization identities remain distinct.

## Interruption and exact resume

The initial orchestration session was interrupted after MCMC and oracle
finalization, while all eight score workers were computing. The audit found
12/12 sealed MCMC workers, 8/8 sealed oracle workers, 0/8 sealed score
workers, zero failed workers, and eight empty unsealed score temporary
directories containing no files. The stale launch lock and only those empty
directories were removed with `rmdir`.

Scoring resumed from the unchanged `score_plan.csv` on the same control
commit. The MCMC final-manifest, oracle final-manifest, and score-plan hashes
were recorded before resume; the 31-check focused test and 34-check
exact-additive source guard passed again. No VB, MCMC, or oracle computation
was repeated. The resume used eight distinct physical cores and retained 18
unselected physical cores. The interruption therefore changed neither seeds,
posterior draws, forecast policy, nor the scientific estimand.

## Oracle qualification

The oracle combines 32,768 recursive DGP paths. Its DGP-integrated score is
`0.4530953`. The split-half relative difference is `0.0003907`, below the
frozen `0.003` tolerance. The horizon-one empirical versus analytic relative
difference is `0.0004731`, below the frozen `0.01` tolerance. The oracle gate
passes.

## Final scores

All rows use posterior-predictive-mixture recursion and the common seven-level
finite-grid aCRPS contract. Lower scores are better.

| Inference | Model | Mean score | 95% interval | Width | Canonical score | Fit MAE |
|---|---|---:|---:|---:|---:|---:|
| VB | Independent AL | 0.458870 | [0.458209, 0.459518] | 0.001309 | 0.456655 | 0.096939 |
| VB | Joint AL | 0.459148 | [0.458477, 0.459878] | 0.001401 | 0.456815 | 0.091930 |
| VB | Independent exAL | 0.461362 | [0.460928, 0.461930] | 0.001002 | 0.459710 | 0.153601 |
| VB | Joint exAL | 0.461571 | [0.461055, 0.462083] | 0.001028 | 0.459868 | 0.152793 |
| MCMC | Independent AL | 0.459108 | [0.457512, 0.461044] | 0.003532 | 0.456575 | 0.105886 |
| MCMC | Joint AL | 0.459245 | [0.457640, 0.461197] | 0.003557 | 0.456619 | 0.097468 |
| MCMC | Independent exAL | 0.460037 | [0.457550, 0.463264] | 0.005714 | 0.457883 | 0.125631 |
| MCMC | Joint exAL | 0.460371 | [0.457759, 0.463581] | 0.005821 | 0.458160 | 0.120841 |

Every posterior mean lies inside its reported 95% interval. Canonical
forecast paths have zero raw and zero contract crossings in all eight cells.
No forecast used a tail-slope cap, and no reservoir-state saturation was
detected.

## Scientific interpretation

Independent AL is the descriptive minimum under both VB and MCMC. The paired
joint-minus-independent mean differences are small and positive:

| Inference | Family | Joint minus independent | Marginal 95% intervals overlap |
|---|---|---:|---|
| VB | AL | 0.000279 | yes |
| VB | exAL | 0.000209 | yes |
| MCMC | AL | 0.000137 | yes |
| MCMC | exAL | 0.000334 | yes |

Overlapping marginal intervals do not establish formal predictive
equivalence. They do show that the descriptive joint/independent differences
are small relative to posterior score uncertainty. The joint models fit the
development quantile paths slightly better in every matched cell but forecast
slightly worse, so fit quality alone does not determine the recursive winner.

The previously concerning joint-score overspread is not present. At MCMC,
the joint interval is only 0.7% wider than the independent interval for AL
and 1.9% wider for exAL. exAL MCMC substantially improves the development fit
relative to exAL VB, but its forecast score remains descriptively worse than
AL. This supports retaining exact-M0 exAL as valid evidence without selecting
it as the empirical winner for this scenario.

Posterior fit draws show some raw crossing before the monotone contract,
especially independent exAL (mean 19.37 pairs) and independent AL (mean 6.21
pairs). Joint exAL and joint AL are lower at 2.79 and 0.16 pairs. Every fit
draw has zero crossings after the contract, and every canonical forecast has
zero raw crossings. These raw-fit counts are retained as diagnostics rather
than hidden or used to splice rows.

## MCMC diagnostics

Score rank R-hat ranges from `0.987` to `1.040`; the maximum quantile
functional R-hat ranges from `1.039` to `1.101`. The twelve retained fit
functionals have rank R-hat at most `1.045`; bulk ESS is at least `113` and
tail ESS at least `243`. No model cell triggers the frozen functional-review
threshold. Scalar gamma and scale behavior remains review evidence rather
than an automatic hard gate, consistent with the frozen contract, but no
score or quantile functional is pathological.

## Reproducibility receipts

| Artifact | SHA-256 |
|---|---|
| MCMC/score module | `a588aec2ac727fef70775f198460a7d629c42ba067c99734cdae897570daf0d6` |
| Frozen execution contract | `28db91db6aef63711a5abaeb00c4e74e3818d6014003afffbdc10ca72b8f4123` |
| Exact-additive source manifest | `682de15661da043c749b221122ed024d845166de532fcd05f3ac5c70e235a7b0` |
| MCMC final manifest | `cc60a244b67e22c32b86d6f53f4c211fc166e692e7f56313def6046ea9a497db` |
| Oracle final manifest | `14cf95f3e6259aba845072276404afca97bbef1df4b1373be3b07e979ce58801` |
| Score final manifest | `1f2efba74e4e36af2afb5aeb5ecbb532a5ed083a83c604f8b0a9bc699a81e82e` |
| Final score summary | `57c5beda2b0fe6c04a3d7d72ee94d9e3ee0cd6f378f9a184153e9f983ffaa622` |
| Joint/independent contrasts | `24fd79e418c5b0f304d879d6c21311be20e936eb4f7c8695d6641be8e6426d6f` |
| MCMC functional diagnostics | `4bfc4045c53132b419988fb902ed889c2a627401658b00c8e4cd6d647b94f202` |
| Oracle diagnostics | `3547814cbf2eb08f75ae1e4ff6a0c0d367373d478a7663038b7a1df80915a1fe` |
| Manifest verification ledger | `a71ec579f901679b58263eea912c21694739979bcd93bead3aed9fe5ed2b1f2a` |
| Score interval/coherence audit | `2cc5ecd5aebb5ab20e147966eb4fe9761967bf6b30e584ea75d1e249756a91fa` |
| Runtime health summary | `cbb75feb5f1ddc3a8b3b73d42e37722b0df74725e26a841d9ed057d2984bc814` |
| Transfer inventory | `9627495baf7b02735b4ea52a11ab45da16e65edf52739ba9aafa8c6b638f00e9` |

All 32 runtime manifests and all 209 listed entries verify by size and
SHA-256. The transfer inventory independently verifies 275 files and
710,320,639 listed bytes. The retained ignored runtime occupies approximately
679 MiB. No active process, temporary worker directory, or stale lock remains.

## Verification completed

- focused target, kernel, initialization, and production-source test: 31 checks;
- exact-additive source guard: 34 checks and three mutation rejections;
- nonlinear final-VB, S1, T1, M1, R3, and RHS-frontier regressions: pass;
- corrected AL unbounded-scale regression: pass;
- exact-M0 exAL recovery regression: pass;
- recursive DGP-oracle regression: pass;
- protected predictive-mixture regression: pass;
- R parse, Bash syntax, and `git diff --check`: pass;
- runtime health: 28/28 complete, zero failed, zero remaining;
- source branches clean and synchronized before production: pass.

## Decision and next action

Freeze this branch and ignored runtime as complete scenario-review evidence.
Do not integrate this scenario separately. Continue the same fit-first,
protected recursive-validation, final-VB, corrected-AL/exact-M0 MCMC, oracle,
and score protocol for the remaining scenarios. Only after all eight
scenarios close should the combined 32-row MCMC packet be assembled and one
final integration decision made.
