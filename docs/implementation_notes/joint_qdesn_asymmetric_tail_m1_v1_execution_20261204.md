# Asymmetric-Tail M1 Median-AL Execution Plan

Date: 2026-12-04

## Purpose

This lane continues the frozen asymmetric-Laplace-tail search from the completed normal-RHS H2
closeout. It calibrates the median AL RHS prior on the already selected case-specific
reservoir architecture. It does not reopen architecture selection, inspect protected
evaluation rows, update article assets, or launch tail or final inference stages.

## Frozen Inputs

- Scientific scorer branch: `work/joint-qdesn-asymmetric-tail-r1a-v1-20261203`
- Scientific scorer HEAD: `4fae1006d8b67622c61853e05d085e8fb32e0165`
- Control parent HEAD: `f7e217a8d97efd729bf7863230ac7391144d2a37`
- Scenario: `asymmetric_laplace_tail`
- Architecture: `asymmetric_laplace_tail__aoa_v1_1770`
- M1 plan: 216 rows with SHA-256
  `c932e93ae376b3d69848044ca4d9607407e5fa7c9710d034b26a2b28e464226c`
- Design: three H2 profiles, eight AL scale multipliers, three selector fixtures,
  three reservoir seeds, ten internal rolling origins, and 30 recursive steps per
  origin.

The final evaluation window remains unavailable to selection.

## Forecast Contract

The historical deterministic median-feedback shortcut is not used. Each worker:

1. reconstructs the frozen pure-DESN design;
2. refits the matched normal-RHS initializer under the parent H2 scale and slab;
3. fits the median AL model under the candidate AL scale;
4. draws 32 coefficient and scale components from the VB approximation using common
   random numbers across candidates;
5. propagates one AL posterior-predictive response per component within each
   recursive horizon while teacher forcing only between origins; and
6. computes the reported median from the exact finite-component AL mixture CDF.

The AL intercept remains a point estimate because the current VB approximation does
not retain its covariance. This limitation is reported explicitly. The primary score
is the DGP-integrated expected median quantile score. It is a single-level score and
must not be called aCRPS.

## Decision Rule

Hard eligibility requires complete provenance, finite fit and forecast functionals,
zero protected rows, a finite recursive state path, and all nine matched contexts.
Fit and horizon-one margins are inherited from the frozen all-scenario contract and
are applied against each parent profile's matched scale-one AL result. The matched
normal H2 fit remains visible as a diagnostic, but it is not the parity gate after the
likelihood and target have changed from normal to AL.

Within each H2 parent, multiplier 1 is the matched reference. A challenger is
supported when its mean DGP-integrated median score is strictly smaller, at least two
of three reservoir-seed means favor it, and at least five of nine matched contexts
favor it. The scale-one reference remains an eligible fallback. Ordinary VB
convergence warnings are review evidence rather than automatic rejection when the
reported functionals are finite and stable.

The best three supported fit-capable profiles advance. M1 then freezes, but does not
launch, a 54-row tail plan for levels 0.05 and 0.95 on three fresh unprotected DGP
replicates and the same three reservoir seeds.
The fresh fixture seeds are `202691100`, `202691101`, and `202691102`; they are
disjoint from the selector seeds `202681100`, `202681101`, and `202681102`.

## Execution Gates

1. Verify every frozen H2, M1-plan, oracle, fixture, source, and control hash.
2. Pass focused unit tests under pinned R 4.6.0.
3. Commit and push the control branch before any production worker runs.
4. Run one production sentinel and verify its artifact manifest and identities.
5. Launch only on distinct reviewed physical cores with one numerical thread each.
6. Finalize only after 216 of 216 workers are terminal and failure-free.
7. Write and verify the final manifest, closeout note, and next-stage freeze.

No intermediate integration is requested. Only the final completed scenario lane will
be handed to the integration coordinator.

## Historical Rule Reconciliation

The regime-shift predecessor initially compared AL fit errors with a normal-H2
worst-context gate and corrected that mismatch during closeout. This lane incorporates
the corrected rule before any worker is launched: AL fit and horizon-one safeguards
use the matched scale-one AL profile from the same normal-RHS parent. The normal-H2
fit remains diagnostic evidence. Consequently, no post hoc target or worker-identity
rewrite is needed for this campaign.
