# JOINT student-t location-scale R1A plan

## Decision

The asymmetric-tail packet at `20126db9f38c6d225a03751f1a4aee9043b05ac6`
is complete and remains frozen for the eventual combined eight-scenario
integration. The next authorized scientific scenario is
`student_t_location_scale`. This lane implements only its protected-row-free
preflight, matched historical control, DGP oracle, and tranche-A R1A screen.

## Frozen contract

- 500 washout rows, 1,000 internal-fit rows, 300 internal-calibration rows,
  and 990 final-evaluation rows excluded from selection.
- Teacher forcing between origins and posterior-predictive-mixture recursion
  for 30 steps within each origin.
- Seven quantiles at `.05,.10,.25,.50,.75,.90,.95` with frozen trapezoidal
  weights.
- Intercept plus every reservoir state from every layer; no raw-input readout.
- Exact identity reduction matrices: `n_tilde[d] == n[d]` for all upstream
  layers. Any candidate violating this contract fails before fitting.
- A deterministic 8,192-candidate registry with balanced 4,096-candidate A/B
  tranches. R1A launches tranche A over three selector fixtures and origins
  1, 5, and 10.
- DGP-integrated finite-grid score is the recursive validation target after
  one-step fit competence. Protected final outcomes never select controls.
- Every later exAL MCMC fit must use exact M0; AL must use positive unbounded
  scale support. Scalar mixing is review evidence unless reported functionals
  become unstable.

## Stage boundary

The launcher runs three oracle workers, three matched historical-architecture
workers, and 12,288 R1A workers. It then freezes the declared R1B/R2 trigger
and stops. It does not launch tranche B, R1B, R2, normal-RHS tuning, quantile
VB, MCMC, scoring, article work, or dense-grid experiments automatically.

After R1A, the continuation follows the proven adaptive funnel: expanded
origins, full-origin replicate confirmation, reservoir-seed robustness, at
most one local architecture expansion, normal-RHS scale/slab calibration,
median AL calibration, symmetric `.05/.95` tail qualification, five-fixture
sealed selection, four-cell final VB, fresh corrected AL and exact-M0 exAL
MCMC, DGP oracle scoring, and scenario closeout.

## Promotion policy

The historical student-t authority is an anchor, not an automatic winner. A
challenger may replace it when matched mean recursive score improves, at least
three of five sealed development contexts favor it, fit and horizon-one
competence do not materially deteriorate, functionals remain finite and
stable, and contract crossings remain zero. Overlapping intervals neither
block promotion nor establish predictive equivalence. If no challenger passes,
the historical specification remains the student-t result.

## Runtime and recovery

Execution is Muscat-only with pinned R 4.6.0, one numerical thread per worker,
distinct physical-core affinity, nice level 10, at most 15 workers, and at
least eight otherwise free physical cores left unused by this campaign. The
launch also requires at least 80 GiB free `/data` storage and 128 GiB available
memory. Existing workers are reusable only when source, plan, artifact, and
manifest hashes all match.

The lane cannot modify the completed asymmetric packet, K-grid or RNNC work,
PriceFM, GloFAS, article files, `main`, or Overleaf. It is not an integration
boundary.
