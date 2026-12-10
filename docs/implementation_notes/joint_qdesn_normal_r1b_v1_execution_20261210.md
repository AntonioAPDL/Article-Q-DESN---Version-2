# JOINT Normal Bridge R1B Execution Control

## Purpose and decision

This continuation executes only the frozen tranche-B (`R1B`) half of the
`normal_bridge` normal-ridge architecture screen. R1A completed all 12,288
workers without failure and produced 89 fit-capable candidates, 84 of which
improved the matched historical control. Its predeclared boundary trigger
fired because 25 of the top 32 eligible candidates lie on a searched boundary.
The other five R1B triggers were false. The complementary balanced tranche is
therefore necessary to resolve the architecture frontier, not to rescue an
unproductive or unstable first screen.

R1B is the smallest scientifically justified next action. It does not reopen
the registry, alter the score, tune from protected evaluation data, or repeat
completed R1A work. It evaluates the already frozen complementary candidates
under the same internal fixtures and recursive validation policy.

## Frozen authority

- Scientific branch:
  `work/joint-qdesn-normal-r1a-v1-20261210`
- Scientific HEAD:
  `e70124a1da864fa547e75fdcbf5efcdf5e15bfc3`
- Scenario: `normal_bridge`
- R1A worker-plan SHA-256:
  `d66a9d95f8b8410c7f61b01b425f28b3edc2aab19f05d0d930ef453383dfe716`
- R1B worker-plan SHA-256:
  `b431e2d53b52cc8ec7fa988034c48c1a03c38b048f1fbbfc1e056f87ee920641`
- R1A final-manifest SHA-256:
  `a5a587578e60b16b1dc47660445fe6baf87092b2c0f1f350c8abae104bf51a74`
- R1A decision SHA-256:
  `dcc5988850b9a80574fd24f5429222a84fbb2091948ac5fc8f5bf76cd00a46a7`
- R1A tracked-source manifest SHA-256:
  `2c602debef1728523bb732278ff986aee0f62396ca81a4e012a758d0805f2c7a`
- R1B additive application-source manifest SHA-256:
  `fb3e08fb8835a5078bb4faa47753f0481473f96efc8fa0cddaa426c3322d8c5f`

Preflight also pins and verifies the oracle, matched baseline, preparation,
scientific contract, screening axes, execution contract, and selector-fixture
manifests. The scientific worktree must remain clean, synchronized, and at
the exact HEAD above. The control lane is additive and records its own
separate branch and commit identity.

The R1A numerical winner reduced training location MAE from 0.07359 to
0.04165 and horizon-one location MAE from 0.04093 to 0.03751. Its recursive
DGP-integrated aCRPS improved from 0.34386 to 0.33997. R1B is required because
the winner and 24 additional top-32 eligible candidates remain on a declared
search boundary, not because the fit or recursive score failed.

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

The R1A detached controller exited zero and its in-runtime receipt, health
summary, decision, and final manifest agree. The R1B detached wrapper uses the
quoted format `printf '%s\n' "$code"`.
