# JOINT asymmetric-tail R1B execution control

## Purpose

This continuation executes only the already frozen tranche-B (`R1B`) half of
the `asymmetric_laplace_tail` normal-ridge screen. The completed R1A campaign
found 145 fit-capable candidates and 39 candidates below the matched baseline,
but its predeclared boundary-concentration trigger fired. The complementary
balanced tranche is therefore required before the architecture frontier can be
interpreted.

This lane does not change the candidate registry, DGP fixtures, DESN axes,
score, forecast operator, reservoir implementation, fit margins, priors, or
scientific source. Workers execute from the clean frozen R1A worktree at
`4fae1006d8b67622c61853e05d085e8fb32e0165`; this branch supplies only
execution controls and combined R1A+R1B finalization.

## Frozen inputs

Preflight pins and verifies:

- the R1A scientific branch and commit;
- its exact reproducibility source manifest;
- the campaign preparation manifest and recorded verification;
- the frozen scientific contract and screening axes;
- the asymmetric-tail execution contract and fixture manifest;
- the oracle, matched-baseline, and R1A final manifests;
- the R1A terminal decision; and
- the disjoint 12,288-row R1A and R1B plans.

The R1B plan contains 4,096 candidates crossed with three selector fixtures.
The plan is disjoint from R1A, their union is the complete 8,192-candidate
registry, and no protected final-evaluation path is present. Completed workers
are reusable only when `DONE`, summary, artifact manifest, scientific commit,
and plan identity all match.

## Capacity and execution

Execution is authorized only on Muscat under pinned R 4.6.0. The launcher:

- requires an explicit list of 1-15 distinct physical-core CPU IDs;
- pins one low-priority, single-threaded worker to each physical core;
- refuses occupied cores and retains at least eight free physical cores;
- requires at least 80 GiB free under `/data` and 128 GiB available RAM;
- requires both control and scientific branches to be clean and synchronized;
- closes the preflight race immediately before worker admission; and
- runs the combined finalizer only after every pending R1B worker exits.

The production launch must wait until the active RNNC benchmark releases its
ten cores. The active K73 sensitivity remains untouched on its isolated core.

## Combined decision

After all R1B workers terminate, finalization verifies all 24,576
candidate-context rows, complete registry coverage, common scientific and plan
identities, the frozen predictive-mixture operator, and zero protected rows.
It then reapplies the frozen fit-first rules to the combined evidence.

If the eligible top-32 frontier remains boundary-concentrated, finalization
stops at `R1B_COMPLETE_LOCAL_EXPANSION_REQUIRED_NOT_PREPARED`. Otherwise it
freezes, but does not launch, an R2 frontier containing the historical
authority and at most 1,023 additional eligible candidates. It never pads the
frontier with ineligible candidates and never auto-launches R2.

## Boundaries

This lane cannot open the protected Arm-B evaluation, fit VB or MCMC quantile
models, modify K-grid or RNNC runtime, update article assets, merge main, or
publish Overleaf. Its outputs remain ignored runtime evidence until the
combined decision and manifests pass review.

## Required verification

1. Parse the module and all control scripts.
2. Run the focused unit test and its production frozen-input preflight.
3. Re-run the asymmetric R1A and source-guard regressions.
4. Run `bash -n`, `git diff --check`, and exact tracked-file inventory checks.
5. Commit and push the dedicated continuation branch before launch.
6. Recheck RNNC completion and physical-core capacity before selecting CPUs.
7. Monitor initial worker completions, failures, CPU affinity, disk, and RAM.
8. Accept terminal status only after the final manifest independently verifies.
