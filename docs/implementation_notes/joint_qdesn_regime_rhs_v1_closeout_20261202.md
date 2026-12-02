# JOINT Regime-Shift Operator-Aligned RHS V1 Closeout

Date: 2026-12-02

Status: `H2_COMPLETE_M1_FROZEN_NOT_LAUNCHED`

Integration status: **not an integration handoff**. This is an intermediate,
reproducible scientific closeout whose only authorized continuation is the separately
implemented operator-aligned M1 quantile stage.

## Source Identity

| Item | Value |
|---|---|
| Control branch | `work/joint-qdesn-regime-rhs-v1-20261202` |
| Control implementation HEAD | `8240c3a4ae1211efc4d5f6f56ae8c29a512a66b3` |
| Frozen scientific branch | `work/joint-qdesn-all-scenario-operator-aligned-base-v1-20261129` |
| Frozen scientific HEAD | `aee8181eab15dcd7c87b8733a5af43550cebeb01` |
| Selected R3 architecture | `regime_shift__aoa_v1_2548` |
| Runtime scenario root | `application/cache/joint_qdesn_all_scenario_operator_aligned_v1_20261129/scenarios/regime_shift` in the frozen scientific worktree |

The control branch was clean, pushed, and `0/0` relative to its upstream before any
parallel worker launch. Every worker records both source and control identities, the
control-module hash, plan hash, fixture hash, and oracle hash.

## Completion

| Stage | Expected | Completed | Failed | Contract-disqualified | Hard functional pass | Converged | Warnings |
|---|---:|---:|---:|---:|---:|---:|---:|
| H1 global scale | 90 | 90 | 0 | 0 | 90 | 90 | 0 |
| H2 slab calibration | 288 | 288 | 0 | 0 | 288 | 288 | 0 |
| Total | 378 | 378 | 0 | 0 | 378 | 378 | 0 |

No protected row was loaded. No article, bibliography, manuscript, Overleaf, or
authoritative-main file was changed. No worker remains active.

## Decisions

### H1

All ten global scales were fit-capable. The four advanced scales were:

| Rank | `tau0` | Mean DGP-integrated score | Worst-context score |
|---:|---:|---:|---:|
| 1 | 1 | 0.4703316363 | 0.4819960269 |
| 2 | 100000 | 0.4703321292 | 0.4819957599 |
| 3 | 10000 | 0.4703321293 | 0.4819957597 |
| 4 | 1000 | 0.4703321477 | 0.4819957469 |

These are near ties. H1 was therefore used to retain plausible scales, not to claim a
meaningful scientific ordering.

### H2

All 32 scale/slab profiles were fit-capable. Twenty-four profiles satisfied the
predeclared support rule. The selected profile was:

- H2 ID: `h2_rank02_zeta08`;
- normal-RHS `tau0`: `100000`;
- fixed `zeta2`: `64`;
- mean DGP-integrated score: `0.469688935277211`;
- matched learned-slab reference: `h2_rank02_zeta01`;
- selected-minus-reference mean delta: `-0.000643193882519`;
- favorable matched contexts: `6/9`;
- favorable reservoir-seed means: `2/3`.

The fixed slab is selected because even a small mean improvement is promotable when it
recurs across the frozen matched contexts. No convergence criterion was used as an
unnecessary hard barrier.

The three supported profiles frozen for M1 are the `zeta2=64` profiles at `tau0`
`100000`, `10000`, and `1000`. Their displayed scores are effectively tied; retaining
all three in M1 avoids false precision.

## Comparison With R3 Ridge Architecture

| Metric | R3 ridge | Selected H2 RHS | Relative change |
|---|---:|---:|---:|
| Mean DGP-integrated score | 0.4697168955 | 0.4696889353 | -0.006% |
| Worst DGP-integrated score | 0.4828146690 | 0.4821179235 | -0.144% |
| Mean training location MAE | 0.0859711380 | 0.0730409721 | -15.040% |
| Worst training location MAE | 0.1096049087 | 0.0928414244 | -15.294% |
| Mean horizon-one location MAE | 0.0852873441 | 0.0712979541 | -16.403% |
| Worst horizon-one location MAE | 0.1187878670 | 0.1192567279 | +0.395% |
| Mean recursive location MAE | 0.2721791938 | 0.2714048663 | -0.284% |
| Worst recursive location MAE | 0.3205983767 | 0.3216594023 | +0.331% |

