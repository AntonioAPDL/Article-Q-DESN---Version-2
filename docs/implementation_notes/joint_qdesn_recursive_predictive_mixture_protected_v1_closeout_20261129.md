# JOINT recursive predictive-mixture protected confirmation v1 closeout

## Scientific question

This lane tested whether the persistent-heavy-tail recursive forecast failure
was caused primarily by the fitted joint quantile readouts or by the operator
used to generate unknown future response lags. The fitted posterior was held
fixed within every matched comparison. The current recursive mean-state
operator was compared with a finite-quantile posterior predictive mixture with
exponential tail completion. No DESN architecture, RHS prior, DGP replicate,
likelihood, MCMC draw, or article fixture was selected after seeing these
protected scores.

The protected result supports replacing the recursive mean-state operator for
this joint persistent-heavy-tail workflow. It does not by itself authorize an
article update, a dense-grid campaign, or extrapolation to other scenarios.

## Frozen design

- Scenario: persistent heavy tail.
- Fresh DGP seed offsets: 93000, 93001 and 93002.
- Quantile grid: 0.05, 0.10, 0.25, 0.50, 0.75, 0.90 and 0.95.
- Likelihoods: joint AL and joint exAL.
- Frozen arms: `v8_prior_098` for AL and `v8_prior_105` for exAL.
- Chains: three per likelihood-replicate cell.
- AL kernel: corrected positive-unbounded scale update.
- exAL kernel: exact `M0_v_collapsed_support_logit`.
- Matched operator inputs: 126 chain-balanced coefficient draws and 2,016
  recursive transition uniforms per cell.
- Work: 3 context workers, 6 VB initializers, 18 MCMC chains and 6 paired
  score workers; all 33 completed without failure.

The first production commit was
`7b1eaaf6898f4d2b735ac44c884e75bdadba50af`. A score-only correction at
`8d2ed4061edb4826c1c855987cba63a516f32afc` persisted distinct posterior
quantile-functional diagnostics. Only the six score workers were recomputed.
The 18 MCMC-chain artifacts were unchanged: their sorted aggregate SHA-256 was
`5d8e2cce7c1bab4b505837b7493f7e0648e41cb80371066d3d96168696a23997`
both before and after rescoring.

## Protected results

| Likelihood | Current score | Mixture score | Improvement | Favorable replicates | Candidate max score R-hat | Candidate max quantile-functional R-hat | Contract crossings | Decision |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| AL | 0.517172 | 0.504205 | 2.51% | 3/3 | 1.012 | 1.117 | 0 | Promote operator |
| exAL | 0.519936 | 0.505068 | 2.86% | 3/3 | 1.008 | 1.083 | 0 | Promote operator |

The candidate improved DGP-integrated aCRPS in every one of the six matched
cells. Fit MAE was identical between operators within every cell, as required
because forecasting policy does not alter the fitted readout. Raw and contract
crossings were both zero. Tail-cap and reservoir-saturation diagnostics were
zero.

The strengthened functional audit matters. Every candidate quantile-functional
R-hat was below the predeclared 1.25 review threshold, whereas the current
mean-state operator reached 1.456 in one AL replicate. Scalar-parameter mixing
remains review evidence rather than a hard gate because the decision concerns
stable reported score and quantile functionals.

## Uncertainty interpretation

The posterior score intervals did not uniformly narrow. Mean interval width
changed from 0.004797 to 0.009881 for AL (2.06 times wider) and from 0.006903
to 0.007586 for exAL (1.10 times wider). This is not hidden or treated as a
failure: the predictive mixture propagates posterior uncertainty in unknown
future lag inputs that the deterministic mean-state recursion suppresses.
The intervals remain numerically small relative to scores near 0.50, and the
candidate score and quantile functionals satisfy the frozen stability gate.

These posterior intervals quantify uncertainty induced by posterior draws and
the frozen recursive transition rule. Their overlap does not prove predictive
equivalence. The protected promotion rests on matched mean DGP-integrated
aCRPS, 3/3 directional replication, zero contract crossings and stable
functionals, not on a claim of nonoverlapping intervals.

## Reproducibility evidence

- Branch: `work/joint-qdesn-recursive-predictive-mixture-protected-v1-20261129`.
- Runtime:
  `application/cache/joint_qdesn_recursive_predictive_mixture_protected_v1_20261129`.
- Runtime inventory: 242 files, 210,686,471 bytes.
- Runtime inventory SHA-256:
  `8a833502b1d3623b07c5903c723fbff9cf264b67439715dffdd0d01ebe1aeb4d`.
- Preparation manifest SHA-256:
  `8aafb3e58dda2817174b87fb67e0db9706bda3cdb8027b77e44ab188264d74d0`.
- MCMC finalization manifest SHA-256:
  `fd86444b7bb01f3840e9f90006384e795015b0aa4f69a7078a7edec3f1800684`.
- Closeout manifest SHA-256:
  `95b07c638e16fd8a8f271c95e4dda658e597a21b563de771b5a5acf976f2bac8`.
- Score summary SHA-256:
  `a51cafb37a7edadf740c7c1d4b025331a83e068b382873c8002b23ee280a1da9`.
- Matched contrasts SHA-256:
  `878ebe44f096539e514551d565935c0b2c6c905fee5e608458c99b3707ae95a2`.
- Likelihood decisions SHA-256:
  `d3aefcd7b02c25b94a4bbe3e3980334a39b2c20651f11de021b576a9a62945af`.
- All 36 worker/finalization manifests verify.
- The frozen runtime was transferred from Jerez and independently verified on
  Muscat against the complete transfer inventory.

## Verification completed

The following checks passed under pinned R 4.6.0:

- posterior-target contract;
- predictive-mixture numerical core and experiment tests;
- protected campaign test;
- protected source guard, including five mutation rejections;
- integrated transition guard, including 35 mutation rejections;
- exQDESN inference dispatch;
- persistent-heavy-tail V8 regression, with 66 expectations;
- corrected AL kernel regression;
- super-final AL rerun regression, with 18 checks;
- launcher shell syntax, all protected R-script parses and `git diff --check`.

The older standalone development-lane source guard is intentionally not an
applicable gate for this additive protected lane: it requires exactly the
earlier eight-path development surface and therefore rejects any protected
extension. Its scientific protections are retained by hash in the protected
guard; the protected and integrated extension-aware guards both pass. The
repository-wide suite also retains a pre-existing, unrelated
`APPENDIX_COMPRESSION_INVALID` failure reproduced on the untouched parent; it
was not changed in this lane.

## Boundaries and next action

No article, table, figure, bibliography, Overleaf branch, authoritative main,
historical runtime, or unrelated scientific lane was modified. The runtime is
generated evidence and must remain excluded from Git. The tracked branch
contains the reusable operator, protected campaign, tests, source guards,
contract and closeout documentation.

The next action is integration review of this dedicated scientific branch.
After integration, any all-scenario or article-facing use must be separately
frozen and must compare the operator within the relevant fitted posterior; it
must not rerun tuning or silently reinterpret this persistent-heavy-tail result
as universal evidence.

READY_FOR_INTEGRATION
