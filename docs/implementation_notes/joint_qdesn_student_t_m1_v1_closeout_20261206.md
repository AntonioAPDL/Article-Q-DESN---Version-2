# Student-t M1 closeout

## Scope

This lane calibrates only the independent AL median model for the frozen
`student_t_location_scale` case. It consumes the three case-specific RHS
frontier parents and the unprotected selector fixtures. It does not open the
protected evaluation realization, fit exAL, run MCMC, update article assets,
or integrate an intermediate result.

## Frozen identities

- Scientific branch: `work/joint-qdesn-student-t-location-scale-v1-20261204`
- Scientific HEAD: `31460efca76482ca596112e6d12a0e20d21b158f`
- Control branch: `work/joint-qdesn-student-t-m1-v1-20261206`
- Production control HEAD: `8d8a03d958f25f11ee2c6ac837cf1651ecda22c0`
- Private M1 plan SHA-256: `3141bb88a4f968e53db4d415f57aa9a5b5176b9957dce9403d80160e5f0a42d5`
- Source R2 oracle manifest SHA-256: `1051288c692420051c0a2d396e43e09f61f9e1512f3e578932594ff3ee566114`

## Execution result

| Gate | Result |
| --- | ---: |
| Planned workers | 216 |
| Completed workers | 216 |
| Failed workers | 0 |
| Contract-disqualified workers | 0 |
| Fit-capable profiles | 24 |
| Supported parent profiles | 3 |
| Selected profiles | 3 |
| Protected rows opened | 0 |
| T1 workers frozen | 54 |
| T1 launched by this lane | No |

The run used 13 distinct physical Muscat cores and retained three free physical
cores beyond the other active campaigns. All production workers record control
HEAD `8d8a03d9`, the pinned R 4.6.0 runtime, the frozen plan hash, and complete
target and effective-control identities.

## Scientific decision

The scale-one AL reference remained the selected profile for each of the three
RHS parents. The leading profile is `m1_rank03_scale05`, based on the one-layer
24-state architecture with three response lags and normal/RHS `tau0 = 1e5`.
Its mean DGP-expected recursive median score is `0.5716700945`.

The other retained profiles are `m1_rank01_scale05` and
`m1_rank02_scale05`, with mean scores `0.5717304515` and `0.5725208270`.
No positive tuning gain was claimed: all selected rows are their own matched
scale-one references. Retaining all three is the planned diversity policy for
fresh tail calibration, not evidence that they are predictively equivalent.

## Orchestration repair

The first production attempt completed every worker but its closeout controller
failed because the generic AOA collector searched for `m1_worker_plan.csv`
instead of the intentionally private `rhsf_m1_worker_plan.csv`. No scientific
worker failed and no result was selected from that attempt.

The root contract was repaired by adding private-plan-aware health and collection
functions, fail-closed plan-hash verification, and a current-control sentinel
receipt check. Regression tests cover the private plan and stale-sentinel cases.
All 216 workers were then atomically regenerated under the corrected committed
control HEAD before finalization; mixed-control evidence is rejected.

## Frozen outputs

| Artifact | SHA-256 |
| --- | --- |
| `m1_final_manifest.csv` | `193580180ff6d84ae8574df1c47e86d53779109ecc83e3358b158538347eb8b3` |
| `m1_decision.csv` | `22b5854c7d13b76b6ba4020d67d88c29b87da683c271e9289d996944c9ad1b4c` |
| `m1_selected.csv` | `7b188f7a052cd4a31323110bef75a3001da864be6ddec7d46e275cb25f79d136` |
| `m1_scores.csv` | `ff62a0614b22ffa6162d2918457bea901d2af2d09cf11660338f9cb300bd328c` |
| `t1_worker_plan.csv` | `925e3d7e396158ec062c77d11fcbf30b124ef0ae61cf3b9bf79184f9dd9b5fec` |
| `t1_fixture_manifest.csv` | `7a059b27448e325465b8d1df315117d09d4ba58458ec9d1290f8109cbc071ea0` |

The final manifest verification contains 12/12 verified entries.

## Verification

- Student-t M1 focused checks: 27 passed.
- Exact additive M1 source guard: 35 passed.
- Student-t R3 regression checks: 10 passed.
- Student-t RHS frontier checks: 14 passed.
- Recursive predictive-mixture regression: passed.
- Corrected unbounded-scale AL-kernel regression: passed.
- Exact-M0 post-recovery regression: passed.
- Shell syntax, `git diff --check`, runtime manifest verification, and branch
  synchronization: passed.

## Next action

Create a separate T1 continuation branch from this closeout. Consume only the
frozen 54-row T1 plan and selected M1 initializer registry, calibrate AL at
`tau = 0.05` and `0.95` on the fresh unprotected fixtures, and freeze the
matched S1 plan. Do not integrate M1 separately and do not launch final VB or
MCMC until T1 and S1 close under their own gates.
