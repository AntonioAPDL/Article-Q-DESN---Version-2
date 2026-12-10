# JOINT Laplace Bridge local-expansion closeout

## Final state

The single authorized `laplace_bridge` local architecture expansion completed
successfully on 2026-12-10. The terminal state is
`LOCAL1_COMPLETE_R2_FROZEN_NOT_LAUNCHED`.

- Frozen scientific branch: `work/joint-qdesn-laplace-r1a-v1-20261209`.
- Frozen scientific commit: `613b0c0bccbc60878a2f15863ca6e34ae240bb85`.
- Control branch:
  `work/joint-qdesn-laplace-local-expansion-v1-20261209`.
- Executed control commit: `9d1db66dd1fa542f036fb740ae80d2e18406ea33`.
- Runtime root, relative to the scientific worktree:
  `application/cache/joint_qdesn_laplace_r1a_v1_20261209/`.

No protected evaluation row, article asset, Overleaf payload, RNNC or K-grid
runtime, other scenario, or integration branch was opened or changed.

## Execution result

The design contained 1,024 unique candidates from 32 stable R1A/R1B anchors,
with 32 deterministic perturbations per anchor. Every candidate was evaluated
on the same three internal selector fixtures.

| Gate | Result |
|---|---:|
| Local workers | 3,072 / 3,072 complete |
| Execution failures | 0 |
| Contract disqualifications | 0 |
| Worker warnings | 0 |
| Finite primary scores | 3,072 / 3,072 |
| Protected rows loaded | 0 |
| Unique local candidates | 1,024 |
| Balanced three-fixture candidates | 1,024 / 1,024 |
| Combined R1A/R1B/local workers | 27,648 / 27,648 |
| Combined candidates | 9,216 |
| Final-manifest entries verified | 10 / 10 |
| R2 candidates frozen | 412 |
| R2 workers frozen | 1,236 |
| R2 launched | No |

The run used 12 distinct physical Muscat cores, one numerical thread per
worker, while preserving the required headroom. Launch capacity was 170 GiB
free on `/data` and approximately 457 GiB available memory. Total worker CPU
time was 9,414.55 seconds; mean worker time was 3.06 seconds and the maximum
was 4.74 seconds. The controller and detached wrapper both exited zero.

## Scientific result

| Group | Candidates | Fit-capable | Baseline-improving |
|---|---:|---:|---:|
| R1A/R1B broad screen | 8,192 | 219 | 70 |
| Local expansion | 1,024 | 193 | 74 |
| Combined | 9,216 | 412 | 144 |

The local expansion produced the new rank-one candidate
`laplace_bridge__aoa_local1_v1_0126`. It has five layers with widths
`8;14;20;14;8`, retains all 64 states, uses one response lag, input scale
`0.004`, strongly persistent layer-specific leakage including the expanded
`0.9999` endpoint, and radii ranging from approximately 0.683 to 1.114. The
readout contract remains intercept plus all reservoir states, identity layer
maps, no dimension reduction, and no raw-input bypass.

Its mean origin-marginal DGP-integrated aCRPS is `0.3595091770`, versus
`0.3623841000` for the matched named control. Relative to that baseline it
improves training-location MAE by 75.30%, one-step location MAE by 78.48%,
recursive-location MAE by 1.82%, and the primary score by 0.79%. It is stable
across all three selector fixtures.

Local candidates occupy 20 of the combined top 32, and all top-32 candidates
are fixture-rank stable. Twenty remain on a declared broad-search boundary.
That endpoint evidence is retained, but the frozen stopping rule permits only
one local architecture expansion. A second expansion would add selection
multiplicity after the predeclared resolution step. The correct next gate is
full ten-origin confirmation of all 412 fit-capable candidates.

## Verification receipts

| Artifact | SHA-256 |
|---|---|
| `local1_worker_plan.csv` | `2fa8d0b3bd974854bbae8c8bdc0ae18da587c9010e5eb6079e57ba0c5b24ee96` |
| `local1_final_manifest.csv` | `542f791764d0f6f3240282a2b93a3c8aeca88e5b671116fb0a19ff647ceea1e9` |
| `local1_final_manifest_verification.csv` | `dba8b71c4479c11d562a8bf258a0b27451dc833c6b5c42a1a926ea33c5c23ad5` |
| `local1_final_decision.csv` | `692bd8e3bbfd3c77ee421cea80fd55f690a8b28e2835a6f48e6a41b98a999801` |
| `local1_comparison.csv` | `c53d6b359f4d58c42bcc0e14abf4b0ee654cb2cb29accb13b12f0e8984aaa768` |
| `r1ab_local1_scores.csv` | `5d0f5e57dbb3cbe01a8b003d594d118169c910d7dddcbddac2976d0cb3ac9073` |
| `r1ab_local1_aggregate.csv` | `5802723b5d0d8d3bcd7e2983318c3a510b6a52632208682b3a6089a4ab2b7153` |
| `r2_worker_plan.csv` | `1a6cfbaa69c460263824b03a676136c1e5976591c25985744dbb4542113de604` |

The source guard, focused production test, inherited Laplace R1A/R1B tests,
R parsing, Bash syntax, `git diff --check`, every worker manifest, and the
terminal manifest all passed under pinned R 4.6.0.

## Next authorized stage

Create one additive R2 continuation from this closeout. R2 must evaluate the
frozen 412-candidate frontier on all ten internal rolling origins and the same
three unprotected fixtures, for exactly 1,236 candidate-fixture workers plus
three full-origin oracle workers. It must then freeze, but not launch, a
64-candidate/576-worker reservoir-seed R3 plan. Repeated expansion, protected
evaluation, RHS/VB/MCMC fitting, and intermediate integration remain outside
this closeout.
