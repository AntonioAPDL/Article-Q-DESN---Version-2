# Normal Bridge R2 full-origin closeout

Date: 2026-12-10

## Decision

The Normal Bridge R2 full-origin confirmation is complete. All 1,263
candidate-fixture workers and all three full-origin oracle workers finished
without execution failure, warning, contract disqualification, or protected
evaluation access. R2 freezes a 576-worker R3 plan and does not launch it.

The completed evidence selects `normal_bridge__aoa_v1_1849` as the best
fit-capable numerical candidate. Its mean origin-marginal DGP-integrated aCRPS
is `0.3382282`, training location MAE is `0.0440625`, horizon-one location MAE
is `0.04280858`, and recursive location MAE is `0.2271793`.

The historical authority `normal_bridge__aoa_v1_0001` is finite,
functionally valid, and joint-backend eligible, but fails the unchanged R2 fit
safeguard. It is retained in R3 only as a reporting reference. It is not the
numerical winner and cannot become a promotion candidate unless a later stage
independently satisfies its frozen eligibility rules.

The prior three-origin local-expansion winner
`normal_bridge__aoa_local1_v1_0256` is retained under the same reference-only
rule. It is also finite, functionally valid, and joint-backend eligible, but it
fails the full-origin fit safeguard. Keeping both older controls in R3 permits
matched reservoir-seed comparisons without weakening numerical eligibility.

## Finalizer correction

The original finalizer incorrectly required the historical authority to be
fit-capable before R2 could close. That requirement conflicted with the
scientific purpose of retaining the authority as a comparison reference. The
correction separates these roles:

- the numerical winner and ordinary R3 frontier members must be fit-capable,
  joint-backend eligible, and hard-functional-valid;
- the historical authority may be retained only as an explicitly labelled
  reference when it is joint-backend eligible and hard-functional-valid;
- the prior local-expansion winner is retained under the same explicit
  reference-only rule;
- a functionally invalid authority remains a hard failure;
- worker evidence is verified against the exact control commit and module that
  executed it, while the finalizer records its own later control identity.

No worker was rerun, relabelled, or rewritten. All 1,263 score rows remain
bound to worker control commit
`c28489625ac4ddcd457988ff59a01a1ac9036725` and module SHA-256
`7ec0657a9b2cb1a7d388fef6f92117f01536cf7e1a667a9c6d1f677a049af9d7`.
The definitive corrected finalizer commit is
`c8fc7b36db0344cf1ae6add08b09ba7167d6bbb2`.

## Frozen outputs

Scientific runtime root:

`application/cache/joint_qdesn_normal_r1a_v1_20261210/scenarios/normal_bridge`

| Artifact | SHA-256 |
| --- | --- |
| `r2_scores.csv` | `5821e2058227144b14b31464a15c22ce37a116c9d3e402548c7108bdb94b67c5` |
| `r2_aggregate.csv` | `9142521bccb43632839f0984c561ff7a62810dbd3901e8e862f504a47e61658f` |
| `r2_frontier.csv` | `369958f0a183a18a139d8731d5c62d65dccf2d6034658b7cca5a67da1969577f` |
| `r2_decision.csv` | `01f45d3f9bb624befc06b90763ae304de35939059f0dbd3204ea02233753a56a` |
| `r2_control_provenance.csv` | `48d030e293333f05240ebbcfb29460344e18e24bd569acb82ea4f3040efee7b8` |
| `r2_final_manifest.csv` | `8bb679f52d5075b287667526cac80303b339a38cffca17c85d7936e825b93cfe` |
| `r3_worker_plan.csv` | `1782b6d6655a6102525d4c883678a8dddf9fb4f856cc5b10641fe37a36ea0454` |
| `r3_plan.sha256` | `968cd4242174808a69df5b9adde9495cca868a270f7272cd0c7372e60fc02b92` |

The R3 plan contains 64 candidates and 576 workers: three selector fixtures
times three reservoir seed offsets (`0`, `101`, `202`) per candidate. Every
worker uses calibration origins 1 through 10. The frontier has 62 eligible
promotion candidates plus two labelled comparison references.

## Verification

The following checks passed under pinned R 4.6.0:

- focused R2 contract test: 19 checks with production preflight;
- exact additive source guard: 37 checks and three mutation rejections;
- predecessor local-expansion contract test: 14 checks;
- predecessor exact source guard: 33 checks and three mutation rejections;
- shell syntax, R parsing, and `git diff --check`;
- final-manifest verification: 10 of 10 artifacts match size and SHA-256;
- runtime health: 3 of 3 oracle workers and 1,263 of 1,263 R2 workers complete,
  with zero failed or remaining workers;
- R3 cardinality, candidate multiplicity, seed-offset, origin, and protected-
  access invariants.

## Next gate

R3 must be implemented on a separate continuation branch rooted at this
closeout. It may consume only the frozen R3 plan and existing unprotected
fixtures. R3 must preserve the Normal Bridge forecasting operator, fit-first
rules, full ten-origin validation, and no-protected-evaluation boundary. It
must stop after selecting the architecture/RHS frontier; final VB, MCMC, score
reconstruction, article changes, and integration remain downstream gates.
