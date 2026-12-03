# Regime-shift arm-B baseline normalization v1 closeout

## Frozen lane

- Branch: `work/joint-qdesn-regime-baseline-normalization-v1-20261203`
- Implementation commit: `1c5bab2a8ba292d4bd8b356d5a0f71dd2f953a23`
- Runtime: `application/cache/joint_qdesn_regime_baseline_normalization_v1_20261203`
- Pinned R: `4.6.0`
- Final status: `REGIME_SHIFT_BASELINE_NORMALIZATION_COMPLETE_INTEGRATION_CANDIDATE`

The lane rescored the frozen historical regime-shift fit with the same K7
posterior-predictive-mixture forecast operator, oracle bank, posterior draw
budget, inner-path budget, and random-number contract used by the selected
specification. It performed zero VB fits, zero MCMC fits, and zero oracle
simulations. The unrelated K73 exploratory fit was not inspected for this
decision and was left running on its original core.

## Health and provenance

| Gate | Expected | Complete | Failed |
| --- | ---: | ---: | ---: |
| Source compatibility | 12 | 12 | 0 |
| Baseline score cells | 8 | 8 | 0 |
| B/C reconciliations | 8 | 8 | 0 |

All four source worktrees were clean, synchronized, and at their pinned
commits. All 12 reused MCMC chain manifests matched their source hashes. The AL
chains use the corrected positive-unbounded scale kernel; all exAL chains use
exact M0. The final transfer inventory contains 234 files and 434,348,007 bytes;
an independent verification found zero size or SHA-256 mismatches.

The production launch used distinct physical cores 23--29 and 31, left 17
physical cores reserved, and completed without a failed marker. No article,
Overleaf, main-branch, or dense-grid artifact was modified.

## Operator-matched result

Arm B is the historical fitted model rescored with the predictive-mixture
operator. Arm C is the specification selected previously and exclusively by
the frozen internal rolling-origin validation. Percent improvement is
`100 * (B - C) / B`; interval reduction compares posterior score interval
widths.

| Inference | Model | B mean | C mean | Improvement | Interval reduction | B fit MAE | C fit MAE |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| VB | Independent AL | 0.528203 | 0.465624 | 11.85% | 95.11% | 0.133511 | 0.089488 |
| VB | Joint AL | 0.516566 | 0.465360 | 9.91% | 97.26% | 0.122660 | 0.080867 |
| VB | Independent exAL | 0.527039 | 0.466763 | 11.44% | 96.86% | 0.162050 | 0.138332 |
| VB | Joint exAL | 0.514737 | 0.466665 | 9.34% | 97.49% | 0.164625 | 0.135893 |
| MCMC | Independent AL | 0.525029 | 0.466177 | 11.21% | 95.48% | 0.145603 | 0.106082 |
| MCMC | Joint AL | 0.520210 | 0.465736 | 10.47% | 97.96% | 0.125813 | 0.092451 |
| MCMC | Independent exAL | 0.522033 | 0.466066 | 10.72% | 96.81% | 0.138975 | 0.109445 |
| MCMC | Joint exAL | 0.515789 | 0.465973 | 9.66% | 96.15% | 0.136264 | 0.105590 |

Arm C has the lower posterior mean score in all eight cells. Every descriptive
common-random-number C-minus-B 95% interval is below zero, and none of the eight
marginal B/C score intervals overlaps. Both arms have zero canonical raw and
contract crossings in all cells and zero score-functional review flags. The
canonical-action DGP-integrated scores improve by 9.25%--11.83% as well.

## Interpretation

The three-arm record separates two changes:

1. Arm A to B changes only the forecast operator. Scores move from roughly
   1.03--1.24 under recursive mean-state propagation to 0.515--0.528 under the
   posterior predictive mixture.
2. Arm B to C then compares the historical and internally selected
   specifications under the same forecast operator. This is the valid
   specification comparison and yields the additional 9.34%--11.85% mean-score
   improvement above.

The B/C paired intervals are descriptive because separately fitted posterior
distributions do not define a formal joint posterior. Overlap would not prove
predictive equivalence; here, no marginal interval overlaps. Architecture and
shrinkage changed together, so the improvement cannot be attributed to either
component alone. The final 990-row evaluation was not used to reopen selection.

## Decision and next action

The regime-shift scenario is a scientifically qualified integration candidate,
but automatic article promotion remains forbidden. Preserve this runtime and
its transfer inventory unchanged. Continue the frozen scenario sequence with
`asymmetric_laplace_tail`; do not project article assets or integrate an
intermediate scenario packet. Dense K19/K37/K73 experiments remain exploratory
and outside this promotion decision.

