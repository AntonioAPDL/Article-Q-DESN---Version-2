# JOINT Laplace Bridge R2 closeout

## Final state

The `laplace_bridge` full-origin ridge confirmation completed successfully on
2026-12-10 at 01:03:58 EST. The terminal state is
`R2_COMPLETE_R3_FROZEN_NOT_LAUNCHED`.

- Scientific branch: `work/joint-qdesn-laplace-r1a-v1-20261209`.
- Scientific commit: `613b0c0bccbc60878a2f15863ca6e34ae240bb85`.
- R2 control branch: `work/joint-qdesn-laplace-r2-v1-20261210`.
- Executed control commit: `a86adcc77f8eaff68146111278efe4a5c3dea8f4`.
- Scenario root, relative to the scientific worktree:
  `application/cache/joint_qdesn_laplace_r1a_v1_20261209/scenarios/laplace_bridge/`.

No protected evaluation row, RHS/VB/MCMC stage, article asset, main branch,
Overleaf payload, RNNC result, or other scenario was opened or changed. Runtime
evidence remains ignored in the frozen scientific worktree.

## Execution result

R2 evaluated all 412 fit-capable broad/local candidates on the three existing
unprotected selector fixtures and all ten teacher-forced internal origins. It
used the unchanged recursive Gaussian posterior-predictive-mixture forecast
operator and the separately frozen full-origin DGP oracle.

| Gate | Result |
| --- | ---: |
| Full-origin oracle workers | 3 / 3 complete |
| Candidate-fixture workers | 1,236 / 1,236 complete |
| Execution failures | 0 |
| Contract disqualifications | 0 |
| Worker warnings | 0 |
| Protected rows loaded | 0 |
| Worker manifests verified | 1,236 / 1,236 |
| Worker artifact entries verified | 2,472 / 2,472 |
| R2 final-manifest entries verified | 10 / 10 |
| Oracle final-manifest entries verified | 4 / 4 |
| Fit-capable candidates | 361 / 412 |
| Baseline-improving candidates | 229 / 412 |
| Local fit-capable candidates | 177 |
| Local baseline-improving candidates | 121 |

The Muscat capacity receipt records eight distinct physical workers on CPUs
`16,17,18,19,20,21,22,23`, 20 additional free physical cores at launch, 169
GiB free under `/data`, and 462 GiB available memory. The detached controller
and scientific pipeline both exited with status zero.

## Scientific decision

R2 selects `laplace_bridge__aoa_local1_v1_0089` under the frozen full-origin
score and fit-capability rule. The architecture has four layers with widths
`9;11;8;4`, 32 retained states, one response lag, leakage `0.9999` in every
layer, spectral radii
`0.03884944002;0.06556431204;0.09227918406;0.11899405607`, recurrent
probability `0.006751999286`, input probability `0.1398192936`, input scale
`0.01`, and reservoir seed `202609250`. The readout remains an intercept plus
all reservoir states, with identity inter-layer maps and no raw-input bypass.

| Candidate | R2 rank | Mean aCRPS | Worst aCRPS | Training MAE | H1 MAE | Recursive MAE | Stable |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| Selected `local1_v1_0089` | 1 | 0.357602057 | 0.3581897 | 0.0275583 | 0.0264178 | 0.2142677 | Yes |
| Local-screen incumbent `local1_v1_0126` | 10 | 0.357690763 | 0.3585752 | 0.0227347 | 0.0227643 | 0.2124894 | No |
| Historical control `aoa_v1_0001` | 171 | 0.3619492 | 0.3644950 | 0.0920498 | 0.0903215 | 0.2378452 | No |

Relative to the historical control, the R2 selection improves mean aCRPS by
1.2010%, training MAE by 70.06%, horizon-one MAE by 70.75%, and recursive MAE
by 9.91%. Relative to the local-screen incumbent, it improves mean aCRPS by
only 0.02480% while training, horizon-one, and recursive MAE are respectively
21.22%, 16.05%, and 0.84% higher. The selected candidate is nevertheless rank
stable across fixtures; the local-screen incumbent is not. This small
score-versus-fit tradeoff is unprotected selector evidence and requires R3
reservoir-seed confirmation before architecture closure.

R2 froze a 64-candidate score-diversity frontier containing the historical
authority and numerical winner. Crossing it with three fixtures and reservoir
seed offsets `0`, `101`, and `202` produced exactly 576 R3 workers. R3 was not
launched by this branch. Repeated architecture expansion remains forbidden.

## Verification receipts

The following checks passed under pinned R 4.6.0:

- R2 focused test: 15 checks;
- R2 exact additive source guard: 37 checks and three mutation rejections;
- local-expansion regression: 14 focused and 33 source checks;
- R1B regression in its frozen worktree: 20 focused and 33 source checks;
- launcher shell syntax and `git diff --check`;
- all worker, oracle, and terminal manifests recomputed independently by size
  and SHA-256; and
- clean, synchronized scientific and control branches.

The R1B source guard intentionally rejects later additive branches; its passing
regression was therefore run in the frozen R1B worktree, preserving rather than
weakening the historical authorization boundary.

| Artifact | SHA-256 |
| --- | --- |
| R2 source manifest | `440da56cc8fd85d90ac06aa3f5f80cbcd7f6ef18b5230ef90226a4f1b9390a2e` |
| `r2_final_manifest.csv` | `57c3f2935bb2266e8700f3e5f92e27973fc64f9678bc7956f4f55e6cfa2167dd` |
| `r2_decision.csv` | `6c5f27a38ab92248613602949c0ac5d7556a15591747fd576f6f364fef2e1a5d` |
| `r2_oracle_final_manifest.csv` | `25dc707facaf966e55690439ea765fb73589e2905a8f9efa6d29bef6bbaab2f9` |
| `r2_scores.csv` | `8cc025c572eb339f5c3e1316c36c66926f419181f34965645c83c02be940fd42` |
| `r2_aggregate.csv` | `82eb6c0fb71eaa6207b2b664efcf0d6e164c855b5fa2e2e4a51450fc0f39516f` |
| `r3_worker_plan.csv` | `3102215b365f70a6559e8298169fad207240b1c935cc9189c2f22ac1f4e1c5d1` |

## Next authorized phase

The only authorized next phase is R3 reservoir-seed robustness confirmation of
the frozen 64-candidate frontier. R3 must preserve all ten internal origins,
the three unprotected fixtures, the frozen seed offsets, and the same
forecast/scoring contract. It must stop after selecting a seed-robust
architecture. RHS calibration, quantile VB/MCMC, protected evaluation,
article integration, and Overleaf work remain blocked until their respective
gates close.
