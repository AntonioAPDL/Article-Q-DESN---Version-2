# Student-t M1 median-AL execution plan

Date: 2026-12-06

## Purpose

This lane continues the frozen Student-t RHS frontier closeout. It calibrates
the median-AL RHS scale for the three selected, case-specific reservoir
architectures. It does not reopen architecture or normal-RHS selection, inspect
protected evaluation rows, update article assets, or launch tail or final
inference stages.

The separation between the runtime and source roots is deliberate. The RHS
frontier runtime contains only its private F1-F3 evidence and frozen M1 plan.
The immutable R1A source runtime retains the verified selector fixtures,
campaign contract, and DGP oracle bank. M1 verifies and reads both roots; it
does not copy or symlink provenance files between them.

## Frozen inputs

- Scientific scorer branch:
  `work/joint-qdesn-student-t-location-scale-v1-20261204`
- Scientific scorer HEAD: `31460efca76482ca596112e6d12a0e20d21b158f`
- Control parent HEAD: `5cf8fb8a308298683c6df34923adf64dc22580b3`
- Control branch: `work/joint-qdesn-student-t-m1-v1-20261206`
- Scenario: `student_t_location_scale`
- M1 plan: 216 rows with SHA-256
  `3141bb88a4f968e53db4d415f57aa9a5b5176b9957dce9403d80160e5f0a42d5`
- Source oracle manifest SHA-256:
  `1051288c692420051c0a2d396e43e09f61f9e1512f3e578932594ff3ee566114`

The three frozen parents are:

1. `student_t_location_scale__aoa_local1_v1_0741`, normal RHS `tau0=100`,
   fixed `zeta2=0.01`;
2. `student_t_location_scale__aoa_local1_v1_0543`, normal RHS `tau0=100000`,
   learned slab; and
3. `student_t_location_scale__aoa_local1_v1_0321`, normal RHS `tau0=100000`,
   learned slab.

Each parent is crossed with eight AL scale multipliers, three selector
fixtures, three reservoir seeds, ten internal rolling origins, and 30 recursive
steps per origin. The protected final evaluation window remains unavailable to
selection.

## Forecast contract

The deterministic median-feedback shortcut is not used. Each worker:

1. reconstructs the frozen pure-DESN design for its own parent architecture;
2. refits the matched normal-RHS initializer under that parent's normal scale
   and slab;
3. fits the median AL model under the candidate AL scale;
4. draws 32 coefficient and scale components from the VB approximation using
   common random numbers across matched candidates;
5. propagates one AL posterior-predictive response per component within each
   recursive horizon while teacher forcing only between origins; and
6. obtains the reported median from the exact finite-component AL mixture CDF.

The AL intercept remains a point estimate because the current VB approximation
does not retain its covariance. This limitation is recorded explicitly. The
primary score is the DGP-integrated expected median quantile score. It is a
single-level score and must not be called aCRPS.

## Decision rule

Hard eligibility requires complete provenance, finite fit and forecast
functionals, zero protected rows, finite recursive states, and all nine matched
contexts. Fit and horizon-one margins are inherited from the frozen campaign
contract and are applied against each parent's matched scale-one AL result.
The normal-RHS fit remains diagnostic; it is not the parity gate after changing
the likelihood and target from normal to AL.

Within each F3 parent, multiplier one is the matched reference. A challenger is
supported when its mean DGP-integrated median score is strictly smaller, at
least two of three reservoir-seed means favor it, and at least five of nine
matched contexts favor it. The scale-one result remains an eligible fallback.
Ordinary VB convergence warnings are review evidence rather than automatic
rejection when score and quantile functionals remain finite and stable.

The best three supported fit-capable profiles advance. M1 then freezes, but
does not launch, a 54-row T1 plan for levels 0.05 and 0.95 on three fresh,
unprotected DGP fixtures and the same three reservoir seeds. The planned T1
fixture seeds are `202691800`, `202691801`, and `202691802`, disjoint from the
selector seeds `202681800`, `202681801`, and `202681802`.

## Execution gates

1. Verify every F3, M1-plan, oracle, fixture, scientific-source, and control
   hash.
2. Pass focused and exact additive source-guard tests under pinned R 4.6.0.
3. Commit and push the control branch before any production worker runs.
4. Run one production sentinel and verify its artifact manifest and identities.
5. Launch only on distinct reviewed physical cores with one numerical-library
   thread each and at least three physical cores reserved.
6. Finalize only after 216 of 216 workers are terminal and failure-free.
7. Write and verify the final manifest, closeout note, and T1 freeze.

No intermediate integration is requested. A later exAL MCMC continuation must
use exact M0, and an AL MCMC continuation must retain the corrected positive,
unbounded scale update. Only the completed all-scenario packet will be proposed
for final integration.
