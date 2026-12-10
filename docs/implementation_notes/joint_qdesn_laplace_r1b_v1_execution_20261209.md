# JOINT Laplace Bridge R1B Execution Control

## Purpose and decision

This continuation executes only the frozen tranche-B (`R1B`) half of the
`laplace_bridge` normal-ridge architecture screen. The completed R1A
campaign has 12,288 of 12,288 terminal workers, no failures, 100 fit-capable
candidates, and 35 candidates that improve the matched historical baseline.
Its predeclared boundary-concentration trigger fired: 67 of the top 100 and 21
of the 35 baseline-improving candidates lie on a declared boundary. All other
R1B triggers were false. The complementary balanced tranche is therefore
necessary to resolve the location of the architecture frontier, not to rescue
a failed or unproductive first screen.

R1B is the smallest scientifically justified next action. It does not reopen
the registry, alter the score, tune from protected evaluation data, or repeat
completed R1A work. It evaluates the already frozen complementary candidates
under the same internal fixtures and recursive validation policy.

## Frozen authority

- Scientific branch:
  `work/joint-qdesn-laplace-r1a-v1-20261209`
- Scientific HEAD:
  `613b0c0bccbc60878a2f15863ca6e34ae240bb85`
- Scenario: `laplace_bridge`
- R1A worker-plan SHA-256:
  `5bd1aaa657148bfb089603b32f16ad439ba0d9cf5c0a501604f9d66460f8fc89`
- R1B worker-plan SHA-256:
  `4a798506a5930c94eddc5304e1f8d989cd444ddac150015c5103b4493f63b48c`
- R1A final-manifest SHA-256:
  `6517862a4e962b8f0f44eab63942d25b0c5f5b2e482e74a4ac4503173276e304`
- R1A decision SHA-256:
  `f618a17c336be74ec1efd33484f9d6c2618ebebd437da1b58ef82bedc80721db`
- R1A tracked-source manifest SHA-256:
  `cfb7cdc60c22a2999f4871f4c351f829dbab8355d98857c6e89c8b4d9f47f602`
- R1B additive application-source manifest SHA-256:
  `87eed3514ab62f74ddc6c16a7cf3f503501f087627a846c0519bb4777cef2e87`

Preflight also pins and verifies the oracle, matched baseline, preparation,
scientific contract, screening axes, execution contract, and selector-fixture
manifests. The scientific worktree must remain clean, synchronized, and at
the exact HEAD above. The control lane is additive and records its own
separate branch and commit identity.

The R1A numerical winner reduced training location MAE from 0.09205 to
0.03347 and horizon-one location MAE from 0.07738 to 0.03113. Its recursive
DGP-integrated aCRPS improved more modestly, from 0.36238 to 0.36005. R1B is
therefore necessary to distinguish a stable fit-and-forecast frontier from a
one-sided boundary result.

## Scientific contract

The frozen R1B plan contains 4,096 candidates crossed with three internal
selector fixtures, for 12,288 workers. Together with R1A it restores balanced
coverage of the complete 8,192-candidate registry. Every worker retains:

- 500 washout rows, 1,000 internal-fit rows, and 300 internal-calibration rows;
- no protected final-evaluation row loaded or used for selection;
- teacher forcing only when advancing between rolling origins;
- recursive Gaussian posterior-predictive-mixture evolution within each
  30-step origin;
- intercept plus every full reservoir layer in the readout;
- no raw input in the readout and no state reduction;
- the frozen seven-level grid and DGP-integrated aCRPS functional; and
- the same deterministic reservoir seeds, architecture registry, and
  fit-capability margins used by R1A.

The finalizer combines R1A and R1B only after checking schemas, serialized
types, source commits, plan hashes, forecast operators, oracle identities,
worker identities, and protected-row counts. It then reapplies the frozen
selection rules to all 8,192 candidates.

## Decision after R1B

The continuation never auto-launches another scientific stage. It produces
one of two frozen outcomes:

1. `R1B_COMPLETE_R2_FROZEN_NOT_LAUNCHED` with an R2 frontier of at most 1,024
   candidates, retaining the historical authority, when an improving interior
   frontier exists.
2. `R1B_COMPLETE_LOCAL_EXPANSION_REQUIRED_NOT_PREPARED` when no baseline gain
   remains or at least one quarter of the top 32 eligible candidates is still
   on a declared boundary.

Only one separately reviewed local expansion is permitted. R2, RHS fitting,
quantile VB, MCMC, protected confirmation, dense-grid experiments, article
projection, and Overleaf publication remain outside this launch.

## Reproducible implementation

The control branch adds a dedicated contract, R control module, check and
finalization entry points, status report, capacity-gated launcher, focused
tests, exact additive-source guard, and tracked source inventory. Runtime
outputs stay in the existing ignored R1A campaign root so the frozen fixtures
and completed workers are reused without copying or mutating tracked source.

The launcher is restricted to Muscat and pinned R 4.6.0. It requires explicit
distinct physical CPU IDs, caps execution at 15 workers, leaves at least eight
physical cores free, and requires at least 80 GiB free on `/data` and 128 GiB
available memory. BLAS and OpenMP are fixed to one thread. Atomic workers are
reused only when both the scientific HEAD and R1B plan hash match.

## Verification and launch sequence

1. Verify the frozen R1A Git state, all pinned hashes, and every source
   manifest from disk.
2. Run focused decision, schema, scheduler, production-preflight, and
   additive-source-guard tests under R 4.6.0.
3. Run the inherited R1A scientific regression, R1B source-guard mutation
   checks, generic operator-aligned regression, R parse checks, shell syntax
   checks, and `git diff --check`. The original R1A exact-delta source guard is
   expected to reject every additive continuation; the R1B guard composes the
   checks by freezing every R1A source byte and authorizing only the eight new
   application paths.
4. Commit and push the dedicated control branch; require clean `0/0` remote
   synchronization before launch.
5. Recompute physical-core occupancy, disk, and memory immediately before
   worker admission. Use only presently free physical cores while preserving
   the eight-core reserve.
6. Launch detached at reduced priority, monitor process affinity, first atomic
   outputs, worker logs, and the absence of failure markers.
7. Leave the campaign running in the background. Do not infer the post-R1B
   scientific action until the finalizer records its frozen decision.

K73 and RNNC are independent supplementary lanes. Their processes and runtime
are not modified by this continuation and their results cannot alter this
screening contract.

No article or Overleaf file is modified.

The R1A detached wrapper wrote the literal bytes `0n` in its outer tracker.
The authoritative in-runtime orchestration receipt is `0`, the health rerun
passes, and every final-manifest artifact verifies. This formatting-only
tracker defect does not require a scientific rerun. The R1B detached wrapper
must use the quoted format `printf '%s\n' "$code"`.
