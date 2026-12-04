# JOINT asymmetric-tail R2 full-origin confirmation

## Decision

Proceed with one narrow R2 confirmation of the already frozen asymmetric-
Laplace-tail frontier. Do not reopen architecture screening, repeat the local
expansion, inspect protected evaluation rows, or launch the downstream R3
robustness plan in this lane.

The completed local expansion found a near tie rather than evidence for another
search. The broad winner (`asymmetric_laplace_tail__aoa_v1_2080`) has mean
origin-marginal score `0.373065377370923`. The local winner
(`asymmetric_laplace_tail__aoa_local1_v1_0182`) has score `0.3731018`, about
0.010 percent higher, while improving recursive location MAE by about 4.27
percent. R2 therefore resolves stability across all ten internal origins before
any reservoir-seed confirmation.

## Frozen inputs

| Item | Frozen value |
| --- | --- |
| Scenario | `asymmetric_laplace_tail` |
| Scientific branch | `work/joint-qdesn-asymmetric-tail-r1a-v1-20261203` |
| Scientific HEAD | `4fae1006d8b67622c61853e05d085e8fb32e0165` |
| Control parent | `6cabe83fda7e57d787dd4486715662de184150f4` |
| Local closeout manifest | `54cea479b9e5812cf0329c746677066ee360195471661a0390f2e433e35f3f4a` |
| Local closeout decision | `36485bc95227474f5821dc5649b0750a5c69830b2220b1f4dde0bd78a5a1461e` |
| R2 worker plan | `4d7122ff4858441985759758c695b1d9e266f00e204f15fc49ff3c3f0a28198e` |
| Candidates | 536 |
| Existing selector fixtures | 3 |
| Internal origins | 1 through 10 |
| R2 workers | 1,608 |

All fixtures are pre-existing unprotected selector fixtures. The evaluation
realization and article fixture remain closed.

## Execution design

1. Verify the frozen local-expansion closeout, plan, fixture hashes, scientific
   branch and commit, dedicated control branch, pinned R 4.6.0, host, storage,
   memory, and physical-core reserve.
2. Build a separate immutable three-worker oracle bank covering all ten
   calibration origins. Historical three-origin oracle artifacts are not
   modified or reused as if they covered ten origins.
3. Score each of 536 candidates on each of three fixtures with the unchanged
   Gaussian posterior-predictive mixture operator: 1,608 workers total.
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

R2 may create only ignored runtime artifacts beneath the existing asymmetric-
tail scenario root: the dedicated oracle bank, R2 workers, health and score
tables, contrasts, the frozen R3 plan, manifests, provenance, and capacity
receipts. The tracked lane contains controls and documentation only.
