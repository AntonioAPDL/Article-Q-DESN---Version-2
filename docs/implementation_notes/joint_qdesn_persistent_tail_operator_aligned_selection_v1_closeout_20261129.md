# Persistent-heavy-tail operator-aligned selection v1 closeout

## Scientific objective

This lane finishes the persistent-heavy-tail scenario under the deployable
recursive posterior-predictive-mixture forecast operator. It corrects the
earlier mismatch in which one-step conditional-quantile fit quality was used
to choose models that were then evaluated with a different multi-step
recursive operator. Architecture and prior choices were instead evaluated on
ten teacher-forced internal origins with recursive 30-step forecasts, while
the fixed 990-row final evaluation window remained excluded from selection.

The lane does not reopen the global DESN search, change the seven-level
quantile grid, modify article assets, or claim that this one scenario settles
the remaining seven scenarios.

## Frozen contract

- Scenario: persistent heavy tail.
- Quantile grid: 0.05, 0.10, 0.25, 0.50, 0.75, 0.90 and 0.95.
- Internal selection: 1,000 fit rows plus 300 calibration rows.
- Internal forecast design: ten teacher-forced origins and recursive horizon
  30 within each origin.
- Final fit: all 1,300 development rows.
- Final evaluation: the fixed 990-row rolling forecast window.
- Forecast operator: 126 posterior draws times 16 response paths, for 2,016
  particles per final model cell.
- Independent coupling: frozen product-posterior coupling across quantiles.
- Joint coupling: native joint posterior rows.
- AL MCMC: corrected positive, unbounded scale target.
- exAL MCMC: exact `M0_v_collapsed_support_logit` for every chain.
- MCMC allocation: three chains for each of four model cells.
- Scalar mixing: review evidence unless reported score or quantile
  functionals are pathological.
- Hard failures: nonfinite functionals, incompatible targets or kernels,
  unresolved provenance defects, or any contract crossing.

The canonical test realization had been evaluated historically. It is fixed
and was excluded from the new selection, but it must not be described as
previously unseen.

## Reused evidence

Three immutable source packets were verified by complete inventory before any
selection calculation:

| Source | Role | Inventory SHA-256 |
|---|---|---|
| V6 | Three fit-qualified architectures on five matched internal fixtures | `4cc4642ba26ad58adc9350700cabb687abe1966dac7423b4a70f6a55dd3eeb91` |
| V12 | Nine joint-prior arms for AL and exAL on five qualification contexts | `c51ff870bba94fdb84f7329bcbde6c9eb0b801a2b4be5f5c828bd873a383e5ec` |
| V7 | Final 1,300-row fixture, historical comparison and recursive DGP oracle | `eecb225ea7e555dc1d4f00ffeb3adad62bed1477dac877abd97a0427a4fa8b9b` |

V6 and V12 fitted actions were rescored without refitting. This isolates the
operator-alignment correction and avoids repeating the 8,192-architecture
exploration or the 315-cell prior campaign.

## Selection result

The final authoritative execution completed five context workers, 15
architecture scores and 90 prior scores with no worker failure.

| Decision | Previous | Selected | Evidence |
|---|---|---|---|
| Architecture | `persistent_heavy_tail__fitfirst_v4_2430` | unchanged | Mean score 0.505407 versus 0.506327 and 0.506999 for the alternatives |
| Joint AL prior | `v8_prior_098` | unchanged | Frozen five-context operator-aligned rule |
| Joint exAL prior | `v8_prior_105` | `v8_prior_103` | Mean 0.507878 versus 0.507917; favorable in 4/5 contexts |

The exAL prior difference is small and should be described as a case-specific
operator-aligned selection, not a universal prior result. The article fixture
was not used to make any of these decisions.

## Final computation health

| Stage | Expected | Completed | Failed | Result |
|---|---:|---:|---:|---|
| Architecture contexts | 5 | 5 | 0 | Pass |
| Architecture scores | 15 | 15 | 0 | Pass |
| Prior scores | 90 | 90 | 0 | Pass |
| Final VB packet | 1 | 1 | 0 | 17/17 finite converged components |
| Final MCMC chains | 12 | 12 | 0 | 13,500 retained finite draws |
| Final score cells | 8 | 8 | 0 | Four VB and four MCMC cells |
| Final authoritative workers | 131 | 131 | 0 | Complete |

The VB worker completed in 2,168 seconds. AL retained 750 draws per chain and
exAL retained 1,500 draws per chain. Target and effective-sampler identities
are each unique within every model cell. All chains use scale support
`(0,Inf)`. Joint AL required eight successful sparse-Cholesky repairs of
relative size `1e-12`; the other three model cells required none. The repairs
did not change the target, support, seeds or retained-draw contract.

