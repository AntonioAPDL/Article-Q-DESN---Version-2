# JOINT regime-shift M1 closeout

Date: 2026-12-02

## Scope and decision

M1 is complete. It calibrated the median-AL RHS scale for the frozen
regime-shift architecture and the three frozen H2 parent profiles. It did not
open protected rows, change the architecture, update article assets, launch
T1, or rerun any M1 worker during closeout.

The final state is `M1_COMPLETE_T1_FROZEN_NOT_LAUNCHED`:

- 216 of 216 M1 workers completed;
- zero failed or contract-disqualified workers;
- 24 of 24 AL profiles passed the corrected fit and horizon-one safeguards;
- 13 profiles met the predeclared matched-reference support rule;
- three profiles advanced to the frozen 54-worker T1 plan;
- no protected row was opened or persisted.

This is a scientific stage closeout, not an article result and not an
integration request.

## Frozen identities

- Scientific worktree: `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_all_scenario_operator_aligned_base_v1_20261129`
- Scientific branch: `work/joint-qdesn-all-scenario-operator-aligned-base-v1-20261129`
- Scientific HEAD: `aee8181eab15dcd7c87b8733a5af43550cebeb01`
- Control branch: `work/joint-qdesn-regime-m1-v1-20261202`
- Completed-worker control HEAD: `3d14d1fe262825b33dfe6683b195df167abd8b75`
- Completed-worker module SHA-256: `ba4e891400c1f7cecd8f74b82607db27663bd62438130a32a9c7111ff3a69170`
- Corrected closeout control commit: `a051344b7da0e04c51e2a58b4387340d937cf1b2`
- Frozen M1 worker-plan SHA-256: `f96d6f07bc7c89a905f4bbaa424a775615919fb14e1175cda4dfd95cac66b68a`

The completed-worker identities remain pinned separately from the corrected
closeout identity. This permits post-processing correction without pretending
that the workers ran under later code.

## Closeout correction

The first finalizer attempt compared AL worst-context fit diagnostics with the
normal-likelihood H2 parent. All 24 AL profiles consequently failed only that
gate, although all 216 workers were finite, functionally valid, converged under
the screening contract, and stable under the posterior-component split.

That comparison changed both likelihood and posterior target. It was therefore
not a valid parity gate for selecting an AL prior scale. The corrected rule
compares every AL challenger with the multiplier-one AL profile belonging to
the same frozen H2 parent. The normal H2 diagnostics remain in the aggregate
packet for context but do not determine AL eligibility.

The correction changes only the closeout reference and provenance checks. It
does not alter a target, initializer, fit, recursive forecast, score, or worker
artifact. No M1 worker was rerun.

## Selected profiles

| Rank | Profile | H2 parent | AL multiplier | AL tau0 | Mean score | Matched delta | Gain | Favorable contexts | Favorable seeds |
| ---: | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | `m1_rank01_scale06` | `h2_rank02_zeta08` | 2 | 200000 | 0.681846492 | -0.000269379 | 0.0395% | 6/9 | 3/3 |
| 2 | `m1_rank03_scale02` | `h2_rank04_zeta08` | 0.01 | 10 | 0.681919196 | -0.000163352 | 0.0239% | 6/9 | 3/3 |
| 3 | `m1_rank03_scale04` | `h2_rank04_zeta08` | 0.5 | 500 | 0.681933492 | -0.000149056 | 0.0219% | 6/9 | 3/3 |

Lower DGP-integrated expected median quantile score is better. These gains are
small and are selection evidence only. They must not be described as decisive
or article-ready until the fresh tail qualification has completed.

All selected profiles passed their matched AL fit safeguards. Their worst
training quantile MAE values were 0.116814 or lower against limits near
0.128495. Their worst horizon-one quantile MAE values were 0.115652 or lower
against limits near 0.132985. There were zero convergence-review contexts,
zero particle-review contexts, and zero recorded warnings across all profiles.

## Frozen T1 stage

The closeout created three fresh unprotected fixtures and a 54-row T1 plan:

- three selected M1 profiles;
- two tail levels, 0.05 and 0.95;
- three fresh DGP replicates;
- three reservoir seed offsets;
- zero protected rows;
- status frozen, not launched.

The T1 worker-plan content SHA-256 is
`ef70171caae0359e69a44befade23ba8c77354f15cf57f9cdd2d9073b57bac70`.
T1 requires its own worker implementation, tests, capacity audit, sentinel,
and launch decision. M1 closeout does not authorize silently crossing that
stage boundary.

## Runtime evidence

Ignored runtime root:

`/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_all_scenario_operator_aligned_base_v1_20261129/application/cache/joint_qdesn_all_scenario_operator_aligned_v1_20261129/scenarios/regime_shift`

Key hashes:

| Artifact | SHA-256 |
| --- | --- |
| `m1_decision.csv` | `811be2d2e2c5066abcaa31843888af5fa357b72c4f79babc3b0cc3ec6c7d5197` |
| `m1_selected.csv` | `c830448c9280737ee04d4815e91c9addc1ef31041a4d16f651117a4d738d4a6c` |
| `m1_final_manifest.csv` | `9775b163aa37d42875dda0c284eb275aa9890b5f565a2e70a0933a592abca75f` |
| `m1_final_manifest_verification.csv` | `9014a471f4bd41d1ca1dd309be8847aeb9be426fe1c35cfcaacf7bc41ce28cb9` |
| `t1_worker_plan.csv` | `ef70171caae0359e69a44befade23ba8c77354f15cf57f9cdd2d9073b57bac70` |
| `t1_fixture_manifest.csv` | `a876eff36cdee71a0c5437a24d49f7eb743adf04402e7f91d3c1c7a98e6bf38b` |

The final manifest verifies 12 of 12 entries. All 216 worker manifests verify,
covering 1,296 worker artifacts. The M1 worker directory occupies about 30 MiB;
the fresh T1 fixtures occupy about 572 KiB.

## Verification completed

- `test_joint_qdesn_regime_m1_v1.R`: 24 checks with production preflight, pass.
- `test_joint_qdesn_regime_rhs_v1.R`: 15 checks, pass.
- `test_joint_qdesn_regime_r3_v1.R`: 9 checks, pass.
- `test_joint_qdesn_all_scenario_operator_aligned_v1_execution.R`: 28 checks, pass.
- `test_joint_qdesn_recursive_predictive_mixture.R`: pass.
- M1 launcher shell syntax: pass.
- Corrected runtime rule audit: 216 workers, 24 profiles, 24 fit-capable,
  13 supported, and 13 satisfying both gates.
- Final-manifest verification: 12/12 pass.
- Worker-manifest verification: 216/216 pass, 1,296 artifact rows.

## Next action

Implement and test T1 on the frozen 54-row plan, then run a sentinel before any
full launch. Do not reopen M1 screening, use article fixtures, update article
assets, or integrate an intermediate regime-shift result. Only a final scenario
packet that survives T1 and later confirmation should be handed to the
integration coordinator.