Interpretation: RHS calibration materially improves the mean and worst training fit and
the mean one-step diagnostic. It only marginally improves the recursive score, while
worst-context horizon-one and recursive errors are essentially unchanged and remain
inside the frozen safeguards. This is valuable initializer calibration, not evidence of
a large final forecast gain.

## Frozen M1 Plan

The closeout freezes but does not execute 216 M1 workers:

- three supported H2 profiles;
- eight AL `tau0` multipliers;
- three selector fixtures;
- three reservoir seeds;
- all ten internal rolling origins.

`m1_worker_plan.csv` has exactly 216 unique IDs and nine matched contexts per quantile
profile. M1 requires a dedicated operator-aligned AL median implementation and tests;
the H1/H2 launcher rejects `m1` by construction.

## Evidence Hashes

| Artifact | SHA-256 |
|---|---|
| `h1_worker_plan.csv` | `554adbbc74a22bfa4f6e502d32fccc31d9f2c386c4b6c862dcc9a59b208c3923` |
| `h1_decision.csv` | `baace78fee214e52be97d6a51854cc7790c049d8ac2f73dcdfa9e98115163e4b` |
| `h1_selected.csv` | `344ede7fdfc1b41126ba6a1cc10f27eaa17ff935191db73b7aa2ab7c810875dc` |
| `h1_final_manifest.csv` | `66bd3f53c1ba3ef9798118d8bed23a55fd999907b4bfda3821fb2897a7571fc3` |
| `h2_worker_plan.csv` | `c2c1568f34410f39b93e90e5930b67abe7bb4283a312e37a9243f66961b5c2f4` |
| `h2_decision.csv` | `a6019c66d00257c24cd2f9822fd088d51c6f62a0e549b22737ce7dc06f0b98dc` |
| `h2_selected.csv` | `909757d77a0c8ee8235d14cd8052a035d05a4c2121a99142fc36fad0deb8687f` |
| `h2_shortlist.csv` | `f3888c5de38f75d8d580839f4a40e3bd856bbafda004ba7118df05105e46daa1` |
| `h2_reference_contrasts.csv` | `312790aa492189cca2566c43c15f4185dea06250788b91bdfe64c8c83030e9ff` |
| `h2_final_manifest.csv` | `877afab8bca57f23b376f3e27d1211fb964563a168616ff5deb07d8ff74e9b92` |
| `m1_worker_plan.csv` | `f96d6f07bc7c89a905f4bbaa424a775615919fb14e1175cda4dfd95cac66b68a` |

Both final-manifest verification tables contain only verified rows. H1 retains 540
runtime files (6,660,732 bytes); H2 retains 1,728 files (20,876,965 bytes). These
ignored runtime artifacts must remain outside Git and must not be cleaned before the M1
continuation is frozen and independently verified.

## Tests

All tests used pinned R 4.6.0:

- `test_joint_qdesn_all_scenario_operator_aligned_v1.R`: 27 checks, pass;
- `test_joint_qdesn_all_scenario_operator_aligned_v1_execution.R`: 28 checks, pass;
- `test_joint_qdesn_regime_r3_v1.R`: 9 checks, pass;
- `test_joint_qdesn_recursive_predictive_mixture.R`: pass;
- `test_joint_qdesn_regime_rhs_v1.R`: 15 local checks, pass;
- `test_joint_qdesn_regime_rhs_v1.R`: 17 checks with production preflight, pass;
- `git diff --check`: pass;
- launch-time H1 and H2 production preflights: pass.

## Required Next Action

Implement and test M1 on a new dedicated continuation branch descending from this
closeout. Preserve the 216-row M1 plan unchanged. Use AL only at the median, the same
operator-aligned recursive predictive-mixture policy, the same unprotected contexts,
and the corrected unbounded-scale AL kernel. Do not launch M1 until that implementation
has an immutable control commit, complete target/kernel accounting, production
preflight, and capacity receipt.
