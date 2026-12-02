# Regime-Shift Final Seven-Level VB Plan

## Decision

The frozen S1 result is complete and authorizes the next stage. No active JOINT
worker remains, so waiting would not protect or advance the campaign. This lane
therefore performs only the selected regime-shift model's final seven-level VB
refit and then stops before MCMC.

## Audited inputs

The continuation is rooted at S1 closeout commit
`34670ff4aefc906efbcf0c3c6b655951da7dc9bd`. It verifies the S1 manifest,
decision, selected specification, inherited module and scenario execution
contract byte-for-byte. It also verifies the scenario freeze manifest and the
selected architecture's canonical registry row before recovering the retained
`pure_recursive_v1` feature contract. The scientific scorer remains frozen at
`aee8181eab15dcd7c87b8733a5af43550cebeb01`.

S1 selected `m1_rank01_scale06`: architecture
`regime_shift__aoa_v1_2548`, Gaussian RHS scale `1e5`, quantile RHS scale
`2e5`, and fixed slab variance `64`. Architecture and prior screening are not
reopened.

## Joint-prior translation

The generic all-scenario plan did not state how a selected independent RHS
scale maps to the joint anchor/difference coordinates. This lane closes that
provenance gap explicitly. Both the joint anchor and adjacent-difference blocks
receive the selected quantile scale `2e5` and slab variance `64`. The mapping is
named `selected_identity_anchor_innovation_v1`.

This is an identity translation of the frozen selected scale, not a new
joint-prior optimization and not a claim that independent and joint priors are
distributionally equivalent. A separate joint-prior search is justified only
if the final VB joint functionals are nonfinite, materially pathological, or
clearly incompatible with the independent fit. It is not introduced merely to
improve a protected score.

## Computation

1. Reconstruct the canonical regime-shift fixture using article seed
   `202607208` from the frozen DGP registry.
2. Build the selected pure-reservoir design and prove the split is 500 washout,
   1,300 development rows, and 990 later evaluation rows.
3. Fit one Gaussian RHS initializer on all 1,300 development rows.
4. Fit seven independent AL VB models in the frozen nested continuation order.
5. Initialize seven structured exAL VB models from their matching AL models.
6. Stack the independent packets and fit joint AL and joint structured exAL VB.
7. Retain all 17 compact components, traces, controls, warnings, and training-fit
   diagnostics.
8. Freeze, but do not launch, the four-cell and twelve-chain MCMC plan.

The evaluation realization may be materialized only after S1 is frozen. Its
outcomes are not scored, ranked, or used to alter the selected architecture or
priors in this stage.

## Gates

- all 17 components are finite;
- all four training quantile surfaces are finite;
- the monotone reporting contract has zero crossings;
- the selected architecture and prior identities match S1 exactly;
- every generated artifact is manifest-verified;
- exAL is labeled `VB1_structured_v` and its future MCMC cells are pinned to
  exact M0;
- AL future MCMC cells retain positive unbounded scale support;
- convergence labels remain review evidence unless functionals are
  pathological;
- no MCMC, score, article, main, or Overleaf action is automatic.

## Resource policy

The warm-start graph makes the packet serial. One reviewed Muscat physical core
is therefore efficient and reproducible; parallelizing levels would break the
frozen nested initialization. Preparation, fitting, finalization, and status
checks all use the same reviewed logical CPU; BLAS remains single-threaded and
at least three physical cores remain unclaimed.

## Terminal state

A successful finalizer writes
`FINAL_VB_COMPLETE_MCMC_FROZEN_NOT_LAUNCHED`. The next action is a scientific
audit of the four VB fit surfaces and the explicit joint-prior translation.
Only then may a separate continuation launch the twelve MCMC chains.

No intermediate JOINT result is integration-ready.
