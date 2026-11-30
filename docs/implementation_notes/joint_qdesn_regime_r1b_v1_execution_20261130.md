# JOINT regime-shift R1B execution control

## Purpose

This lane executes only the already frozen tranche-B (`R1B`) half of the
regime-shift broad normal-ridge screen. It does not change the candidate
registry, fixtures, score, forecast operator, reservoir implementation, model
priors, or scientific source used by the completed oracle, baseline, and R1A
workers.

The scientific scorer remains the clean, synchronized worktree at commit
`aee8181eab15dcd7c87b8733a5af43550cebeb01`. The continuation branch contains
only execution controls, validation, and the combined R1A+R1B finalizer. R1B
workers therefore record the same scientific source identity as R1A, making
the two frozen tranches exactly combinable.

## Why R1B is necessary

R1A completed all 12,288 planned workers with no execution failures. It found
84 fit-capable candidates and 35 candidates that improved the matched
baseline, but 25 of its top 32 candidates were on a searched boundary and only
24 of the top 64 were stable across all three selector fixtures. Those
predeclared triggers require the complementary balanced half of the 8,192-row
candidate registry before a calibration frontier can be trusted.

## Immutable inputs

The control contract pins the scientific commit, branch, source manifest,
R1A/R1B plans, oracle manifest, baseline manifest, R1A result manifest,
R1A decision, and scenario freeze manifest by SHA-256. Preflight also verifies
all nested artifact manifests and proves that the R1B plan contains exactly
4,096 disjoint candidates with three contexts each and no protected final-
evaluation paths.

The launch is restart-safe: only workers with an absent or invalid `DONE`,
summary, manifest, source-commit identity, or plan identity are admitted.
Completed compatible workers are reused byte-for-byte.

## Execution and capacity

The launcher is authorized only on Muscat with pinned R 4.6.0. It accepts at
most 15 distinct physical cores, pins one single-threaded worker to each core,
and requires at least three additional reviewed physical cores to remain free.
It also requires at least 80 GiB free on `/data` and 128 GiB available memory.
The control and scientific worktrees must both be clean and exactly synchronized
with their own upstream branches before any worker starts.

## Combined decision

After all 12,288 R1B workers terminate, the finalizer verifies 24,576 unique
candidate-context results, 8,192 candidates with three contexts each, exact
tranche coverage, a common scientific source, matching plan hashes, the frozen
predictive-mixture operator, and zero protected rows loaded.

The fit-first gates are recomputed on the combined evidence. If no candidate
improves the matched baseline, no eligible top candidate exists, or at least
25% of the eligible top 32 lie on a searched boundary, finalization stops at
`LOCAL_EXPANSION_REQUIRED_NOT_PREPARED`. It does not improvise or launch a new
search. Otherwise it freezes, but does not launch, an R2 frontier containing
the historical authority and at most 1,023 eligible fit-capable candidates.
The 1,024 count is a ceiling, not a quota; ineligible candidates are never used
to pad the plan.

No protected confirmation, MCMC, article fixture, manuscript asset, article
edit, integration, or Overleaf publication is authorized by this lane.

## Required verification

- parse the module, check, finalizer, and launcher;
- run `test_joint_qdesn_regime_r1b_v1.R` with the production preflight enabled;
- rerun the base, execution, and additive-source-guard tests;
- verify the exact additive source manifest and `git diff --check`;
- commit and push the dedicated continuation branch before launch;
- write a capacity receipt and monitor initial worker completions and failures.

Downstream work remains explicitly frozen until the combined finalizer reaches
one of its documented terminal states and its output manifest verifies.
