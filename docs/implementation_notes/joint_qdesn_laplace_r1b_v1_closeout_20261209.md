# Laplace Bridge R1B Closeout

Date: 2026-12-09

## Scope

This note closes the unprotected Laplace Bridge R1B broad-screen continuation. It
does not authorize protected evaluation, article changes, Overleaf changes, or
promotion of a final model. The immutable scientific scorer remains commit
`613b0c0bccbc60878a2f15863ca6e34ae240bb85` on
`work/joint-qdesn-laplace-r1a-v1-20261209`.

## Execution Result

- R1B workers: 12,288 of 12,288 completed, with zero failures.
- Combined R1A and R1B workers: 24,576.
- Combined candidates: 8,192, each evaluated on the same three unprotected
  selector fixtures.
- Contract disqualifications: zero.
- Fit-capable candidates: 219.
- Fit-capable candidates improving the internal baseline: 70.
- Stable candidates among the top 64: 64.
- Protected rows opened: zero.
- Article or Overleaf assets changed: none.

The final status is
`R1B_COMPLETE_LOCAL_EXPANSION_REQUIRED_NOT_PREPARED`. The independent
reconstruction agrees with the frozen finalizer: 22 of the top 32 candidates
touch at least one declared search boundary, above the predeclared 0.25 trigger.

## Boundary Diagnosis

Among the top 32 fit-capable candidates, boundary contacts are concentrated at:

| Boundary | Candidates |
|---|---:|
| Upper leakage endpoint, `alpha=0.9995` in at least one layer | 13 |
| Minimum response lag, `m=1` | 10 |
| Minimum input scale, `0.003` | 4 |
| Maximum allowed radius, `rho=1.20` in at least one layer | 3 |
| Minimum retained-state budget, `12` | 2 |
| Minimum leakage endpoint, `alpha=0.001` in at least one layer | 1 |
| Minimum depth, `D=1` | 1 |
| Maximum depth, `D=8` | 1 |

Overlaps explain why these counts sum to more than 22. No top-32 candidate
touches the maximum response lag, maximum input scale, or diagnostic maximum
state budget.

## Scientific Interpretation

Relative to the frozen named-control baseline, the best combined R1A/R1B
candidate reduces training location MAE by 59.62%, one-step location MAE by
60.07%, recursive location MAE by 1.60%, and internal DGP-integrated aCRPS by
0.78%. These are internal selector results only. The gain is promising but too
small to justify skipping the predeclared stability sequence.

R1B identifies a broad and stable fit-capable region rather than a final model.
The upper leakage and short-lag boundary pressure justifies exactly one bounded,
Laplace-specific local expansion. The expansion must preserve the three existing
unprotected fixtures, fixed reservoir-seed contract, pure-reservoir readout,
identity inter-layer maps, recursive predictive-mixture operator, and all
protected-data barriers.

## Frozen Evidence

| Artifact | SHA-256 |
|---|---|
| `r1b_final_manifest.csv` | `617bb36e9a64dd37fd85bbf00b501216148179b5716f1e61990c6fd9c3fdefea` |
| `r1b_decision.csv` | `8c24851d8005ba3b1b7e73fae05cdb63266b21e5b06c5c25a4c92dd870add53a` |
| `r1b_postscreen_decision.csv` | `4c3af9890f0532f25aa2ca5d65c460bdacde0dfbf834774ffe3452db9753634e` |
| `r1ab_scores.csv` | `99f2886557b4f6e9bb8657c177b0fe9bde44567b182cdb92d5dc7643d036aef0` |
| `r1ab_aggregate.csv` | `ee4fd0bf97ed4140d659e4e9740e711cabfd80520dfff5c3095ce959223f043f` |

These identities were recomputed directly from the completed runtime before this
closeout was committed. The next stage must verify them again before freezing
its worker plan.

## Authorized Next Stage

Create one additive local-expansion branch from this closeout. Generate 1,024
unique candidates as 32 deterministic neighbors around each of the 32 stable
fit-capable anchors, evaluate them on the three existing selector fixtures
(3,072 workers), and freeze R2 after completion. Repeated architecture expansion
is prohibited. R2, not the local expansion, decides which candidates advance to
the ten-origin stability gate.