## Final score packet

The primary score is the DGP-integrated finite-grid quantile score under the
frozen seven-level grid and recursive posterior-predictive-mixture operator.
Intervals are posterior score intervals under that operator. The canonical
action score is retained separately because the reported action is a quantile
path, not a posterior distribution of scores.

| Method | Model | Posterior mean | 95% interval | Width | Canonical score | Fit MAE | Fit RMSE |
|---|---|---:|---:|---:|---:|---:|---:|
| VB | Independent AL | 0.512530 | [0.511267, 0.514062] | 0.002795 | 0.505338 | 0.056448 | 0.073607 |
| VB | Joint AL | 0.513936 | [0.512647, 0.515166] | 0.002519 | 0.506199 | 0.050989 | 0.065561 |
| VB | Independent exAL | 0.514189 | [0.513370, 0.515116] | 0.001746 | 0.508706 | 0.109185 | 0.140052 |
| VB | Joint exAL | 0.514684 | [0.513535, 0.515976] | 0.002441 | 0.508978 | 0.109097 | 0.140335 |
| MCMC | Independent AL | 0.513093 | [0.510721, 0.516041] | 0.005319 | 0.505382 | 0.062104 | 0.080840 |
| MCMC | Joint AL | 0.514806 | [0.511467, 0.516890] | 0.005423 | 0.505575 | 0.062958 | 0.080952 |
| MCMC | Independent exAL | **0.512623** | [0.510662, 0.515321] | 0.004659 | 0.506076 | 0.078291 | 0.104823 |
| MCMC | Joint exAL | 0.513227 | [0.511141, 0.515797] | 0.004656 | 0.506535 | 0.076835 | 0.103543 |

Independent exAL is the descriptive MCMC minimum. The MCMC joint-minus-
independent mean differences are 0.001713 for AL and 0.000603 for exAL. All
four joint-versus-independent marginal interval pairs overlap. Overlap does
not establish formal predictive equivalence, so these are descriptive
comparisons only.

All eight cells have zero canonical raw crossings and zero contract crossings.
All four MCMC cells pass the frozen score and quantile-functional diagnostics:
score rank R-hat ranges from 0.983 to 1.012 and maximum quantile-functional
R-hat ranges from 1.050 to 1.112. No final cell is marked for functional
review.

## Overspread diagnosis

The original joint-versus-independent score-interval discrepancy is resolved
for this scenario under the operator-aligned packet:

| Likelihood | Independent MCMC width | Joint MCMC width | Joint/independent ratio |
|---|---:|---:|---:|
| AL | 0.005319 | 0.005423 | 1.019 |
| exAL | 0.004659 | 0.004656 | 0.999 |

The result does not come from trimming posterior draws or suppressing input
uncertainty. Both structures use the same recursive mixture policy and the
same particle budget. It follows from refitting the operator-aligned selected
models and preserving their posterior uncertainty under a shared generated
response history.

## Historical V7 comparison

The historical source is
`sources/v7/full_confirmation/score_packet/v7_score_summary.csv`, SHA-256
`1a84a86519d47194c0ff2261e7be83853d5d838a43161d3f2a2b0a5dd63e9e01`.
The table below compares MCMC rows only.

| Model | Old score | New score | Score change | Old width | New width | Width change | Old fit MAE | New fit MAE | Fit-MAE change |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Independent AL | 0.519249 | 0.513093 | -1.19% | 0.004047 | 0.005319 | +31.45% | 0.054559 | 0.062104 | +13.83% |
| Joint AL | 0.531190 | 0.514806 | -3.08% | 0.027563 | 0.005423 | -80.33% | 0.331895 | 0.062958 | -81.03% |
| Independent exAL | 0.521120 | 0.512623 | -1.63% | 0.005645 | 0.004659 | -17.47% | 0.070464 | 0.078291 | +11.11% |
| Joint exAL | 0.545430 | 0.513227 | -5.90% | 0.023767 | 0.004656 | -80.41% | 0.628788 | 0.076835 | -87.78% |

All four forecast scores improve. The large scientific correction is in the
joint models: both fit error and interval overspread collapse without changing
the seven-level reporting contract. The independent fit MAE increases by
roughly 11--14%, so the new packet should not be characterized as uniformly
better on every diagnostic. Forecast score is the primary target and improves
for both independent models.

Historical MCMC raw crossing counts were 17, 13,190, 5,316 and 3,271 for
independent AL, joint AL, independent exAL and joint exAL, respectively. The
new corresponding counts are all zero. Contract crossings remain zero.

## Execution corrections and audit

Two deterministic prelaunch issues were corrected before authoritative
selection scores were produced:

1. A local V6 selector vector had initially been passed to an oracle expecting
   absolute simulation indices. The builder now reconstructs the frozen DGP
   path and verifies exact agreement over every retained selector index.
2. One valid fixture narrowly missed the inherited split-half Monte Carlo
   tolerance. The frozen adaptive oracle preserves the tolerance and seed
   sequence while permitting up to 16 paired 4,096-path shards.

The production launcher also had a scheduling defect: static worker-to-CPU
assignment could reuse a core when `xargs` filled a newly available process
slot. No sampler state, seed, target, output or score was changed. The launcher
now uses one `flock` lock per allowed physical core, so a worker can start only
after atomically claiming an idle listed core. Focused tests verify the dynamic
claim and release behavior.

Superseded prelaunch receipts remain in the ignored runtime for provenance and
are not counted as final scientific failures.

## Reproducibility evidence

- Branch:
  `work/joint-qdesn-persistent-tail-operator-aligned-selection-v1-20261129`.
- Frozen parent: `ca6d0b5384ad944f88b048fece4762cb6e0846d2`.
- Implementation head before this closeout:
  `a9d6e6b500aa6a7cc1ff218aa518d310d654ec70`.
- Runtime:
  `application/cache/joint_qdesn_persistent_tail_operator_aligned_selection_v1_20261129`.
- Runtime inventory: 21,291 files and 2,541,486,843 bytes.
- Runtime inventory SHA-256:
  `921fcfbf6d6d0cada5dd775b88cf25b9c4035d75948790eec5eaa2eaf1e5cefb`.
- Preparation manifest SHA-256:
  `80bebb66cbf5c5ccdf09b1a11ba393faa9c71c1e78b9adce3b8a9fe84eac0694`.
- Selection manifest SHA-256:
  `98fe5263cbfb823423651cd530e12af24c028c0f39ca1daf38d978eeeb1e9a70`.
- VB finalization manifest SHA-256:
  `f55df11b15ca427c7aa53526be1a22002139651ce86732401dda2e4a05e54484`.
- MCMC finalization manifest SHA-256:
  `8a77b89c2a3097091c74918499da8854b6f9b08a4cc0ba815f4666ce899d5b80`.
- Score finalization manifest SHA-256:
  `88ab0e3ab2ef9d702e3e212e82849876d46a9b191e57703680c101e8a9088bea`.
- Final score summary SHA-256:
  `ccda9a115f7c7f2fc84e10fabe25ef3a5a5d4d0545e2950da39ffa11a5f41fe4`.
- Joint/independent contrasts SHA-256:
  `e98e66c5533c6e662bfd1efdf9e4198c89c2df8f58a8685b583948aafb28b170`.
- Final decision SHA-256:
  `72bd81c1bbd109d9240aa791134bec8bb0c576c27a6de7460c510824092e8e0a`.
- Complete transfer verification: all 21,291 files match size and SHA-256.

## Verification

The applicable checks pass under pinned R 4.6.0:

- operator-aligned campaign test: 25 checks;
- operator-aligned source guard: 29 checks and five mutation rejections;
- integrated transition source guard: 29 checks and 35 mutation rejections;
- recursive predictive-mixture numerical and experiment tests;
- protected predictive-mixture campaign regression;
- persistent-heavy-tail V7 regression: 49 expectations;
- persistent-heavy-tail V8 regression: 66 expectations;
- exQDESN inference dispatch;
- corrected AL kernel regression;
- super-final AL rerun regression: 18 checks;
- launcher shell syntax, extension R-file parsing and `git diff --check`.

The predecessor-only protected source-guard test is not an applicable tip-level
gate for this additive lane because it requires the protected predecessor to
be the exact scientific delta. Its pinned bytes and manifest are verified
transitively by the passing operator-aligned guard, and the integrated guard
passes without weakening any mutation check.

## Decision and next action

The persistent-heavy-tail operator-aligned scenario is complete. No additional
screening, VB fitting, MCMC fitting or scoring is required for this frozen
scenario packet. The final status is
`PERSISTENT_TAIL_OPERATOR_ALIGNED_PACKET_COMPLETE_READY_FOR_CROSS_SCENARIO_AUDIT`.

Article authority remains unchanged. No article, table, figure, bibliography,
Overleaf branch, main branch, or other scenario was modified. Runtime evidence
must remain ignored and must not be committed.

The next scientific action is a separately frozen cross-scenario transfer
audit. Each remaining scenario must use operator-aligned internal selection
and its own final confirmation; the persistent-heavy-tail architecture or
prior must not be imposed universally. Only the resulting complete
multi-scenario packet should be proposed for article integration.

READY_FOR_CROSS_SCENARIO_AUDIT
