# Persistent-heavy-tail operator-aligned finalization plan

## Objective

Finish the persistent-heavy-tail scenario without reopening the global DESN
search. The final recursive forecast operator is the posterior predictive
mixture with a shared generated response history, a seven-level piecewise
linear quantile distribution, and exponential tail completion. Candidate
selection must use that same deployable operator.

This lane continues frozen predictive-mixture commit
`ca6d0b5384ad944f88b048fece4762cb6e0846d2`. It does not rewrite the protected
confirmation, modify article files, or integrate intermediate evidence.

## Audited evidence

Three immutable runtime packets are reused by inventory hash:

| Source | Scientific role | Inventory SHA-256 |
|---|---|---|
| V6 | Three fit-qualified architectures on five matched internal fixtures | `4cc4642ba26ad58adc9350700cabb687abe1966dac7423b4a70f6a55dd3eeb91` |
| V12 | Nine joint-prior arms, AL/exAL, on five qualification contexts | `c51ff870bba94fdb84f7329bcbde6c9eb0b801a2b4be5f5c828bd873a383e5ec` |
| V7 | Canonical article fixture, 1,300-row fit design, and recursive DGP oracle | `eecb225ea7e555dc1d4f00ffeb3adad62bed1477dac877abd97a0427a4fa8b9b` |

The V6 and V12 models are not refitted during selection. Their fitted VB
actions are rescored under the final recursive operator. This isolates the
selection-policy correction and avoids repeating 8,192 architectures or 315
prior-screen cells.

## Prelaunch indexing correction

The first architecture-context launch stopped before producing any scientific
score because a V6 selector fixture was incorrectly supplied to the recursive
DGP oracle as if its local vector were indexed on the absolute simulation
timeline. The selector contains 1,800 observations from absolute times
9,201--11,000, whereas the oracle initializes an origin from the absolute time
stored in the forecast map. This produced a deterministic out-of-bounds error
in all five context workers.

The corrected context builder reconstructs the full DGP path from each
selector fixture's own frozen registry row and seed, truncates it at the end of
the internal selection window, and verifies with zero numerical tolerance that
the reconstructed observations and true quantile paths reproduce the frozen
selector at every retained absolute index. The fitted architecture continues
to use only the selector fixture. The oracle receives only the reconstructed
path through time 11,000; the fixed final test window remains unavailable to
selection. A focused regression checks this geometry for all five fixtures.
The original failed markers and logs are retained as superseded execution
receipts and are not treated as scientific failures.

The first corrected pass then showed that one of five valid fixtures narrowly
missed the split-half Monte Carlo diagnostic after the inherited V8 maximum of
eight 4,096-path shards (`0.00309684` versus tolerance `0.003`). No scientific
score had yet been produced. The lane therefore freezes an explicit adaptive
oracle policy of 4,096 paths per shard, the unchanged `0.003` split-half and
`0.01` horizon-one tolerances, and at most 16 paired shards. This increases
oracle precision without changing the DGP, candidate, seed sequence, score,
or acceptance tolerance. All five contexts are regenerated under this single
amended contract; passing early remains permitted, while a context that still
fails at 65,536 paths stops the lane.

The context artifact also stores the local selector and absolute-time forecast
fixture under distinct names. Architecture fitting and fit diagnostics use the
1,800-row selector only. Recursive scoring uses the reconstructed fixture to
obtain teacher-forced history at each absolute internal origin. This prevents
the forecast operator from interpreting local selector positions as absolute
simulation times while preserving the same fitted DESN and protected boundary.

Deterministic prior finalization retains each arm's fit-eligibility result and
matched favorable-replicate count in the aggregate evidence table. These are
provenance for the frozen family-specific decision, not additional selection
criteria.

## Scientific contract

- Selection uses 1,000 fitting observations and 300 internal calibration
  observations.
- Calibration uses ten teacher-forced origins and recursive 30-step forecasts
  within each origin.
- The canonical test realization is excluded from every selection and
  reranking decision.
- All seven quantiles share one generated future response at each particle and
  horizon.
- Architecture and prior selection first require finite functionals, zero
  contract crossings, and the frozen fit safeguards. Forecast
  `origin_marginal_dgp_integrated_acrps` is primary only among fit-eligible
  candidates.
- A strictly smaller matched mean may be promoted when at least three of five
  replicates favor it. No positive minimum effect is imposed.
- AL uses the corrected positive unbounded scale update. Every exAL MCMC fit
  uses exact `M0_v_collapsed_support_logit`.
- Scalar mixing is review evidence unless score or quantile functionals are
  pathological.

## Gated execution

1. **Freeze sources.** Verify every source inventory, copy no scientific value
   into Git, and freeze source receipts and worker plans.
2. **Architecture oracle.** Build one recursive DGP oracle for each of the five
   V6 fixtures. The oracle is shared across all three architectures in that
   fixture.
3. **Operator-aligned reranking.** Score 15 architecture fits and 90 joint-prior
   fits with 2,048 fixed-coefficient response particles and common random
   numbers. Compare the first 1,024 and all 2,048 particles as a Monte Carlo
   stability check.
4. **Freeze selection.** Select one architecture and one prior arm per
   likelihood. If an architecture other than V6-2430 wins, stop before final
   fitting because V12 priors were calibrated only for V6-2430.
5. **Final VB refit.** After an authorized freeze, fit independent and joint AL
   and exAL models on all 1,300 development observations. VB is initialization
   and a reported approximation, not the decisive MCMC comparison.
6. **Final MCMC.** Run three chains for each of four model cells. Preserve the
   corrected AL target and exact-M0 exAL target.
7. **Final score packet.** Apply the same posterior predictive-mixture operator
   to all four models over the fixed 990-row rolling test. Independent models
   use the frozen product-posterior coupling; joint models retain native joint
   draws.
8. **Closeout.** Freeze scores, fit diagnostics, crossings, interval summaries,
   functional diagnostics, manifests, hashes, and a transfer inventory. Stop
   without article edits or integration.

## Stop rules

- Any source hash mismatch, protected-row access during selection, nonfinite
  score, unresolved target mismatch, or contract crossing stops the lane.
- A changed architecture triggers a separately frozen joint-prior refit; priors
  are not silently transferred across architectures.
- No dense-grid fitting starts here.
- No article claim follows from overlapping score intervals; overlap is not a
  formal equivalence result.
- The canonical test realization was evaluated historically and is therefore
  fixed, not previously unseen. It remains excluded from the new selection.

## Resource policy

Use at most 15 distinct idle physical cores, one numerical thread per worker,
at least 80 GiB free under `/data`, and at least 128 GiB available RAM. Active
PriceFM, GloFAS, independent-validation, and other JOINT jobs are out of scope
and must not be disturbed. Every stage stops for an explicit finalizer; no
downstream stage auto-launches.
