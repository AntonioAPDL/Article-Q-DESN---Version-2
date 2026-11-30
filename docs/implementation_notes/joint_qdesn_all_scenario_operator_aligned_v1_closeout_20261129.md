# JOINT all-scenario operator-aligned infrastructure v1 closeout

## Status

`INFRASTRUCTURE_COMPLETE_SENTINEL_PASS_REGIME_SHIFT_FROZEN_R1A_NOT_LAUNCHED`

This lane implements and verifies the common infrastructure required to apply
the closed persistent-heavy-tail procedure to the seven remaining simulation
scenarios. It does not contain a new scientific winner, an article update, or
an authorization to launch the regime-shift screen.

Ignored campaign-plan SHA-256:
`81f59ad872c3b159e31dc9b6168c7e9faafff744362a0ae2ef2534a9a3f90d65`.

## Git identity

- Worktree: `/data/jaguir26/local/src/Article-Q-DESN---Version-2__wt__joint_all_scenario_operator_aligned_base_v1_20261129`
- Branch: `work/joint-qdesn-all-scenario-operator-aligned-base-v1-20261129`
- Upstream: `origin/work/joint-qdesn-all-scenario-operator-aligned-base-v1-20261129`
- Frozen parent: `99ca362b4f973869c1b770309e0f923a1dd30b9f`
- Infrastructure commit: `362f48ecd005516d70bc853738fbabd1c75472e2`
- Selector alignment correction: `4ecd705dd10bcff6d93436fba91c481284664ba3`
- Functional-gate correction: `02b738e44a4a303c21c544718451f44e2a5be2c6`

The branch was pushed after every source correction. No merge to `main`,
article edit, Overleaf operation, or unrelated runtime mutation occurred.

## Implemented contract

- Eight scenario-specific deterministic registries, each containing 8,192
  candidate signatures and balanced 4,096-candidate A/B tranches.
- Fixed 500-row washout, 1,300-row development window, 1,000/300 internal
  fit/calibration split, ten teacher-forced origins, and 30 recursive steps.
- Seven quantiles with frozen trapezoidal weights.
- Intercept plus all reservoir layers in the readout; no raw input readout.
- Posterior-predictive-mixture recursion with shared response history.
- Product-posterior coupling for independent models and native rows for joint
  models.
- Exact M0 exAL MCMC and positive unbounded AL scale support.
- Matched A/B/C effect decomposition and promotion against arm B.
- Review-only scalar mixing and design-conditioning diagnostics when reported
  functionals remain finite and stable.
- Fail-closed plan hashes, artifact manifests, source guard, physical-core
  scheduling, and staged retention policy.

## Sentinel result

The final non-promotional `normal_bridge` sentinel used two selector fixtures
and seven methods per fixture:

| Method | Completed | Failed | Scientifically eligible |
|---|---:|---:|---:|
| Ridge low | 2 | 0 | 0 |
| Ridge high | 2 | 0 | 0 |
| Normal RHS | 2 | 0 | 0 |
| AL median | 2 | 0 | 0 |
| AL lower tail | 2 | 0 | 0 |
| AL upper tail | 2 | 0 | 0 |
| Predictive-mixture operator | 2 | 0 | 0 |
| **Total** | **14** | **0** | **0** |

All 14 hard functional gates passed. All selector fixtures persisted zero
protected rows. The sentinel created no scientific result and changed no
article authority.

Two superseded attempts are retained as ignored provenance:

1. `__attempt01_failed_selector_dgp_alignment`: the generic selector omitted
   retained-row `mu` and `sigma` fields required by the DGP-integrated tail
   scorer. The correction reuses the established V4/V6 adapter and retains
   only washout-plus-fit rows.
2. `__attempt02_failed_overbroad_numeric_gate`: all workers completed, but an
   infinite regularized-design condition number was incorrectly treated as a
   hard functional failure. The correction gates only finite fit/forecast
   functionals and leaves conditioning as review evidence.

These were infrastructure failures, not scientific model failures. Neither
attempt entered selection.

## Frozen regime-shift packet

