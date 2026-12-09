# Nonlinear Final Seven-Level VB Plan

## Decision

S1 is closed and selected `m1_rank03_scale07`, architecture
`nonlinear_reservoir_friendly__aoa_v1_0773`. This lane is bound to that
verified selection and may run only after its focused tests, exact source
guard, and production-root preflight pass.

This lane is not an article promotion and does not reopen screening. It exists
to construct compatible initializers for the four final Nonlinear model cells
under the already selected architecture and prior.

## Frozen provenance

The production lane descends by fast-forward from the verified S1
closeout. Scientific fixture generation, design construction, fitting, and
forecasting remain frozen at
`1694af33d5da5179d3108a919927550a96be7a91` on branch
`work/joint-qdesn-nonlinear-r1a-v1-20261207`.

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

The selected architecture has four layers with widths `8;13;19;24`, 64 total
retained states, one response lag, and reservoir seed `202609250`. Its complete
leakage, spectral-radius, sparsity, input-scale, and pure-DESN feature contract
are imported from the hash-pinned S1 selected row and challenger registry.

The readout is pure DESN: an intercept plus every state from every layer. Raw
inputs are excluded from the readout and no inter-layer state reduction is
used. Forecasting remains teacher-forced between rolling origins and recursive
within each multi-step origin.

The final grid is `0.05, 0.10, 0.25, 0.50, 0.75, 0.90, 0.95`. The canonical
Nonlinear realization seed will be read from the pinned scenario registry;
the geometry remains 500 washout rows, 1,300 fitting rows, and 990 later
evaluation rows. Evaluation outcomes may be materialized
to preserve the frozen fixture, but no evaluation score is computed or used
for selection in this lane.

## Prior translation

S1 selected Gaussian RHS `tau0 = 0.01`, quantile RHS `tau0 = 0.1`, and a
learned slab. The final lane retains those values exactly and initializes the
slab from the fresh full-window Gaussian RHS posterior.

For joint rows, the selected quantile scale and slab mode are assigned to both
the anchor and adjacent-quantile innovation blocks. The translation ID is
`selected_learned_slab_anchor_innovation_v1` or
`selected_fixed_slab_anchor_innovation_v1`, as appropriate. This is an
explicit coordinate translation, not a new prior search or a claim that
independent and joint priors are distributionally identical.

## Computation

1. Reconstruct the canonical Nonlinear fixture and selected pure-DESN design.
2. Fit one S1-selected learned- or fixed-slab Gaussian RHS initializer on all
   1,300 fitting rows.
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
- the selected architecture and learned/fixed slab prior match S1 exactly;
- the design has every selected reservoir state plus one intercept and no raw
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

Before launch, run the focused Nonlinear final-VB test in production-preflight
mode, the exact additive source guard, all Nonlinear S1/T1/M1/R3/frontier
regressions, the recursive predictive-mixture test, the corrected unbounded AL
kernel test, the exact-M0 regression, shell syntax checks, and
`git diff --check` under pinned R 4.6.0.

A successful finalizer writes
`FINAL_VB_COMPLETE_MCMC_FROZEN_NOT_LAUNCHED`. The four-cell VB packet must then
be audited before a separately committed continuation launches the twelve MCMC
chains and later scoring workers. No intermediate Nonlinear artifact is
integration-ready; integration remains deferred until all eight scenarios are
closed.
