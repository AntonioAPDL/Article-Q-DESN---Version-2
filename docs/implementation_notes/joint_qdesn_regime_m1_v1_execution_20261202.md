# Regime-Shift M1 Median-AL Execution Plan

## Purpose

This lane continues the frozen regime-shift search from the completed normal-RHS H2
closeout. It calibrates the median AL RHS prior on the already selected case-specific
reservoir architecture. It does not reopen architecture selection, inspect protected
evaluation rows, update article assets, or launch tail or final inference stages.

## Frozen Inputs

- Scientific scorer branch: `work/joint-qdesn-all-scenario-operator-aligned-base-v1-20261129`
- Scientific scorer HEAD: `aee8181eab15dcd7c87b8733a5af43550cebeb01`
- Control parent HEAD: `2087e455836d3c4ae3a4e43c669f6bf4aeac9335`
- Scenario: `regime_shift`
- Architecture: `regime_shift__aoa_v1_2548`
- M1 plan: 216 rows with SHA-256
  `f96d6f07bc7c89a905f4bbaa424a775615919fb14e1175cda4dfd95cac66b68a`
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

## Closeout Rule Correction

All 216 M1 workers completed under control commit
`3d14d1fe262825b33dfe6683b195df167abd8b75`. The initial finalizer incorrectly used
the normal-H2 worst-context fit as the hard parity gate for every AL candidate. This
rejected the entire AL family even though all workers passed functional checks and
the AL means passed the normal comparison. The correction changes only the
post-processing reference to the matched scale-one AL profile. Worker targets,
initializers, forecast paths, scores, and artifacts are unchanged; therefore no
scientific worker is rerun. The original worker commit and module hash are pinned in
the execution contract and verified by the corrected finalizer.
