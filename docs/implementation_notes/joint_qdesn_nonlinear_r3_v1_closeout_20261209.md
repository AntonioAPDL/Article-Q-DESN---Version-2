# JOINT nonlinear R3 closeout

## Final state

The `nonlinear_reservoir_friendly` reservoir-seed confirmation completed
successfully on 2026-12-09 UTC. The terminal state is
`R3_COMPLETE_ARCHITECTURE_SELECTED_DOWNSTREAM_NOT_LAUNCHED`.

- Scientific branch: `work/joint-qdesn-nonlinear-r1a-v1-20261207`.
- Scientific commit: `1694af33d5da5179d3108a919927550a96be7a91`.
- R3 control branch: `work/joint-qdesn-nonlinear-r3-v1-20261208`.
- Executed control commit: `3729cdc8ae361ef0212c1e874c0f79f4e6c7f889`.
- Scenario root, relative to the scientific worktree:
  `application/cache/joint_qdesn_nonlinear_r1a_v1_20261207/scenarios/nonlinear_reservoir_friendly/`.

No protected evaluation row, RHS/VB/MCMC stage, article asset, main branch,
Overleaf payload, RNNC model result, or other scenario was opened or changed.
Runtime evidence remains ignored in the frozen scientific worktree.

## Execution result

R3 evaluated the frozen 64-model R2 frontier on all three internal selector
fixtures and reservoir-seed offsets 0, 101, and 202. Every worker used all ten
teacher-forced internal origins and the unchanged recursive Gaussian
posterior-predictive-mixture forecast operator.

| Gate | Result |
| --- | ---: |
| Candidate-fixture-seed workers | 576 / 576 complete |
| Execution failures | 0 |
| Contract disqualifications | 0 |
| Worker warnings | 0 |
| Protected rows loaded | 0 |
| Worker manifests verified | 576 / 576 |
| Worker artifact entries verified | 1,152 / 1,152 |
| Final-manifest entries verified | 11 / 11 |
| Fit-capable candidates | 43 / 64 |
| Baseline-improving candidates | 41 / 64 |

The Muscat capacity receipt records 12 distinct physical workers on CPUs
`0,10,11,12,13,14,16,19,1,20,21,23`, 13 additional free physical cores at
launch, 174 GiB free under `/data`, and 433 GiB available memory. Every active
worker was independently observed with affinity to exactly one authorized CPU.
The detached scheduler and pipeline both exited successfully.

## Scientific decision

R3 selects `nonlinear_reservoir_friendly__aoa_v1_6558` under the frozen rule
`strict_mean_improvement_seed_context_supported`. The selected architecture is
a three-layer heterogeneous reservoir with widths `34;35;11`, no layer
reduction before the readout, 80 retained states, three response lags, leakage
values `0.9995;0.8582328517;0.6280703067`, spectral radii `1.16;1.16;1.16`,
recurrent probability `0.005` in every layer, input probability `0.01` in
every layer, and input scale `0.03`. The readout remains an intercept plus all
reservoir states, with identity layer maps and no raw-input bypass.

| Candidate | Eligible | Rank | Mean aCRPS | Worst aCRPS | Training MAE | H1 MAE | Recursive MAE | Seed range |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Selected `aoa_v1_6558` | Yes | 1 | 0.455752886 | 0.456706683 | 0.184290169 | 0.233417529 | 0.262826478 | 0.000144893 |
| R2 incumbent `aoa_v1_5699` | Yes | 7 | 0.456568800 | 0.461907800 | 0.196751000 | 0.236191300 | 0.263310300 | 0.002327292 |
| Pre-R2 winner `aoa_v1_1623` | No | 64 | 0.473134300 | 0.492974800 | 0.314666800 | 0.398164700 | 0.340456900 | 0.031480980 |
| Historical control `aoa_v1_0001` | Yes | 39 | 0.472752400 | 0.478620400 | 0.259165200 | 0.298188900 | 0.315126600 | 0.005822943 |

Relative to the R2 incumbent, the selected architecture improves mean aCRPS
by 0.1787%, worst-context aCRPS by 1.1260%, training MAE by 6.3333%,
horizon-one MAE by 1.1744%, recursive MAE by 0.1837%, and seed-range stability
by 93.7742%. It has lower matched score in six of nine contexts and two of
three reservoir-seed means. Relative to the historical control, it improves
mean aCRPS by 3.5959%, training MAE by 28.8909%, and recursive MAE by 16.5965%.

This is unprotected selector evidence. It supports an architecture decision;
it is not a protected-test or article-level predictive claim.

## Verification receipts

The following checks passed under pinned R 4.6.0:

- R3 focused test: 11 checks;
- R3 exact additive source guard: 37 checks and three mutation rejections;
- R2 regression in its frozen worktree: 15 focused and 37 source checks;
- R1B regression in its frozen worktree: 20 focused and 33 source checks;
- local-expansion regression in its frozen worktree: 14 focused and 33 source
  checks;
- R parsing, launcher shell syntax, and `git diff --check`;
- all 576 worker manifests recomputed by size and SHA-256; and
- all 11 terminal-manifest entries recomputed by size and SHA-256.

Historical source guards were intentionally run in their branch-pinned frozen
worktrees. They correctly reject a later additive branch and were not weakened.

| Artifact | SHA-256 |
| --- | --- |
| R3 source manifest | `c8cc5ee569701e588b4f8c82a678a5ff6a4f38c9cebf90c7ad0b96e3525fe325` |
| `r3_worker_plan.csv` | `6def47ae4b229d141bb1bd5a8d899bae79d792155c3b0240427de5146f8dbccf` |
| `r3_final_manifest.csv` | `ecc6a854ec88910ca5e86e13d40aee827b7687b43de9e4b9f98adefad8000aec` |
| `r3_aggregate.csv` | `67a0ed8dbd582a690b857a851b7dd0797742d19e7bde1d3339f7f511fb120a2f` |
| `r3_decision.csv` | `5bd1e5c8a4bd46c1fae9c79d140de123dc21733f3efe9ef577577d65865fd1a9` |
| `r3_selected_architecture.csv` | `c3252129f9b76d4c47507a4b1c18ebfc4666cce0482361f82ef2cd3827c7d532` |
| `r2_oracle_final_manifest.csv` | `78d488ae91dab301d581cb7990a260d79a7029b1cd12474a5d7c892da3f3df94` |

## Next authorized phase

R3 closes nonlinear ridge architecture selection. The only authorized next
phase is case-specific normal-RHS calibration on unprotected evidence. Bind it
from this closeout commit, preserve the selected architecture and seed-robust
frontier, and run F1, F2, and F3 in order. Do not expose the protected fixture,
open VB/MCMC early, integrate this scenario separately, or edit article/main/
Overleaf material.
