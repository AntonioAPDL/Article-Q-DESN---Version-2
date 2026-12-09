# JOINT MQ-DESN exAL diagnostic remediation v1

Date: 2026-12-08

## Purpose

This lane resolves two different issues without conflating them:

1. the visually pathological persistent-heavy-tail joint fit in the earlier
   five-scenario atlas came from a superseded 20-state review packet; and
2. completed exAL chains contain sticky gamma draws and several weak scalar
   diagnostics, which require a chain-resolved functional audit before any
   sampler continuation can be justified.

The implementation does not retune a reservoir, change a prior, refit MCMC,
select on protected scores, or modify article assets. It separates evidence
selection, scalar efficiency, and scientific functional stability.

## Frozen evidence contract

`application/config/joint_qdesn_completed_packet_registry_v1.csv` records the
five completed scenario packets and the superseded persistent-tail review
packet. Each row pins the score summary, MCMC plan, and score plan by SHA-256,
as well as the source branch/commit, candidate, architecture, and worker schema.

The registry guard requires exactly one `completed_final` packet per completed
scenario. The superseded packet remains visible for provenance, but changing it
to a scientific input fails closed.

The functional thresholds are frozen in
`application/config/joint_qdesn_exal_functional_audit_v1.csv`. Scalar R-hat or
ESS can create a review but can never, by itself, authorize a rerun. A targeted
continuation requires material propagation into a score, fitted quantile, or
recursive forecast path, or failure of the existing functional R-hat/crossing
contract.

## Existing-draw audit

`application/R/joint_qdesn_exal_diagnostic_remediation_v1.R` reconstructs the
exact 126 score draws from each frozen three-chain packet. Independent fits use
the original product-posterior coupling seeds, including the same per-level
permutations for gamma and sigma, so dependence diagnostics align with the
saved posterior quantile actions.

For each of the ten completed exAL cells, the audit computes:

- chain-specific score, fit RMSE, forecast RMSE, check loss, and interval width;
- early/late retained-draw comparisons;
- leave-one-chain-out score, fit, and posterior-quantile-path shifts;
- fitted and forecast functionals by quantile level;
- modern gamma and sigma R-hat, ESS, MCSE, and lag-one autocorrelation;
- gamma dependence with sigma, coefficient norms, fitted quantiles, recursive
  forecast quantiles, and posterior scores.

The four persistent-tail posterior-quantile arrays were not retained by the
older score-worker schema. The runner reconstructs them from frozen posterior
draws, the original product-coupling and uniform seeds, and the unchanged
posterior-predictive-mixture operator. These are diagnostic postprocessing
artifacts; frozen score workers and scientific packets remain unchanged.

## VB retention repair

The shared final-VB boundary now writes seven separately manifested sidecars:

- component and convergence summary;
- iteration trace;
- gamma/sigma trace;
- quadrature trace;
- scale-shape trace;
- coordinate-monitor terms; and
- objective diagnostics.

All five completed final-VB worker implementations call the shared writer before
discarding full fit objects. Scientific packets stay compact. An exAL monitor is
explicitly labeled `partial_coordinate_monitor_not_full_elbo`; it is never
represented as a complete ELBO.

Existing frozen VB packets are not rewritten. A deterministic VB replay is only
scientifically necessary if historical iteration trajectories will be used as
reported evidence. The MCMC decision does not depend on such a replay because
VB is an initializer and the retained MCMC functional audit is independent.

## Execution

Run persistent score postprocessing, then the audit:

```bash
/data/jaguir26/local/opt/R/4.6.0/bin/Rscript \
  application/scripts/run_joint_qdesn_exal_diagnostic_remediation_v1.R \
  all local_trackers/joint_qdesn_exal_diagnostic_remediation_v1_20261208
```

The replay mode accepts one optional model ID, which permits four isolated
single-core workers. After all replays complete, use `audit` to avoid repeating
them. Verify the sealed output with:

```bash
/data/jaguir26/local/opt/R/4.6.0/bin/Rscript \
  application/scripts/check_joint_qdesn_exal_diagnostic_remediation_v1.R \
  local_trackers/joint_qdesn_exal_diagnostic_remediation_v1_20261208
```

## Promotion boundary

This branch is a diagnostic/remediation lane, not an article integration lane.
No result is promoted until the output manifest verifies, all ten cells are
audited, and any functionally failing cell is either resolved by a target-
preserving exact-M0 continuation or explicitly withheld. Main and Overleaf are
outside this lane.

## Completed audit result

The sealed audit at
`local_trackers/joint_qdesn_exal_diagnostic_remediation_v1_20261208` produced:

- 18/18 frozen source-artifact hash verifications;
- 20/20 target, sampler, candidate, architecture, and forecast-policy identity
  rows across the five completed scenarios and four MCMC model families;
- 4/4 deterministic persistent-tail posterior-action replays with independent
  receipts;
- 10/10 exAL chain-resolved functional audits;
- zero functional failures and zero functional reviews;
- eight scalar-only gamma/sigma reviews; and
- zero authorized MCMC continuations.

The completed persistent-tail Independent and Joint exAL cells both pass without
even a scalar review. For Joint exAL, the maximum leave-one-chain-out shifts are
0.0091% for the score, 0.2821% for fitted RMSE, and 1.0471% of pooled path scale;
the maximum functional R-hat is 1.0678, minimum scalar ESS is 76.3, and contract
crossings are zero. The completed 72-state evidence therefore does not reproduce
the visually pathological joint fit shown from the superseded 20-state packet.

The output checker reports:

```text
JOINT_EXAL_DIAGNOSTIC_REMEDIATION_CHECK_PASS files=25 failures=0 functional_reviews=0 scalar_reviews=8
```

No MCMC continuation or historical VB replay is scientifically authorized by
these results. Future final-VB runs retain the missing trajectories through the
new manifested sidecars.

## Verification completed

The following focused tests pass under pinned R 4.6.0:

- remediation contract and evidence guards: 10 checks;
- persistent-tail final workflow: 25 checks;
- regime, asymmetric-tail, Student-t, and Gaussian-mixture final-VB workflows:
  18, 20, 21, and 21 checks;
- regime, asymmetric-tail, Student-t, and Gaussian-mixture final MCMC/score
  workflows: 20, 28, 29, and 29 checks;
- exact-M0 inference dispatch;
- corrected unbounded-scale AL kernel; and
- precision-draw repair.

`git diff --check` passes. The repository-wide
`test_composable_scientific_source_guard.R` retains its historical PHT3
ten-path assertion failure. The same command fails identically on the clean,
untouched parent commit `85a855af4da33de7226c1a84156eed36ee64141c`, so this
lane neither caused nor relaxes that pre-existing full-suite blocker.
