# JOINT student-t local-expansion closeout

## Final disposition

The single authorized local expansion for `student_t_location_scale` is
complete. All 3,072 corrected candidate-fixture workers terminated without a
failure, the final manifest verifies, and the lane closed as
`LOCAL1_COMPLETE_R2_FROZEN_NOT_LAUNCHED`.

The local search did not replace the R1B winner. The retained candidate is
`student_t_location_scale__aoa_v1_2952`, with mean origin-marginal
DGP-integrated finite-grid score 0.396729824568523 and training location MAE
0.039913545717796. Relative to the matched baseline score 0.3990286, its score
improves by 0.002298775431477, or 0.576093%.

The best local candidate is
`student_t_location_scale__aoa_local1_v1_0437`, sourced from
`student_t_location_scale__aoa_v1_0146`. It ranks second with score
0.396743404781319 and training location MAE 0.041610183689155. Its score is
0.000013580212796, or 0.003423%, above the retained winner. This is close
support for the selected neighborhood, but not a numerical win.

The local screen materially enriched the viable frontier: 251 of 1,024 local
candidates were fit-capable and 96 improved the baseline. Across R1A, R1B,
and local evidence, 472 of 9,216 candidates are fit-capable and 147 improve
the baseline. Local candidates occupy 15 of the top 20 and 71 of the top 100
ranks. The correct conclusion is therefore to retain the existing winner
while carrying the full eligible frontier into R2, not to reopen screening.

## Frozen authority

- Scientific branch: `work/joint-qdesn-student-t-location-scale-v1-20261204`.
- Scientific HEAD: `31460efca76482ca596112e6d12a0e20d21b158f`.
- Control branch:
  `work/joint-qdesn-student-t-local-expansion-v1-20261205`.
- Executed control HEAD: `cbf3f3f699833a60b64bdae7c0e586d0077af441`.
- Correct local worker-plan SHA-256:
  `9ee9472a2f6c70c34f4794ce2bad2c13d86ff55c92a33b72f725d61099dd28bb`.
- Runtime root:
  `application/cache/joint_qdesn_student_t_r1a_v1_20261204/scenarios/student_t_location_scale`
  in the frozen scientific worktree.

The selector used only the three unprotected internal fixtures, teacher
forcing between origins, recursive 30-step forecasting within each origin,
and the frozen K7 finite-grid score. The final 990-row evaluation window was
absent from every selector fixture. No protected score was computed or read.

## Provenance correction

The first launch attempt received a caller-supplied control identity that was
not the actual full Git commit. It was stopped before finalization and all of
its artifacts were preserved, but made ineligible for reuse, under
`aborted_local1_wrong_control_head_20261205T2330Z`. Its abort receipt has
SHA-256
`867b75e10a6fe7d3b4dfdb862b4b6c50ad954d44dda2e26b8a1fa593b37014a3`.

The root correction makes preparation, preflight, and finalization derive the
control branch and HEAD directly from command-line Git and reject a mismatched
caller identity. The corrected campaign was then freshly prepared and run.
No artifact from the quarantined attempt entered the final packet.

## Execution and verification

| Check | Result |
| --- | --- |
| Local candidates | 1,024 unique, previously unseen |
| Candidate-fixture workers | 3,072/3,072 complete |
| Failed workers | 0 |
| Combined candidates | 9,216 |
| Fit-capable candidates | 472 |
| Baseline-improving candidates | 147 |
| Final-manifest entries | 10/10 verified |
| Protected rows opened | 0 |
| Repeated local expansion | Forbidden |
| Article or Overleaf changes | None |

Focused local-expansion tests, its exact additive source guard and mutation
checks, R parsing, shell syntax, and `git diff --check` all passed under pinned
R 4.6.0 before production launch. The R1A and R1B focused tests also passed in
this continuation lane; each predecessor's exact-surface guard passed in its
own frozen worktree, where no later authorized additions are present. The
production preflight reproduced exactly 1,024 candidates and 3,072 workers.
The detached launcher exited with status zero.

Key final artifact SHA-256 values:

| Artifact | SHA-256 |
| --- | --- |
| `local1_scores.csv` | `a7764ee74e3f2e7975d3ed383e2000b267196207b287206b542a95b168d567d3` |
| `r1ab_local1_scores.csv` | `42e821b5f797f7514b9b2b1e3ccd5f059128afa0951902071d520fa4844ed14e` |
| `r1ab_local1_aggregate.csv` | `2d9addeb346873dff6efde106e5990591eeadaea03e6a10c7ff44834c674a542` |
| `local1_comparison.csv` | `564dd2563177f676bdf7ec1ef9590e069857ff24ba186aaf9a8ab9a572b7484f` |
| `local1_final_decision.csv` | `f1d05bbc34bca8374b62eb68f430275531adc78673df37ebbfcd9406cdb609d1` |
| `local1_health.csv` | `505b7dedabdd10b0843b2b3adc7895c402fe4e17b8a3ae45b98c56955e718ba0` |
| `local1_final_manifest.csv` | `48a6dbef257d1b845466f531dae0f14d1ae17015ad1b0b915944a1aa7a13926c` |
| `local1_final_manifest_verification.csv` | `dba8b71c4479c11d562a8bf258a0b27451dc833c6b5c42a1a926ea33c5c23ad5` |
| `r2_worker_plan.csv` | `32d5a400e4ac9ed1351ea384dffb463f8f664d1585cb2a0e7f1c6bedd3597ffd` |

## Next gate

R2 is frozen over 472 eligible candidates, three unprotected selector
fixtures, and all ten internal calibration origins, for 1,416 workers. It is
not launched. Running R2 requires a separately named continuation lane that
pins this closeout and the R2 plan hash. The continuation must re-verify the
scientific and control identities, preserve the original fit-first selector,
and keep the protected evaluation closed.

This lane does not authorize another local expansion, quantile VB or MCMC,
protected evaluation, dense-grid fitting, article replacement, integration,
or Overleaf publication.
