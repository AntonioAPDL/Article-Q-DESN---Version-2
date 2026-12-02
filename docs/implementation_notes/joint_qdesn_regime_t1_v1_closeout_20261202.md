# Regime-Shift T1 Tail Qualification Closeout

## Scope and terminal state

This closeout records the completed regime-shift T1 stage. T1 evaluated the
lower and upper AL quantile fits for the three profiles frozen by M1. It did
not reopen architecture selection, inspect protected evaluation rows, fit
joint or exAL models, launch S1, modify article assets, or integrate an
intermediate result.

The terminal decision is
`T1_COMPLETE_S1_CHALLENGERS_FROZEN_BASELINE_PENDING_NOT_LAUNCHED`.
All 54 model workers and all three independent DGP-oracle workers completed
without failure. The finalizer froze two challengers, five fresh S1 fixtures,
and ten challenger-fixture rows. S1 remains blocked until the current
authority is normalized under the same forecast operator and fixture contract.

## Frozen identities

- Scientific worktree:
  `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_all_scenario_operator_aligned_base_v1_20261129`
- Scientific branch:
  `work/joint-qdesn-all-scenario-operator-aligned-base-v1-20261129`
- Scientific HEAD:
  `aee8181eab15dcd7c87b8733a5af43550cebeb01`
- Control worktree:
  `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_regime_t1_v1_20261202`
- Control branch:
  `work/joint-qdesn-regime-t1-v1-20261202`
- Execution control HEAD:
  `b9202055ef1616250f406d3045570ad488c5b5c1`
- Frozen T1 plan SHA-256:
  `ef70171caae0359e69a44befade23ba8c77354f15cf57f9cdd2d9073b57bac70`
- T1 oracle plan SHA-256:
  `fea317cc8f8b91218f0db8ea8192d7e19fcc457df3ad1a538080db6e0fd9100c`

The ignored runtime is under
`application/cache/joint_qdesn_all_scenario_operator_aligned_v1_20261129/scenarios/regime_shift`
in the scientific worktree. The tracked closeout branch contains code,
contracts, tests, and documentation only.

## Forecast and score contract

Each worker refitted the matched normal-RHS initializer, the median AL model,
and one AL tail model on a fresh unprotected fixture. Thirty-two common-random-
number posterior components represented the approximations. Only the median
AL posterior-predictive mixture generated future responses for the recursive
lag buffer. The tail model reported its quantile on the resulting shared state
paths. Teacher forcing occurred only between rolling origins.

The lower and upper workers for every matched context reproduced an identical
median path and feedback hash. The selector was the predeclared normalized
three-level known-DGP score

`0.25 S_0.05 + 0.50 S_0.50 + 0.25 S_0.95`.

This sparse diagnostic is not aCRPS. Realized scores, fit and horizon-one
oracle recovery, recursive recovery, crossings, warnings, convergence, and
particle stability remained diagnostics.

## Health audit

| Gate | Result |
| --- | ---: |
| DGP-oracle workers | 3/3 complete, 0 failed |
| T1 workers | 54/54 complete, 0 failed |
| Paired lower/upper contexts | 27/27 |
| Finite score rows | 54/54 |
| Hard functional passes | 54/54 |
| Protected rows opened | 0 |
| Worker warnings | 0 |
| Convergence-review contexts | 0 |
| Particle-review contexts | 0 |
| Identical paired median paths | 27/27 |
| Maximum paired median-path difference | 0 |
| Raw crossing pairs | 0 |
| Contract crossing pairs | 0 |
| Final-manifest verification | 10/10 |
| Oracle-manifest verification | 4/4 |

Total worker runtime was 1,144.3 seconds, the slowest worker took 39.6
seconds, and maximum recorded worker RSS was 584.5 MiB. These are aggregate
worker diagnostics, not wall-clock estimates for a later confirmation stage.

## Profile results

| Rank | Profile | Normal tau0 | AL tau0 | Multiplier | Mean DGP score | Worst DGP score | Mean realized score | Fit-capable |
| ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| 1 | `m1_rank01_scale06` | 100,000 | 200,000 | 2.00 | 0.439681191 | 0.440841829 | 0.430018782 | yes |
| 2 | `m1_rank03_scale04` | 1,000 | 500 | 0.50 | 0.439704541 | 0.440918005 | 0.429849596 | yes |
| 3 | `m1_rank03_scale02` | 1,000 | 10 | 0.01 | 0.439707019 | 0.440938713 | 0.430054495 | yes |

The mean primary-score spread from first to third is about `2.58e-05`.
Consequently, the numerical ordering is descriptive and is not evidence of a
decisive scientific difference. The frozen rule advances the best two profiles
without imposing a positive minimum improvement threshold. Both selected
profiles satisfy every separate lower-tail, median, upper-tail, and horizon-one
fit-competence gate.

## Frozen S1 inputs

The selected profiles are `m1_rank01_scale06` and
`m1_rank03_scale04`. Each appears on five fresh S1 fixtures, yielding ten
challenger rows. The S1 challenger plan SHA-256 is
`4a541807775d260bc21fd0decae5e02baac06117e06dadc368f0a6df7b958f80`.
The S1 fixture-manifest SHA-256 is
`eadcb341cd80d463322200158cd664ccea45d90d91899417e9c9b688e919a4d8`.
No S1 fixture persists a protected row.

The authority baseline is intentionally absent from this plan. Before S1 can
run, a separate continuation must identify the exact current authority and
evaluate it on the same five fixtures with the same median-driven recursive
operator, DGP-oracle bank, posterior-component count, origins, scoring rule,
and target/kernel provenance. Challenger and authority rows must then be
combined into one frozen matched plan. Reusing an older score from a different
operator or fixture is not valid normalization.

## Artifact hashes

- T1 final manifest:
  `f9101a7d749507937b95999e518cd813faf38b6733628cc83fe0ca2fe5efc830`
- T1 decision:
  `80f0ee173772e62cacf6b0f5fa425159c47383e1c13bd86298834eac7a80b2e5`
- T1 selected profiles:
  `85b6a8a9281c0750ba66231512005cb1e43320c5b3f2d10a33bdab97525d345f`
- Oracle final manifest:
  `ef4d47165d885bb578f52aa3fc6b5f69c6d4966749b307c8ade14672154180d8`

## Verification completed

The following checks passed under pinned R 4.6.0:

- `application/tests/test_joint_qdesn_regime_t1_v1.R` (16 checks);
- production-environment T1 preflight (18 checks);
- `application/tests/test_joint_qdesn_regime_m1_v1.R` (22 checks);
- `application/tests/test_joint_qdesn_regime_rhs_v1.R` (15 checks);
- `application/tests/test_joint_qdesn_regime_r3_v1.R` (9 checks);
- `application/tests/test_joint_qdesn_recursive_predictive_mixture.R`;
- launcher shell syntax;
- `git diff --check`;
- all worker, oracle, and final-manifest verifications.

## Decision and next action

T1 is complete and needs no rerun. There are no active T1 jobs and no failed
units to repair. Do not integrate this intermediate stage or update article
claims.

The next dedicated continuation should implement only matched S1 authority
normalization, freeze the combined authority-plus-challenger plan, pass a
single production sentinel, and then run the five matched fixtures. S1 must
retain the existing rule: a challenger may replace the authority when its
matched mean primary score is smaller, at least three of five fixtures favor
it, fit competence is retained, contract crossings remain zero, and no
unstable functional mode drives the result. Overlapping intervals neither
block promotion nor establish equivalence.

T1 is ready for its S1 continuation, but it is not ready for repository or
article integration.
