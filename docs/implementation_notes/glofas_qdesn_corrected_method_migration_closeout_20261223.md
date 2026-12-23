# GloFAS Q-DESN corrected-method migration closeout

Date: 2026-12-23

## Outcome

The bounded migration qualification completed with decision
`REUSE_ACCEPTED_GLOFAS_AUTHORITY_NO_PRODUCTION_REFIT`.

This is deliberately not a new scientific fit or article promotion. It is the
evidence-backed conclusion that the independent/joint research corrections do
not invalidate the accepted GloFAS VB authority and that a blanket refit would
be unnecessary computation.

## Provenance

| Item | Value |
|---|---|
| Implementation branch | `work/glofas-qdesn-method-migration-20261223` |
| Qualification source commit | `0c884db3` |
| Final operational hardening commit | `26822b8a` |
| Runtime root | `local_trackers/runtime_configs/glofas_qdesn_method_migration_qualification_20261223` |
| Handoff SHA256 | `800a4555469d29af9bf7885e8e5e57cbbfd3829df0cf517fa7c799bbaefa1bd6` |
| Authority SHA256 | `5fa234351f0c6282cb49bd8c53e657912be64ce041696f98b89dcc577b632c0e` |
| Source manifest SHA256 | `6fe1abe23bc8c703508745e3cf4678c66236d937ba68d8d30be3c3b61366831a` |
| Test results SHA256 | `b0531c3260ca234ddac5a25f2fe1e2c2c3b8992b66f6ff6fb1e0f1a1a84c9e73` |
| Decision SHA256 | `57117d8812f6f14035b6f405dd7155294f22b1936da7ce870124d922aad2aa54` |
| Qualification report SHA256 | `cef30ebafa933e653c89759ef6599c6ed76da1147243f26dcf46d08eb9a22a2e` |

The eight tracked paths in the runtime source manifest reproduce exactly from
commit `0c884db3`. The later `26822b8a` commit only prevents stale status files
from appearing during a failed-attempt restart; it does not change any
scientific check or qualification result.

## Qualification result

Ten focused checks passed and zero failed. No model fit, protected-window
inspection, forecast recalibration, refit, or promotion was run.

| Surface | Classification | Action |
|---|---|---|
| Normal Ridge/RHS | unaffected | reuse |
| Parts 1-3 independent AL/exAL VB | corrected executed route | reuse |
| Parts 1-3 joint AL/exAL VB | corrected executed route | reuse |
| Part 4 independent/joint AL/exAL VB | qualified application-specific route | reuse |
| GloFAS quantile MCMC | not part of accepted authority | require corrected kernel if introduced later |
| Rejected November transition | adverse evidence only | do not reuse |
| Prospective bias calibration | insufficient multi-origin labels | defer |
| Formal estimator UQ | distinct estimand | defer as a separately versioned method |

## Scientific interpretation

1. Exact Search III and accepted Part 4 Git blobs use the regularized-horseshoe
   global-scale conditional shape `(d + 1) / 2` on the audited blocks.
2. The research correction to the exAL sigma-gamma transition is MCMC-specific.
   Accepted GloFAS quantile fits use structured CAVI/VB and are not affected.
3. Initialization and execution state are excluded from the canonical target
   fingerprint. Changing a proper prior changes that fingerprint.
4. Part 4 remains a coupled, two-source latent-path model. Importing the static
   research fitter as a drop-in replacement would change the application model.
5. The shared 500-path Normal-RHS driver bank remains deliberate coupling across
   quantile readouts, with a dedicated seed namespace rather than accidental RNG
   reuse.

## Harness correction record

The first harness attempt stopped before aggregation because two legacy tests
contained broader historical integration assumptions:

- the RHS reference file continued into unrelated appendix-compression checks;
- the old Part 4 source guard required exactly its original eight-path merge
  delta and therefore rejected the later composed article branch.

The final qualification ran the RHS mathematical invariants directly and used
the migration contract's exact accepted-commit Git-blob audit. This is a scope
correction, not a relaxed scientific criterion. The successful runtime contains
only the final ten-test evidence.

## Next gate

Do not refit GloFAS merely to adopt the research handoff. Preserve the accepted
authority. Reopen model computation only if a future, separately versioned
change alters the statistical target, introduces GloFAS MCMC, or obtains enough
issue-time-valid origins to estimate calibration or formal estimator UQ.

