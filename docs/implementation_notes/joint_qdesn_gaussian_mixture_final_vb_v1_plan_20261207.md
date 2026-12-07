# Gaussian-mixture Final Seven-Level VB Plan

## Decision

The Gaussian-mixture T1 and S1 stages are complete. S1 selected
`m1_rank02_scale05` over the historical authority on all five development
fixtures, with a lower mean recursive DGP score and no failed functional gate.
No Gaussian-mixture T1 or S1 worker remains active. Waiting would therefore not
protect an unfinished predecessor; the correct continuation is the selected
model's final seven-level VB fit, followed by an explicit stop before MCMC.

This lane is not an article promotion and does not reopen screening. It exists
to construct compatible initializers for the four final Gaussian-mixture model cells
under the already selected architecture and prior.

## Frozen provenance

The control lane descends from S1 closeout commit
`05b02c6f9ed3d9736a141c56c40ba1967f118122`. Scientific fixture generation,
design construction, fitting, and forecasting remain frozen at
`dac5ac0bf680847d8f548e857fafdd4e8a4d84c6` on branch
`work/joint-qdesn-gaussian-mixture-r1a-v1-20261206`.

The preflight verifies, byte for byte:

- the S1 implementation, final manifest, decision, and selected row;
- the scenario execution contract and canonical article seed;
- the T1 final manifest;
- the S1 challenger plan that carries the selected reservoir seed and complete
  pure-DESN feature contract;
- the source campaign contract, stronger-window geometry, and scenario
  registry.

The selected summary intentionally does not duplicate all design-contract
columns. The final lane therefore recovers those columns from the separately
pinned S1 challenger plan, proves that its five fixture rows collapse to one
unique architecture, and verifies that architecture against the S1 selected
row. This avoids either weakening provenance or silently inventing fields.

## Frozen scientific contract

The selected architecture is
`gaussian_mixture_bridge__aoa_v1_0452`: one reservoir layer with 48 states,
all 48 states retained, one response lag, no exogenous lags, and fixed
reservoir seed `202609250`. The frozen leakage is `0.9072776161`, spectral
radius is `0.8517515627`, recurrent sparsity is `0.01`, input sparsity is
`0.03`, and input scale is `0.05`.

The readout is pure DESN: an intercept plus every state from every layer. Raw
inputs are excluded from the readout and no inter-layer state reduction is
used. Forecasting remains teacher-forced between rolling origins and recursive
within each multi-step origin.

The final grid is `0.05, 0.10, 0.25, 0.50, 0.75, 0.90, 0.95`. The canonical
Gaussian-mixture realization uses seed `202607203`, 500 washout rows, 1,300 fitting
rows, and 990 later evaluation rows. Evaluation outcomes may be materialized
to preserve the frozen fixture, but no evaluation score is computed or used
for selection in this lane.

## Prior translation

S1 selected Gaussian and quantile RHS scales of `100000`, with fixed slab
variance `0.01`. Independent AL and structured exAL retain those values.

For the joint rows, the same selected `tau0=100000` and `zeta2=0.01` are assigned
to both the anchor block and adjacent-quantile innovation blocks. This mapping
is named `selected_fixed_slab_anchor_innovation_v1`. It is a transparent
coordinate translation of the selected prior, not a new joint-prior search and
not a claim that independent and joint priors are distributionally identical.

## Computation

1. Reconstruct the canonical Gaussian-mixture fixture and selected pure-DESN design.
2. Fit one fixed-slab Gaussian RHS initializer on all 1,300 fitting rows.
3. Fit seven independent AL VB components in the frozen nested continuation
   order.
4. Initialize seven structured exAL VB components from their matching AL
   components and fit them with `VB1_structured_v`.
5. Stack the independent packets and fit joint AL and joint structured exAL.
6. Retain all 17 components, traces, controls, warnings, target identities,
   prior identities, and training-fit diagnostics.
7. Verify four finite model cells and zero crossings after the monotone
   reporting contract.
8. Freeze a four-cell, twelve-chain MCMC plan without launching it.

The warm-start graph is serial. A single reviewed physical core with
single-threaded BLAS is both reproducible and more efficient than introducing
cross-level synchronization or duplicate initialization work.

## Qualification gates

- all frozen hashes and predecessor manifests verify;
- the selected architecture and fixed-slab prior match S1 exactly;
- the design has 48 reservoir readout columns plus one intercept and no raw
  readout columns;
- all 17 VB components and all four training quantile surfaces are finite;
- all component and aggregate manifests verify;
- exAL is labeled `VB1_structured_v`;
- future AL MCMC retains corrected positive, unbounded scale support;
- future exAL MCMC is pinned to exact M0,
  `M0_v_collapsed_support_logit`;
- scalar convergence labels are review evidence unless the quantile
  functionals or paths are pathological;
- no protected score, MCMC launch, article edit, main merge, or Overleaf action
  occurs automatically.

## Verification and closeout

Before launch, run the focused Gaussian-mixture final-VB test in production-preflight
mode, the exact additive source guard, all Gaussian-mixture S1/T1/M1/R3/frontier
regressions, the recursive predictive-mixture test, the corrected unbounded AL
kernel test, the exact-M0 regression, shell syntax checks, and
`git diff --check` under pinned R 4.6.0.

A successful finalizer writes
`FINAL_VB_COMPLETE_MCMC_FROZEN_NOT_LAUNCHED`. The four-cell VB packet must then
be audited before a separately committed continuation launches the twelve MCMC
chains and later scoring workers. No intermediate Gaussian-mixture artifact is
integration-ready; integration remains deferred until all eight scenarios are
closed.
