# JOINT student-t R2 full-origin confirmation

## Decision

Proceed with one narrow R2 confirmation of the already frozen student-t
location-scale frontier. Do not reopen architecture screening, repeat the local
expansion, inspect protected evaluation rows, or launch the downstream R3
robustness plan in this lane.

The completed local expansion found a near tie rather than evidence for another
search. The retained broad winner (`student_t_location_scale__aoa_v1_2952`)
has mean origin-marginal score `0.396729824568523` and training location MAE
`0.039913545717796`. The best local candidate
(`student_t_location_scale__aoa_local1_v1_0437`) has score
`0.396743404781319`, only `0.003423` percent higher, and training location MAE
`0.041610183689155`. Local candidates materially enriched the viable frontier,
but did not displace the winner. R2 therefore tests the complete 472-candidate
fit-capable frontier across all ten internal origins before reservoir-seed
confirmation.

## Frozen inputs

| Item | Frozen value |
| --- | --- |
| Scenario | `student_t_location_scale` |
| Scientific branch | `work/joint-qdesn-student-t-location-scale-v1-20261204` |
| Scientific HEAD | `31460efca76482ca596112e6d12a0e20d21b158f` |
| Control parent | `472e262dbb5f10f3e6463f620617e0f3682cb619` |
| Local closeout manifest | `48a6dbef257d1b845466f531dae0f14d1ae17015ad1b0b915944a1aa7a13926c` |
| Local closeout decision | `f1d05bbc34bca8374b62eb68f430275531adc78673df37ebbfcd9406cdb609d1` |
| R2 worker plan | `32d5a400e4ac9ed1351ea384dffb463f8f664d1585cb2a0e7f1c6bedd3597ffd` |
| Candidates | 472 |
| Existing selector fixtures | 3 |
| Internal origins | 1 through 10 |
| R2 workers | 1,416 |

All fixtures are pre-existing unprotected selector fixtures. The evaluation
realization and article fixture remain closed.

## Execution design

1. Verify the frozen local-expansion closeout, plan, fixture hashes, scientific
   branch and commit, dedicated control branch, pinned R 4.6.0, host, storage,
   memory, and physical-core reserve.
2. Build a separate immutable three-worker oracle bank covering all ten
   calibration origins. Historical three-origin oracle artifacts are not
   modified or reused as if they covered ten origins.
3. Score each of 472 candidates on each of three fixtures with the unchanged
   Gaussian posterior-predictive mixture operator: 1,416 workers total.
4. Rank with the inherited fit-capability and baseline-improvement rules.
5. Freeze a 64-candidate frontier using the authority, numerical winner,
   observed candidate-role representatives, diversity strata, and rank fill.
6. Cross the frontier with three fixtures and reservoir-seed offsets
   `0;101;202`, yielding a 576-worker R3 plan.
7. Stop at `R2_COMPLETE_R3_FROZEN_NOT_LAUNCHED`.

The campaign is restart-safe only when scientific HEAD, worker-plan hash,
control HEAD, control branch, and control-module hash all match. Existing
artifacts with any incompatible identity are not combined.

## Resource policy

Execution is Muscat-only. Use at most 12 distinct physical cores, leave at
least eight physical cores outside the union of active and selected work, and
require at least 80 GiB free on `/data` and 128 GiB available memory. Every
worker is single-threaded and CPU-affined. The launch must fail closed when
these gates do not hold; waiting is preferable to competing with active K-grid
or RNNC work.

## Verification and stopping rules

- Parse every new R entry point and shell-check the launcher.
- Pass the focused unit test against synthetic artifacts.
- Pass the focused test against the real frozen R2 inputs without running a
  worker.
- Pass predecessor R1A, R1B, and local-expansion regressions.
- Pass the exact additive source guard and `git diff --check`.
- Require zero failed workers and complete manifests before finalization.
- Do not launch R3, protected confirmation, MCMC, article generation, or
  Overleaf work from this lane.

## Outputs

R2 may create only ignored runtime artifacts beneath the existing student-t
scenario root: the dedicated oracle bank, R2 workers, health and score
tables, contrasts, the frozen R3 plan, manifests, provenance, and capacity
receipts. The tracked lane contains controls and documentation only.
