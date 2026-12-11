# JOINT Normal Bridge local-expansion closeout

## Final state

The single authorized Normal Bridge local architecture expansion completed on
Muscat under pinned R 4.6.0. All 3,072 candidate-fixture workers are terminal,
all produced finite selector scores, and none failed, emitted warnings, became
contract-disqualified, or loaded a protected row. The controller exited zero.

The lane is closed at
`LOCAL1_COMPLETE_R2_FROZEN_NOT_LAUNCHED`. It froze an R2 plan but did not
execute R2, open the protected evaluation window, repeat the local expansion,
fit RHS or quantile models, modify article assets, integrate, or publish.

## Immutable identities

- Scientific branch: `work/joint-qdesn-normal-r1a-v1-20261210`.
- Scientific HEAD: `e70124a1da864fa547e75fdcbf5efcdf5e15bfc3`.
- Control branch:
  `work/joint-qdesn-normal-local-expansion-v1-20261210`.
- Executed control HEAD: `ad8a8d01cc3a54e909f48350d1aeb1015788e6e0`.
- Local worker-plan SHA-256:
  `10f5890dd24451d8c03ff7759692d542a826de560a0c5fefd20a4a2ea1a90760`.
- Capacity-receipt SHA-256:
  `94e69853ab9c8a2cb8529763fa329506a621cab69ea03b9f8c1b2cf39cbff7df`.
- R2 worker-plan SHA-256:
  `f1ab21335ff7d1896274c3234e241b6b5533261554fc4cb305f95af3878dc499`.

The signed capacity receipt records 11 distinct physical CPU IDs, 15 reserved
physical cores, 163 GiB free on `/data`, and 458 GiB available memory at
launch. Every numerical worker was single-threaded and affinity-bound.

## Outcome

The expansion evaluated 1,024 previously unseen candidates on the same three
internal selector fixtures, for 3,072 local score rows. Combining the local
rows with R1A and R1B gives 27,648 score rows for 9,216 unique candidates.

The combined fit-first assessment contains:

- 421 fit-capable candidates;
- 401 candidates improving the matched internal baseline;
- 253 fit-capable local candidates; and
- 243 local candidates improving the baseline.

The descriptive winner is `normal_bridge__aoa_local1_v1_0256`, with mean
internal DGP-integrated aCRPS 0.339718597511587. The previous broad-screen
winner `normal_bridge__aoa_v1_2716` scores 0.339966853319878, a difference of
0.000248255808291. This small selector-score difference is not a promotion
claim; it motivates the already frozen R2 stability comparison.

R2 contains all 421 eligible candidates, each evaluated on the three frozen
selector fixtures with origins 1 through 10. Its plan contains 1,263 workers
and zero protected fixture references.

## Artifact pins

| Artifact | SHA-256 |
| --- | --- |
| `local1_candidate_registry.csv` | `2bed4e77019688743e8e73d520d7dfba08657a034e33976baab33f55c779aa96` |
| `local1_freeze_manifest.csv` | `0cf4e889dccb4f51b473b2c02f00e8daad2d051eec78e5044376fb69303bb5bd` |
| `local1_scores.csv` | `7f5fb5a000f6b6235c8f005262c625df1ddc9df6d8d3f79111f611d256d27998` |
| `r1ab_local1_scores.csv` | `e652b479dc9d73dba6bcecd16c55504edf4c60abce86381bf3d278c489cd6691` |
| `r1ab_local1_aggregate.csv` | `797f316239806669ac6538ec6de2601ad2c6c10d0ae1269c39f8eefc8325f1ff` |
| `local1_final_decision.csv` | `c3d9a7df2283f1cc59594f593fdc9855cfba2aca4a053ea1f23bfebe470a375d` |
| `local1_final_manifest.csv` | `f8555b910cce98e525abc43ce78da53a78eaebdf9cdcbe07906fb56bb3dce35c` |
| `local1_final_manifest_verification.csv` | `dba8b71c4479c11d562a8bf258a0b27451dc833c6b5c42a1a926ea33c5c23ad5` |
| `r2_worker_plan.csv` | `f1ab21335ff7d1896274c3234e241b6b5533261554fc4cb305f95af3878dc499` |

The final manifest has 10 rows and all 10 independently verify.

## Verification

The following passed under pinned R 4.6.0:

- Normal local-expansion focused test, including the production runtime;
- Normal local-expansion exact source guard: 33 checks and three mutation
  rejections;
- inherited Normal R1A focused test and exact source guard;
- inherited Normal R1B focused test and exact source guard;
- generic all-scenario behavioral test;
- R parsing, launcher shell syntax, and `git diff --check`; and
- frozen-plan audits for candidate support, cardinality, uniqueness,
  scientific HEAD, plan hash, finite scores, and protected-path exclusion.

The generic execution fixture test was not applicable in this control worktree
because its unrelated historical campaign cache is intentionally absent. The
historical all-scenario exact-surface guard also correctly rejects additive
continuation files here; its original scientific surface remains validated in
the frozen R1A worktree. Neither guard was skipped, changed, or weakened.

## Required next action

Create a dedicated R2 continuation from this closeout, pin the artifacts above,
and run only the frozen 1,263-worker R2 plan. Do not regenerate candidates,
repeat the local expansion, open protected data, or launch downstream RHS/VB/
MCMC work until R2 has completed and its stability decision has been audited.
