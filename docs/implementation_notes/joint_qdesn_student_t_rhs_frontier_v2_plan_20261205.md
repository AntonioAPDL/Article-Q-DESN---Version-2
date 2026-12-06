# Student-t RHS frontier v2 plan and diagnosis

Date: 2026-12-05

## Decision

The original Student-t RHS H1 lane is frozen as a valid negative experiment,
not repaired in place. All 108 workers completed, all functionals were finite,
and no protected rows were used, but zero of the 12 prior scales passed the
predeclared fit-capability envelope. The finalizer therefore stopped correctly.

The root cause is a workflow mismatch: the R3 stage selected one architecture
under normal ridge, after which H1 varied only the RHS global scale for that one
architecture. The intended scientific workflow is broader: ridge identifies a
promising architecture frontier, then normal RHS jointly resolves architecture
and shrinkage before any quantile model is initialized. Relaxing the fit gate or
forcing four scales forward would hide that mismatch and would be post-result
threshold editing.

## Frozen failed evidence

The failed lane is commit `b57f84d1023bc27d2a86024f63c1fa57448dc822`.
Its 108 worker summaries and manifests remain unchanged. The frozen H1 plan hash
is `cf251061b32ef48471fd61d386abda165ee64c0f7684b15486663b9b7bff2d33`;
the worker module hash is
`abe3ed52175b733bce8211053e9936a52b047a11d89de33a5badc49de78b91cb`.

The best H1 score was approximately `0.394920`, close to the R3 ridge winner's
`0.394102`, but all nine matched contexts favored ridge. Aggregate RHS location
MAE was about 15% worse in the mean and 29% worse in the worst context. This is
not a numerical crash and does not justify weakening the gate.

## Corrected selection design

The v2 lane consumes the complete 20-candidate R3 fit-capable frontier. It uses
the same three unprotected fixtures, three predeclared reservoir seeds, ten
internal rolling origins, and posterior-predictive recursive operator. All
architecture and DGP evidence is hash-pinned. Evaluation rows remain closed.

### F1: canonical-seed architecture-scale screen

Fit all 20 architectures under all 12 predeclared RHS `tau0` values on the
canonical seed and three fixtures: 720 workers. Fit capability is assessed
against the same architecture's matched ridge contexts, not against a different
architecture. Keep the best fit-capable scale per architecture, then retain the
12 strongest architecture-diverse profiles.

This design prevents several nearly identical scales from one architecture from
occupying the entire shortlist and implements the requested ridge-to-RHS
workflow efficiently.

### F2: multiseed confirmation

Evaluate the 12 finalists only on the other two reservoir seeds and three
fixtures: 72 new workers. Combine these results with the 36 matching canonical
F1 rows to evaluate all nine contexts per profile. Four robust fit-capable
architecture-scale profiles advance.

### F3: matched slab calibration

Evaluate the four F2 finalists under the learned slab and seven fixed slab
profiles across all nine contexts: 288 workers. A fixed slab may replace its
matched learned reference for any positive mean-score improvement only when at
least five of nine contexts and two of three seed means favor it. Fit capability
and finite functionals remain mandatory. One supported winner per parent is
formed; the three strongest parent winners freeze the 216-row M1 plan.

This branch cannot execute M1. A separate continuation branch must verify the F3
manifest and then carry the frozen M1 plan through median AL, fresh-fixture tail
qualification, matched authority confirmation, all four final VB cells, and
fresh compatible MCMC.

## Statistical contract

- Teacher forcing occurs between rolling origins.
- Forecasting within each 30-step origin is recursive.
- The development forecast operator is the Gaussian posterior-predictive mixture
  used by the normal ridge/RHS screen.
- Fit and horizon-one guards use architecture-matched ridge baselines and the
  already frozen relative/absolute margins.
- Any supported positive mean improvement may advance; no practical-effect
  threshold is introduced after observing results.
- Convergence warnings are review evidence. Nonfinite state, quantile, or score
  functionals; incompatible provenance; pathological output; or protected-row
  access are hard failures.
- No DESN setting, prior result, or winner is imported from another scenario.

## Reproducibility and runtime contract

The corrected lane is additive. Every worker binds the frozen scientific commit,
private plan hash, control commit, control branch, and module hash. Worker output
is atomic and manifest-verified. Restart reuse requires every identity to match.
The preparation step independently reproduces the failed H1 zero-fit-capable
finding and inventories every failed-lane worker before freezing F1.

Use pinned R 4.6.0, one physical core and one numerical-library thread per
worker, at most 15 workers, at least three reserved physical cores, at least
128 GiB available memory, and at least 80 GiB free on `/data`. Live capacity is
rechecked before every stage. RNNC, K-grid, PriceFM, article, Overleaf, and all
other JOINT lanes remain untouched.

## Advancement and stop rules

1. F1 may advance only with at least 12 architecture-diverse fit-capable
   winners.
2. F2 may advance only with at least four full-nine-context fit-capable profiles.
3. F3 may freeze M1 only with at least three supported parent winners.
4. Any source hash, plan hash, branch, worker identity, cardinality, capacity, or
   manifest mismatch stops the stage.
5. A scientific gate failure is recorded as a negative result. It is not fixed
   by loosening thresholds.
6. Student-t remains unintegrated until all downstream stages close and the
   eight-scenario combined packet is ready for one final integration.
