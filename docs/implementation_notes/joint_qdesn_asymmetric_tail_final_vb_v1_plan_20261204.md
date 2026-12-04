# Asymmetric-Laplace-Tail Final Seven-Level VB Plan

## Decision

The frozen S1 result is complete and authorizes the next stage. No active
asymmetric-tail worker remains, so waiting would not protect or advance this
campaign. This lane performs only the selected model's final seven-level VB
refit and then stops before MCMC.

## Audited inputs

The continuation is rooted at S1 closeout commit
`1b8951ba5fe68474eb0b806bbbf9e8886849fa49`. It verifies the S1 module,
manifest, decision, selected specification, inherited execution contract, R3
architecture manifest, and canonical candidate-registry row byte-for-byte.
The scientific scorer remains frozen at
`4fae1006d8b67622c61853e05d085e8fb32e0165`.

S1 selected `m1_rank01_scale07`: architecture
`asymmetric_laplace_tail__aoa_v1_1770`, Gaussian RHS scale `1e5`, quantile RHS
scale `1e6`, and the learned-slab RHS branch. Architecture and prior screening
are not reopened.

## Joint-prior translation

The selected independent scale must be mapped explicitly to joint
anchor/difference coordinates. Both the joint anchor and adjacent-difference
blocks receive the selected quantile scale `1e6`. Their slab variances are
initialized from the fresh Gaussian RHS posterior mean and remain learned under
the existing slab prior. The mapping is named
`selected_learned_slab_anchor_innovation_v1`.

This is an identity translation of the frozen selected scale and slab mode,
not a new joint-prior optimization and not a claim that independent and joint
priors are distributionally equivalent. A separate joint-prior search is
justified only if final VB functionals are nonfinite or materially
pathological; protected forecast scores cannot trigger one here.

## Computation

1. Reconstruct the canonical asymmetric-Laplace-tail fixture using article
   seed `202607205` from the frozen DGP registry.
2. Build the selected pure-reservoir design and prove the split is 500 washout,
   1,300 development rows, and 990 later evaluation rows.
3. Fit one Gaussian learned-slab RHS initializer on all 1,300 development rows.
4. Fit seven independent AL VB models in the frozen nested continuation order.
5. Initialize seven structured exAL VB models from their matching AL models.
6. Stack the independent packets and fit joint AL and joint structured exAL VB.
7. Retain all 17 compact components, traces, controls, warnings, learned-slab
   identities, and training-fit diagnostics.
8. Freeze, but do not launch, the four-cell and twelve-chain MCMC plan.

The final evaluation realization may be materialized only after S1 is frozen.
Its outcomes are not scored, ranked, or used to alter architecture or priors in
this stage.

## Gates

- all 17 components are finite;
- all four training quantile surfaces are finite;
- the monotone reporting contract has zero crossings;
- selected architecture, scales, and learned-slab mode match S1 exactly;
- every generated artifact is manifest-verified;
- exAL is labeled `VB1_structured_v` and future exAL MCMC is pinned to exact M0;
- future AL MCMC retains positive unbounded scale support;
- the 500-iteration, `1e-3` VB rule is frozen, with convergence labels retained
  as review evidence unless functionals are pathological;
- no MCMC, score, article, main, or Overleaf action is automatic.

## Resource policy

The warm-start graph makes the packet serial. One reviewed Muscat physical core
is efficient and reproducible; parallelizing levels would break the frozen
nested initialization. Preparation, fitting, finalization, and status checks
all use that reviewed core with single-threaded BLAS and at least three physical
cores left unclaimed.

## Terminal state

A successful finalizer writes
`FINAL_VB_COMPLETE_MCMC_FROZEN_NOT_LAUNCHED`. The next action is a scientific
audit of the four VB fit surfaces and learned-slab translation. Only then may a
separate continuation launch the twelve MCMC chains.

No intermediate JOINT result is integration-ready.
