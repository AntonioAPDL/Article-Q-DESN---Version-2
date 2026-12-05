# JOINT student-t R1B execution control

## Purpose

This continuation executes only the frozen tranche-B (`R1B`) half of the
`student_t_location_scale` normal-ridge screen. The completed R1A campaign has
12,288 of 12,288 terminal workers, no failures, 108 fit-capable candidates,
and 24 candidates that improve the matched historical baseline. Its
predeclared boundary-concentration trigger fired: 24 of the top 32 eligible
R1A candidates lie on a declared search boundary. The complementary balanced
tranche is therefore required before interpreting the architecture frontier.

This lane does not alter the 8,192-candidate registry, DGP fixtures, DESN
axes, score, recursive predictive-mixture operator, reservoir construction,
fit margins, priors, or scientific source. Workers execute from the clean,
frozen R1A worktree at
`31460efca76482ca596112e6d12a0e20d21b158f`; this branch supplies only
execution controls and combined R1A+R1B finalization.

## Frozen evidence

- Scientific branch:
  `work/joint-qdesn-student-t-location-scale-v1-20261204`
- Scientific HEAD:
  `31460efca76482ca596112e6d12a0e20d21b158f`
- Scenario: `student_t_location_scale`
- R1A worker-plan SHA-256:
  `80d91ccf1dd06e7281ac8c8671435c1bfb46af8a574aa0805e8e806c64e279c3`
- R1B worker-plan SHA-256:
  `32ecf4866ead30098ecac44039ae8c8062f543c7ae0e964afbb25628777dd63f`
- R1A final-manifest SHA-256:
  `b1bc5ff4b079c6ea510aa4ab1fcbe9ccb67232b1d477d3abb1ef8aad1b71e81c`
- R1A decision SHA-256:
  `6ef0c634ad54d08d24a267fc781c88591285578a12163a1fe1831faef3f2120d`

Preflight also pins the oracle and matched-baseline manifests, preparation
manifests, scientific contract, screening axes, execution contract, fixture
manifest, and the predecessor source manifest. All manifests must verify from
disk before any worker is admitted.

## Scientific contract

R1B contains the 4,096 candidates in the already frozen complementary
tranche, evaluated over the same three selector fixtures and origins 1, 5,
and 10. This gives 12,288 workers and restores full-registry balance. Each
worker must retain the following contract:

- 500 washout rows, 1,000 internal-fit rows, and 300 internal-calibration rows;
- no protected final-evaluation row loaded;
- teacher forcing between rolling origins;
- recursive Gaussian posterior-predictive-mixture evolution within each
  30-step origin;
- intercept plus every full reservoir layer in the readout;
- no raw input in the readout and no state reduction;
- the frozen seven-level quantile grid and DGP-integrated score functional.

The R1B finalizer combines R1A and R1B only when schemas, serialized types,
worker identities, source commits, worker-plan hashes, forecast operators,
oracle identities, and protected-row counts agree exactly. It then reapplies
the frozen fit-capability and baseline-improvement rules to the complete
8,192-candidate registry.

## Decision boundary

R1B does not auto-launch a later stage. After all workers finish, it performs
one of two actions:

1. Freeze an R2 frontier of at most 1,024 candidates, retaining the historical
   authority, when an improving interior frontier exists.
2. Stop at `LOCAL_EXPANSION_REQUIRED_NOT_PREPARED` when baseline improvement is
   absent or at least one quarter of the top 32 eligible candidates remains on
   a declared boundary.

Only one local expansion is permitted by the contract. The protected final
evaluation remains closed in either outcome.

## Runtime policy

The launcher is restricted to Muscat and pinned R 4.6.0. It requires explicit,
distinct physical CPU IDs, caps execution at 15 workers, retains at least eight
free physical cores, and requires at least 80 GiB free on `/data` and 128 GiB
available memory. BLAS and OpenMP are forced to one thread per worker. Complete
workers are reusable only when their source HEAD and worker-plan hash match.

The launcher records both the frozen scientific identity and the separate
control identity. It never launches R2, normal-RHS fitting, quantile VB/MCMC,
protected confirmation, dense-grid work, article projection, or Overleaf
publication.

## Validation

Before launch, the lane must pass:

- the focused decision, schema, scheduler, and production-preflight test;
- the exact additive-source guard and its mutation checks;
- shell syntax and R parse checks;
- `git diff --check`;
- a clean, pushed control branch with upstream synchronization;
- a clean, synchronized frozen scientific branch;
- a final capacity recheck immediately before worker admission.

The completed RNNC posterior-UQ result is supplementary review evidence, and
the active K73 dense-grid fit is independent exploratory work. Neither can
change this student-t selection contract or block R1B while the host-capacity
gate passes.

No article or Overleaf file is modified by this continuation.
