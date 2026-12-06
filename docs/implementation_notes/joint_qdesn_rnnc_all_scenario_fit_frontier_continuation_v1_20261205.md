# RNNC all-scenario fit-frontier continuation

## Decision

Continue the fixed-seed RNNC comparator campaign without rerunning its 128
completed persistent-heavy-tail coarse workers and without weakening the
frozen fit-RMSE threshold. The continuation permits the three candidates that
already satisfy that threshold to enter higher-fidelity architecture
refinement. The existing refinement gate still requires four fit-capable
architectures before bandwidth and prior calibration.

This is a controller correction, not a model promotion, a second parameter
expansion, a seed search, or access to protected evaluation rows.

## Diagnosis

The corrected spectral-radius campaign completed 96 broad workers and 32
predeclared optional-expansion workers. Every candidate was numerically
eligible, finite, coherent, and noncrossing. The frozen fit-RMSE limit was
`0.28392910050979703`; three candidates passed. The fourth-best fit RMSE was
`0.288229629579904`, exceeding the limit by `0.00430052907010697`.

The failed controller required four fit-capable candidates before refinement,
even though refinement independently re-estimates all advanced candidates at
higher fidelity and again requires four fit-capable architectures. Lowering
the fit threshold after observing the screen would be post hoc and is rejected.
Repeating the already exhausted optional expansion or adding seed replicates is
also rejected.

## Corrected workflow

1. Verify the frozen source branch, commit, contract, registry, aggregate,
   controller-failure marker, protected-data state, plans, and all 128 worker
   manifests.
2. Copy the persistent-heavy-tail runtime into a new ignored continuation
   campaign. Record a complete transfer inventory before adapting only the
   three path-bearing metadata files to the new worktree.
3. Recompute the coarse aggregate from worker artifacts. Require 128 eligible
   candidates, exactly three fit-capable candidates, the frozen fit limit, and
   the audited fourth-best gap.
4. Advance 12 candidates: the native reference, all fit-capable score leaders,
   the nearest-fit eligible candidates needed to complete the eight-candidate
   leader block, and four deterministic diversity representatives. The
   near-fit rows remain explicitly labeled as review candidates rather than
   retroactively declared fit-capable.
5. Run the unchanged 12-worker architecture refinement. It must produce at
   least four fit-capable architectures under the same threshold formula.
6. If that gate passes, continue unchanged through 48 calibration cells, six
   qualifications, ten final-fit shards, and 20 posterior-UQ shards.
7. Apply the same coarse continuation policy to later scenarios only when a
   one-time optional expansion leaves at least three fit-capable candidates.
   Fewer than three still fails closed.
8. Preserve the single fixed seed, 1,000/300 internal split, ten recursive
   origins, 1,300-row final fit, 990 protected evaluation rows, and all RNNC
   posterior-action definitions.

## Reproducibility and boundaries

- Frozen source: `work/joint-rnnc-all-scenario-rho-support-fix-v1-20261205`
  at `9f6255a3b667451a0a4ad64de1cb034530b9e738`.
- Source aggregate SHA-256:
  `02bbd7ee1ecfb69179ca05cdcb984f074bd9f50a63b9bc95de889a5562ead72b`.
- Original contract and registry hashes remain unchanged.
- No source worker may be rerun or silently replaced.
- Protected rows remain unavailable until the unchanged selection freeze.
- The source runtime remains untouched as a failed-controller audit receipt.
- K73, MQ student-t, article files, main, and Overleaf are outside this lane.
- Results are review-only and cannot be promoted automatically.

## Verification gates

The continuation must pass the original fixed-seed focused test, the new
synthetic and production-backed continuation test, the exact additive source
guard, R parsing, Bash syntax, `git diff --check`, source-runtime inventory
verification, clean/synchronized Git checks, pinned R 4.6.0, and the existing
capacity gate before launch.

The controller is restart-safe. Existing `DONE` workers are manifest-verified
and reused; incomplete outputs fail closed. An imported scenario must retain a
passing verification receipt, and repeated controller invocations append to
rather than overwrite the capacity record. A higher-fidelity architecture
stage producing fewer than four fit-capable architectures ends the scenario
rather than authorizing another search.

The first production controller invocation exposed an inherited shell-interface
mismatch (`DRIVER` versus `BASE_DRIVER`) and stopped before launching any new
scientific worker. The continuation now binds the inherited worker dispatcher
explicitly, and the focused test guards that binding. The verified import and
original source runtime were not changed by that stopped invocation.
