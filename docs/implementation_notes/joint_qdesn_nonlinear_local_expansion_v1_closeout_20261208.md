# JOINT nonlinear local-expansion closeout

## Final state

The single authorized `nonlinear_reservoir_friendly` local architecture
expansion completed successfully on 2026-12-08. The final state is
`LOCAL1_COMPLETE_R2_FROZEN_NOT_LAUNCHED`.

- Frozen scientific branch:
  `work/joint-qdesn-nonlinear-r1a-v1-20261207`.
- Frozen scientific commit:
  `1694af33d5da5179d3108a919927550a96be7a91`.
- Control branch:
  `work/joint-qdesn-nonlinear-local-expansion-v1-20261208`.
- Executed control commit:
  `9d78aefdecce285458c54c37e7f162493f3a9924`.
- Runtime root, relative to the frozen scientific worktree:
  `application/cache/joint_qdesn_nonlinear_r1a_v1_20261207/`.
- Scenario root:
  `scenarios/nonlinear_reservoir_friendly/` under that runtime root.

No protected final-evaluation row, article asset, Overleaf payload, RNNC
runtime, K-grid runtime, PriceFM runtime, or other scenario was opened or
changed. Runtime artifacts remain ignored in the frozen scientific worktree.

## Execution result

The design contained 1,024 unique local candidates from 32 stable R1A/R1B
anchors, with 32 deterministic perturbations per anchor. Every candidate was
evaluated on the same three internal selector fixtures.

| Gate | Result |
| --- | ---: |
| Local workers | 3,072 / 3,072 complete |
| Execution failures | 0 |
| Contract disqualifications | 0 |
| Worker warnings | 0 |
| Finite primary scores | 3,072 / 3,072 |
| Protected rows loaded | 0 |
| Unique local candidates | 1,024 |
| Balanced three-fixture candidates | 1,024 / 1,024 |
| Combined R1A/R1B/local workers | 27,648 / 27,648 terminal |
| Combined candidates | 9,216 |
| Final-manifest entries verified | 10 / 10 |
| R2 candidates frozen | 1,024 |
| R2 workers frozen | 3,072 |
| R2 launched | No |

The Muscat capacity receipt records 12 distinct physical workers on logical
CPUs `0,1,3-12`, ten reserved physical cores, 178 GiB free on `/data`, and 426
GiB available memory at launch. Every numerical worker used one thread at nice
level 10. The detached pipeline exit receipt is zero.

## Scientific result

The local expansion improved search density but did not replace the broad
screen winner.

| Group | Candidates | Fit-capable | Baseline-improving |
| --- | ---: | ---: | ---: |
| R1A/R1B broad screen | 8,192 | 2,603 | 1,522 |
| Local expansion | 1,024 | 313 | 246 |
| Combined | 9,216 | 2,916 | 1,768 |

The retained rank-one candidate remains
`nonlinear_reservoir_friendly__aoa_v1_1623`, with mean origin-marginal
DGP-integrated finite-grid score `0.457027611011`. Relative to the matched
baseline score `0.476614567261`, it improves the selector by 4.109%. It also
improves horizon-one MAE by 46.98% and recursive-location MAE by 13.84%, while
training-location MAE is 2.47% higher than the baseline.

The best local candidate is
`nonlinear_reservoir_friendly__aoa_local1_v1_0522`, at combined rank three
with score `0.457067691391`. It trails the retained winner by
`0.000040080380`, or 0.008770% relative to the winner. It uses eight width-2
layers, 16 retained states, one response lag, decreasing leakage ending at the
expanded `0.0005` lower endpoint, radii ending at the `0.005` lower endpoint,
recurrent probability `0.8032464669`, input probability `0.05805085004`, and
input scale `0.0125`.

Local candidates occupy 18 of the combined top 32, and all top-32 candidates
are stable across the three fixtures. Twenty-five of the top 32 still touch a
declared search boundary. That is useful frontier evidence, but the frozen
stopping rule permits exactly one local expansion. A second expansion would
increase selection multiplicity without a demonstrated improvement over the
stable incumbent. The scientifically appropriate next step is full ten-origin
confirmation of the frozen combined frontier.

## Verification receipts

The following checks passed under pinned R 4.6.0:

- local focused contract test in its branch-pinned worktree;
- exact additive local source guard and mutation checks;
- nonlinear R1A and R1B regression tests;
- R parsing, launcher shell syntax, and `git diff --check`;
- 3,072/3,072 terminal local workers with finite scores; and
- all ten final-manifest entries verified by size and SHA-256.

| Artifact | SHA-256 |
| --- | --- |
| `local1_final_decision.csv` | `5cd993cb4065a1fada54cb8b9f8276fa0cc02b4a38b1c1bb302e44c0af67497f` |
| `local1_comparison.csv` | `425cd99da9f400d88a9a7a6b4bb0fc9b799d9c83ad8841ace08a7a9861487f84` |
| `local1_health.csv` | `505b7dedabdd10b0843b2b3adc7895c402fe4e17b8a3ae45b98c56955e718ba0` |
| `local1_final_manifest.csv` | `9bf361d7592aa2ab14ffe16720c8320bd2b2bccb3c9df8571f590bd49c13bf2b` |
| `local1_final_manifest_verification.csv` | `dba8b71c4479c11d562a8bf258a0b27451dc833c6b5c42a1a926ea33c5c23ad5` |
| `r1ab_local1_scores.csv` | `64c6ef6af395d134c4f4b2fab8e86a0ff279bd6708e0aa103681d1d4a8221410` |
| `r1ab_local1_aggregate.csv` | `c5f36733ed51cba9a05db946852b2ac16b2b690d227b736acd2d1b907e60a0b1` |
| `r2_worker_plan.csv` | `936c5f1f2ff2ccd487a16652e2433c4283b8ad0b25e22799b1d86761ad31f25c` |

The frozen local worker-plan identity is
`02af9b0700b9c973aa8b1d9fe5b88c344c119e6b40d0e7da2ee8b7873e4d115d`.
The frozen R2 worker-plan identity is
`936c5f1f2ff2ccd487a16652e2433c4283b8ad0b25e22799b1d86761ad31f25c`.

## Next authorized decision

Do not repeat nonlinear architecture screening and do not integrate this lane
separately. The next scientific gate is a separately implemented ten-origin
R2 confirmation of the frozen 1,024-candidate plan. R2 must remain on the
unprotected selector fixtures and stop after freezing an unlaunched
reservoir-seed R3 plan. Protected evaluation, RHS, quantile VB, MCMC, article
projection, and publication remain outside this closeout.
