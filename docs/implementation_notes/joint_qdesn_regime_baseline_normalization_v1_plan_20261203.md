# Regime-shift arm-B baseline normalization v1

## Purpose

The selected regime-shift specification has completed final VB, corrected AL
MCMC, exact-M0 exAL MCMC, DGP-oracle construction, and K7 predictive-mixture
scoring. Its frozen closeout is intentionally fail-closed because the historical
specification has not yet been scored under the same recursive forecast
operator. This continuation closes that single comparability gap.

It does not reopen model selection. Arm C was selected on internal rolling-origin
validation before the final 990-row evaluation was opened. The final evaluation
is reporting evidence, not another tuning set.

## Frozen comparison

| Arm | Specification | Forecast operator | Role |
| --- | --- | --- | --- |
| A | Historical article model | Recursive mean state | Provenance only |
| B | Same historical fitted model | Posterior predictive mixture | Promotion reference |
| C | Internally selected new model | Posterior predictive mixture | Candidate |

Only B and C are directly comparable. Arm A remains visible to explain why the
historical score changed when the forecast action changed.

## Audit conclusion

A refit is neither necessary nor scientifically desirable. The historical arm-B
artifacts are complete and compatible:

- one 1,300-row VB packet contains all four model cells;
- the design has 24 reservoir readout states and the frozen K7 grid;
- the selected historical geometry is the two-layer `16;8`, 10-lag,
  `tau0=1e-4` authority;
- twelve MCMC chains are present, finite, and manifest-verified;
- AL chains use the corrected positive-unbounded inverse-gamma scale update;
- exAL chains use exact M0 with collapsed scale/shape;
- target and kernel identities agree within every model cell;
- the old and current DGP realizations are numerically identical;
- forecast maps and teacher-forced reservoir replay agree exactly;
- historical VB draws have the dimensions required by the current scorer.

The lane therefore copies only the required artifacts and runs eight score
workers. It performs zero VB fits, zero MCMC fits, and zero oracle simulations.

## Frozen scoring contract

- Quantiles: `0.05, 0.10, 0.25, 0.50, 0.75, 0.90, 0.95`.
- Trapezoidal weights: `0.025, 0.100, 0.200, 0.250, 0.200, 0.100, 0.025`.
- Primary metric: origin-marginal DGP-integrated finite-grid aCRPS.
- Posterior coefficient rows: 126 per model cell.
- Inner recursive paths: 16 per coefficient row, or 2,016 particles.
- Independent fits: the frozen product-posterior coupling rule.
- Randomness: the exact arm-C score seeds and propagation uniforms.
- Oracle: the already verified 32,768-path bank.
- Forecast policy: posterior predictive mixture with the frozen exponential-tail
  completion.

Using common random numbers reduces numerical noise in descriptive C-minus-B
contrasts. It does not create a joint posterior between separately fitted models,
so the paired interval is labeled descriptive. Overlapping marginal intervals do
not establish formal predictive equivalence.

## Execution stages

1. Verify all four source worktrees are clean, synchronized, and at their pinned
   commits.
2. Verify every pinned file hash and every imported worker manifest.
3. Reconstruct the one-row historical specification and prove geometry identity.
4. Prove fixture, forecast-map, teacher-forced replay, and posterior-dimension
   compatibility.
5. Localize the historical VB packet, twelve MCMC workers, current oracle, score
   plan, and only the arm-C score draws needed for contrasts.
6. Run eight score-only workers on distinct idle physical cores.
7. Produce arm-B summaries, B/C contrasts, the A/B/C provenance table, scientific
   interpretation notes, a promotion decision, final manifests, and a transfer
   inventory.

## Decision rule

The final 990-row evaluation cannot select between B and C. Scenario promotion is
authorized only if:

- the frozen internal S1 selection remains valid;
- all eight B and eight C score cells are finite;
- all canonical contract crossing counts are zero;
- selected arm-C score and quantile functionals have no hard instability;
- all source, target, kernel, and manifest checks pass.

Arm-C-minus-B means, intervals, fit metrics, raw crossings, and functional review
flags are reported as final evaluation evidence. They do not retroactively alter
the internal selection. Scalar mixing remains review evidence rather than a hard
gate when score and quantile functionals are stable.

## Boundaries

- Do not refit, retune, rescreen, or change priors or reservoir geometry.
- Do not generate a new DGP oracle.
- Do not inspect K19, K37, or K73 results for this decision.
- Do not modify the two live K37/K73 jobs or their worktrees.
- Do not edit article files, merge main, publish Overleaf, or auto-promote tables.
- Preserve all historical and selected runtime sources unchanged.

After closeout, the next scenario is `asymmetric_laplace_tail`. Article projection
waits until the intended scenario sequence is complete and receives a separate
integration review.