| Item | Frozen value |
|---|---:|
| Candidate signatures | 8,192 |
| Tranche A | 4,096 |
| Tranche B | 4,096 |
| Selector fixtures | 3 |
| Protected rows persisted | 0 |
| R1A worker rows | 12,288 |
| Baseline-normalization rows | 8 |
| Scientific workers launched | 0 |

Every candidate stratum is balanced within tranches. The R1A plan contains
4,096 distinct candidates crossed with three fixtures. The baseline plan
contains VB and MCMC rows for all four independent/joint AL/exAL model cells.

Frozen registry identities:

- Structural registry SHA-256:
  `97268cac594f45a5eebe0df362ab372e0593ebb10708eed1a23dda899d8beff5`
- Execution registry SHA-256:
  `14d14219fc244c68d5d863cf7d1f93a111ebb063fa0174f15829da6a8d963dce`

## Runtime evidence

Canonical ignored runtime:
`application/cache/joint_qdesn_all_scenario_operator_aligned_v1_20261129`

Key SHA-256 values:

| Artifact | SHA-256 |
|---|---|
| Sentinel manifest | `995a60bb27aee9d4d973e1ef0c05227c7abde06a4e1b12e9b3dc8c6053134bca` |
| Sentinel scores | `fa4089c5fafb3a498a4c55a0b336f4101ee4ce69b08a02915137d89aabd92408` |
| Sentinel decision | `f7f34210ceb91d2432e48eb6ebf7e252a763314f679e87cabc064edf75d9516a` |
| Regime-shift registry | `cf1d69b44dfca591c4dc97af70e9d64f454ca2f890602b50706f230543b97018` |
| Regime-shift R1A plan | `3d0e7ca1961395a26d2aae49de24bb98fdd49a6db1005e4b947d7d0530131107` |
| Baseline-normalization plan | `68812a7e6b919e001aaa9ccd5fad6065cb99c76c88597203a769c1b4d671c03b` |
| Scenario freeze manifest | `cc86e9c4d2c3b1a42e8bf42cfd78ee0631012758eb584b91fddd2d08bea86950` |

The canonical runtime uses approximately 22 MiB. The two superseded attempts
use approximately 5.8 MiB and 6.0 MiB. They remain excluded from Git and may be
removed only after this closeout and the canonical runtime hashes are safely
recorded elsewhere.

## Verification

All commands used pinned R 4.6.0.

- `test_joint_qdesn_all_scenario_operator_aligned_v1.R`: pass, 27 checks.
- `test_joint_qdesn_all_scenario_operator_aligned_v1_source_guard.R`: pass,
  24 checks and 5 mutation rejections.
- Direct lower/median/upper AL execution regression: pass with finite
  DGP-integrated scores and zero protected rows.
- `test_joint_qdesn_persistent_tail_fitfirst_v4.R`: pass, 54 expectations.
- `test_joint_qdesn_recursive_predictive_mixture.R`: pass.
- `test_joint_qdesn_stronger_window_campaign.R`: pass.
- `test_joint_qdesn_stronger_window_score.R`: pass.
- Persistent-tail tracked sources and frozen packet byte regression: pass.
- All 14 sentinel worker manifests: pass.
- Scenario freeze manifest: all entries pass size and SHA-256 verification.
- `git diff --check`: pass.

Source authorization manifest SHA-256:
`743318ce62063de58ee31fcacd307b603c6073e73e5f322231d7c288ef95b1a1`.

## Next gate

Do not integrate this intermediate infrastructure lane and do not launch R1A
automatically. The next scientific action is a separate review of:

1. whether historical regime-shift VB/MCMC artifacts can be rescored under the
   predictive-mixture operator or require fixed-specification refits;
2. the eight-row arm-B baseline-normalization resource estimate;
3. the 12,288-row R1A wall-time, memory and storage estimate;
4. the reviewed physical-core lease and launch branch;
5. source and plan hashes immediately before launch.

Only after that review may baseline normalization and then R1A be authorized.
The article remains unchanged until all seven remaining scenarios and the
combined eight-scenario packet close.
