# JOINT Nonlinear reservoir-friendly R1B execution control

## Purpose and decision

This continuation executes only the frozen tranche-B (`R1B`) half of the
`nonlinear_reservoir_friendly` normal-ridge architecture screen. The completed R1A
campaign has 12,288 of 12,288 terminal workers, no failures, 1,284 fit-capable
candidates, and 757 candidates that improve the matched historical baseline.
Its predeclared boundary-concentration trigger fired; all other R1B triggers
were false. The complementary balanced tranche is therefore necessary to
resolve the location of the architecture frontier, not to rescue a failed or
unproductive first screen.

R1B is the smallest scientifically justified next action. It does not reopen
the registry, alter the score, tune from protected evaluation data, or repeat
completed R1A work. It evaluates the already frozen complementary candidates
under the same internal fixtures and recursive validation policy.

## Frozen authority

- Scientific branch:
  `work/joint-qdesn-nonlinear-r1a-v1-20261207`
- Scientific HEAD:
  `1694af33d5da5179d3108a919927550a96be7a91`
- Scenario: `nonlinear_reservoir_friendly`
- R1A worker-plan SHA-256:
  `ecba46c0d45027b0bbe737750e87a3bb96a3b606a10ce81f21788c389b377c8b`
- R1B worker-plan SHA-256:
  `46cd9d9d5e2050be0a85a04c2bb1d2a1185d9ee97d5f8fd30dd37dbd848610e6`
- R1A final-manifest SHA-256:
  `f1b4aba009ca68aee8666a898ba7f3644c97efee8c00c4b81bd937e60fe3e6d1`
- R1A decision SHA-256:
  `cb4a537dbaa0f35245405e6058e2dff9b084cee6160ec424c2e83ec0e9f05692`
- R1A tracked-source manifest SHA-256:
  `53cc6ccdd21ed6bad22f6f5657bfd0b4d5d55ec54003927c055e2477f6a35019`
- R1B additive application-source manifest SHA-256:
  `c3718ea3fc7fed3ce561c965f321353c8625be1f76be747366f7f37919b1ee48`

Preflight also pins and verifies the oracle, matched baseline, preparation,
scientific contract, screening axes, execution contract, and selector-fixture
manifests. The scientific worktree must remain clean, synchronized, and at
the exact HEAD above. The control lane is additive and records its own
separate branch and commit identity.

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
3. Run source-guard mutation checks, R parse checks, shell syntax checks, and
   `git diff --check`.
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
