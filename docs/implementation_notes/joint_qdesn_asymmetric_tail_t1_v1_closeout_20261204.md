# JOINT asymmetric-tail T1 closeout

Date: 2026-12-04

## Scope and decision

T1 is complete. It qualified the lower and upper AL tails for the three frozen
M1 profiles on fresh, unprotected fixtures. It did not reopen architecture or
median-prior selection, inspect the final evaluation window, update article
assets, fit exAL or joint models, or launch S1.

The final state is
`T1_COMPLETE_S1_CHALLENGERS_FROZEN_BASELINE_PENDING_NOT_LAUNCHED`:

- 3 of 3 origin-marginal oracle workers completed;
- 54 of 54 tail workers completed;
- zero failed or contract-disqualified workers;
- all three profiles passed the fit and functional gates;
- two profiles advanced to the frozen S1 challenger plan;
- zero raw and contract crossing pairs were recorded; and
- no protected row was opened or persisted.

This is an intermediate scientific closeout, not an article result or an
integration request.

## Frozen identities

- Scientific worktree:
  `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_asymmetric_tail_r1a_v1_20261203`
- Scientific branch: `work/joint-qdesn-asymmetric-tail-r1a-v1-20261203`
- Scientific HEAD: `4fae1006d8b67622c61853e05d085e8fb32e0165`
- Control branch: `work/joint-qdesn-asymmetric-tail-t1-v1-20261204`
- Completed-worker control HEAD: `c4b3a08b47dfdf463aa7d2472721e8f3d9728747`
- Completed-worker module SHA-256:
  `9f5bc997a3fdbf3325cecdff35d96e1f196f9c97941d0f304c6864fa1bfff789`
- Frozen T1 worker-plan SHA-256:
  `9de63ff3a6c65dd7e4f15edc1f624bf1eb3ed0d156e3b718c64bee6e8aaa2597`
- Frozen oracle-plan SHA-256:
  `5da887183ba316e146642d22d5ea90bb33cfdce30df98219421083667aca251d`

## Forecast and score contract

Each profile was refit on three fresh fixtures and three reservoir seeds.
Teacher forcing occurred between ten internal origins, with 30 recursive steps
within each origin. The median AL posterior-predictive mixture alone generated
future response inputs. The lower and upper fits were evaluated on those same
component state paths. Paired workers reproduced identical median paths and
feedback hashes.

The selector was the normalized known-DGP three-level score

`0.25 S_0.05 + 0.50 S_0.50 + 0.25 S_0.95`.

This is a sparse qualification score, not aCRPS. The final seven-level aCRPS
remains reserved for the completed MCMC score packet.

## Selected challengers

| Rank | Profile | H2 parent | RHS tau0 | AL tau0 | Mean score | Worst score | Lower fit worst | Median fit worst | Upper fit worst |
| ---: | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | `m1_rank02_scale07` | `h2_rank02_zeta01` | 100,000 | 100,000 | 0.351239381 | 0.368848795 | 0.084517 | 0.045112 | 0.178429 |
| 2 | `m1_rank01_scale07` | `h2_rank01_zeta01` | 1,000,000 | 1,000,000 | 0.351268155 | 0.369171339 | 0.084517 | 0.045112 | 0.178429 |

The score gap is approximately `2.88e-05`; it is descriptive selector evidence,
not a decisive difference. Both profiles passed all competence thresholds.
Neither generated raw or contract crossings, convergence reviews, particle
reviews, or warnings.

## Frozen S1 boundary

T1 created five fresh S1 fixtures and a ten-row challenger plan. The historical
authority baseline remains explicitly pending operator-matched normalization.
S1 must add that baseline to form the complete 15-worker comparison before any
promotion decision. T1 cannot launch S1.

The historical authority is
`asymmetric_laplace_tail__aoa_v1_0001`, sourced from
`asymmetric_laplace_tail__stronger_0001`. It must be refit under the same
forecast operator and score contract as the challengers.

## Runtime evidence

Ignored runtime root:

`/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_asymmetric_tail_r1a_v1_20261203/application/cache/joint_qdesn_asymmetric_tail_r1a_v1_20261203/scenarios/asymmetric_laplace_tail`

| Artifact | SHA-256 |
| --- | --- |
| `t1_decision.csv` | `4423280d47fc4fc048798f1a388159eab4b634221a4a786081252354136e07e6` |
| `t1_selected.csv` | `c79ce609947e2cfc4ae313c09179b4015080aa71889926d950f1e380d4948340` |
| `t1_aggregate.csv` | `e6822785fe61633d743ebc79dba789f047438317323284af1109de37e2cd89fe` |
| `t1_paired_scores.csv` | `3366d6eb95de66a050aa677ab1be6f6bb91e78012d79c940877846f84b9ee67e` |
| `t1_final_manifest.csv` | `13a75cc3dc5db6b6a6bf9b70c415fb82b78750d66cd73c52e0f175a971674ab9` |
| `t1_final_manifest_verification.csv` | `981ea241dc297b48e91810a275abd2c2976d1eb3af16494624681c046881a237` |
| `s1_challenger_plan.csv` | `0845fe18abcbf38da759f6a17b60e1b59b61ac8c92c0706916a2a1f94e0f2470` |
| `s1_fixture_manifest.csv` | `44d3dc27ff4d28f747c02da13fa0a93ea0dddd6fe59aadca7e40f080523450f5` |

The T1 final manifest verifies 10 of 10 entries. The oracle manifest verifies 4
of 4 entries. All 54 worker manifests exist and cover 432 artifact rows. The
candidate-independent oracle bank occupies approximately 616 MiB, the tail
workers 6.3 MiB, and the S1 fixtures approximately 1 MiB.

## Verification completed

- production-aware T1 test: 19 checks, pass;
- T1 exact additive source guard: 36 checks, pass;
- inherited M1, RHS, R3, and recursive-mixture focused tests: pass;
- T1 manifest: 10/10 verified;
- oracle manifest: 4/4 verified;
- worker inventory: 54/54 manifests and 432 artifact rows; and
- launcher exit status: zero.

The old generic all-scenario execution test could not run because its ignored
historical default runtime has been retired from both the control and scientific
worktrees. Its scientific protections are covered here by the frozen runtime
preflight, exact predecessor-byte guard, and focused transition tests; the test
itself was not changed or weakened.

## Next action

Implement S1 on a new branch descending from this closeout. Prepare and verify
five candidate-independent oracle banks, refit the two challengers and matched
authority on all five fixtures, run a sentinel, and complete the 15-worker
comparison. Do not update article assets or integrate this intermediate stage.
