# JOINT Normal Bridge R1B closeout

## Final state

The frozen `normal_bridge` R1B architecture screen completed successfully on
2026-12-10. Its terminal state is
`R1B_COMPLETE_LOCAL_EXPANSION_REQUIRED_NOT_PREPARED`.

- Frozen scientific branch: `work/joint-qdesn-normal-r1a-v1-20261210`.
- Frozen scientific commit: `e70124a1da864fa547e75fdcbf5efcdf5e15bfc3`.
- R1B control branch: `work/joint-qdesn-normal-r1b-v1-20261210`.
- Executed R1B control commit: `aa37fcfebb52f3374c81162de7f9e480de2d9d56`.
- Runtime root, relative to the scientific worktree:
  `application/cache/joint_qdesn_normal_r1a_v1_20261210/`.
- Scenario root: `scenarios/normal_bridge/` under that runtime root.

No protected evaluation row, article asset, Overleaf payload, RNNC or K-grid
runtime, other scientific scenario, or integration branch was opened or
changed.

## Execution result

| Gate | Result |
| --- | ---: |
| R1A workers | 12,288 / 12,288 complete |
| R1B workers | 12,288 / 12,288 complete |
| Combined workers | 24,576 / 24,576 terminal |
| Worker failures | 0 |
| Contract disqualifications | 0 |
| Candidate architectures | 8,192 |
| Fit-capable candidates | 168 |
| Baseline-improving candidates | 158 |
| Fixture-stable candidates among the top 64 | 64 / 64 |
| Top-32 boundary candidates | 23 / 32 |
| Boundary fraction | 0.71875 |
| Boundary trigger | 0.25 |
| Final-manifest entries verified | 9 / 9 |
| Protected rows loaded | 0 |

The detached controller and scientific finalizer exited zero. The launch used
15 distinct physical Muscat cores with one numerical thread per worker and
retained the required physical-core, memory, and disk reserve.

## Scientific result

The matched fixed-specification control has mean training-location MAE
`0.0735885204`, horizon-one location MAE `0.0409267423`, and
origin-marginal DGP-integrated aCRPS `0.3438626108`.

The combined rank-one candidate remains the R1A architecture
`normal_bridge__aoa_v1_2716`. It has three layers with widths `41;28;15`,
retains all 84 states, uses one response lag and input scale `0.05`, and has
mean training-location MAE `0.04164623`, horizon-one location MAE
`0.03751123`, and primary recursive score `0.3399669`. Relative to the matched
control, these values improve training fit by approximately 43.4%, horizon-one
fit by approximately 8.35%, and the recursive score by approximately 1.13%.

R1B materially improved coverage: 19 of the combined top 32 candidates came
from tranche B. Its best candidate, `normal_bridge__aoa_v1_5730`, scored
approximately `0.3399767`, nearly tied with the retained R1A leader. All top
64 candidates are fixture-rank stable.

The expansion trigger is structural rather than numerical. Among the top 32,
13 candidates touch the upper leakage endpoint `alpha = 0.9995`, nine use the
minimum response lag, five use minimum depth, five use the minimum input
scale, two use the minimum retained-state budget, and one touches the maximum
spectral radius. Some candidates touch more than one endpoint, yielding 23
boundary candidates overall. The single predeclared local expansion is
therefore required before full-origin R2 confirmation. Reopening the complete
broad registry or using protected evaluation data is not justified.

## Verification receipts

| Artifact | SHA-256 |
| --- | --- |
| `r1b_worker_plan.csv` | `b431e2d53b52cc8ec7fa988034c48c1a03c38b048f1fbbfc1e056f87ee920641` |
| `r1b_final_manifest.csv` | `4e65f0d3ad5ddd0f130a35e6067982958372bdfc31cc6782d0d4ecc14ad94dc5` |
| `r1b_final_manifest_verification.csv` | `4dde429844a40e7669910c0b46aaaa4082dde731ff0cc8db7863db8e6b3f5c33` |
| `r1b_decision.csv` | `9a06a81f0d8adfe24e9e5af9fa6534cd2553e4299e9f003a7362ef99a8a7c014` |
| `r1b_postscreen_decision.csv` | `4957e84e43228ba8552c9bdaf60259d0e53407c50f41927eb24b828371aa9c0e` |
| `r1ab_scores.csv` | `1845873a37a4e691f8c7a8804dc4e55da6f6def5d222234222e8d1bb94833e0c` |
| `r1ab_aggregate.csv` | `46c85ef593275f1a82192a783cedd291cbaf78c49ab72a3acaf330a76b08aee1` |
| `r1ab_coverage.csv` | `3a11559506a60cdaf9e5477461f704f2c5d0606530a34896c1c208d1a1db3727` |
| `r1b_control_provenance.csv` | `da1ab15c89fc140e874ae7606113f891da0a33d6a76adcc67ecb95e51c13d0dc` |

Every worker artifact manifest and every terminal-manifest row verified by
byte count and SHA-256. The R1B focused tests, exact additive source guard and
mutation tests, inherited campaign regressions, R parsing, Bash syntax, and
`git diff --check` passed under pinned R 4.6.0 before launch.

## Next authorized stage

Create one additive Normal local-expansion continuation from this closeout.
It may generate at most 1,024 unique perturbations from the stable combined
top-32 anchors and evaluate them on exactly the same three development-only
selector fixtures. It must target the observed endpoint neighborhoods, retain
the pure-DESN and recursive predictive-mixture contracts, freeze but not
launch the subsequent R2 plan, and prohibit a second local expansion.

