# JOINT Regime-Shift Operator-Aligned RHS Calibration V1

Date: 2026-12-02

## Purpose

This lane continues the frozen regime-shift architecture search after R3. R3 closed the
reservoir-selection question by choosing `regime_shift__aoa_v1_2548` across three
unprotected fixtures, three reservoir seeds, and all ten internal rolling origins. This
lane calibrates only the normal regularized-horseshoe readout for that architecture.

The lane does not reopen architecture selection, inspect protected evaluation rows,
fit quantile models, alter article assets, or integrate an intermediate result. It is a
stage-gated continuation toward the eventual super-final JOINT result.

## Frozen Inputs

| Item | Frozen value |
|---|---|
| Scientific scorer branch | `work/joint-qdesn-all-scenario-operator-aligned-base-v1-20261129` |
| Scientific scorer HEAD | `aee8181eab15dcd7c87b8733a5af43550cebeb01` |
| Completed R3 control parent | `4879eebdc2ce54eef75f2673e063a9542319c7eb` |
| Selected architecture | `regime_shift__aoa_v1_2548` |
| Historical authority comparator | `regime_shift__aoa_v1_0001` |
| Canonical-seed R2 comparator | `regime_shift__aoa_v1_1787` |
| R3 final-manifest SHA-256 | `ecfb333324d1c7d6950e6a7a9d2e9beaf63cd1f72e8033777eb02f5f4471a1bd` |
| R3 decision SHA-256 | `756ce6e1f678b929b8b5e9f7aee60cf04451ee06e942b852f1933dde43f32455` |
| R3 selected-row SHA-256 | `4560fbdb27ea2aedd2951df2505dfd8ef6937e4eac7851ecca12288e26148809` |
| Ten-origin oracle manifest SHA-256 | `bee90d28c1bdb091cd189415e22c06d3c24dd714c5eca6b04f3d62d28a210bf3` |

All hashes, manifests, fixture identities, oracle maps, source commits, and plan hashes
must verify before a worker can run.

## Why This Is the Correct Next Stage

The completed search established a seed-robust reservoir architecture but did not
calibrate the RHS global and slab shrinkage for that architecture. Jumping directly to
AL/exAL quantile fitting would confound architecture quality, normal-readout shrinkage,
and quantile-likelihood tuning. Reopening reservoir search would discard a completed
selection decision and spend compute on a question R3 already answered.

The intended funnel is therefore:

`R3 architecture -> H1 RHS global scale -> H2 RHS slab -> frozen M1 median-AL plan`

H1 and H2 use the same operator-aligned Gaussian posterior-predictive mixture used by
R3. They do not use the older deterministic recursive-mean scorer. This keeps the
selection target aligned with the recursive multi-horizon action that downstream
quantile models must support.

## H1: Global RHS Scale

H1 crosses ten predeclared `tau0` values with all nine architecture contexts:

- scales: `1e-10`, `1e-8`, `1e-6`, `1e-4`, `1e-2`, `1`, `100`, `1000`, `10000`, `100000`;
- three unprotected selector fixtures;
- reservoir-seed offsets `0`, `101`, and `202`;
- internal origins `1:10`;
- total: 90 workers.

Each worker fits normal RHS VB with `max_iter=500`, `min_iter=50`, and `tol=1e-3`.
Failure to meet the numerical stopping tolerance is review evidence, not an automatic
scientific rejection. Nonfinite score or quantile functionals, nonfinite recursion, any
protected-row access, or a broken artifact identity is disqualifying.

Profiles must retain acceptable training and horizon-one location recovery relative to
the frozen R3 selected architecture. Among fit-capable profiles, ranking uses mean
DGP-integrated recursive score, then worst-context score, seed range, worst recursive
location error, and fit error. The top four distinct scales advance to H2.

## H2: Slab Calibration

H2 crosses each of the four H1 scales with:

`learned`, `0.01`, `0.10`, `0.25`, `1`, `4`, `16`, `64`.

This creates 32 profiles and 288 workers over the same nine contexts. A fixed slab is
compared only with the learned slab at the same H1 scale. This prevents a scale change
from being misattributed to slab fixing.

The selected profile may improve by any positive amount. A fixed-slab profile is
support-eligible only when:

1. its matched mean score is strictly lower;
2. at least two of three reservoir-seed means favor it; and
3. at least five of nine fixture-seed contexts favor it.

Learned-slab profiles remain eligible by construction. Imperfect VB stopping behavior
is review evidence unless the score or quantile functionals are pathological. The top
three supported profiles form a frozen 216-row M1 plan across eight AL scale
multipliers. H2 cannot launch M1.

## Forecast and Score Contract

- Forecast policy: teacher forcing between internal origins and recursive
  posterior-predictive propagation within each multi-horizon origin.
- Transition operator: `app_joint_aoa_recursive_gaussian_mixture`.
- Primary ranking target: origin-marginal DGP-integrated finite-grid quantile score.
- Compatibility evidence: realized finite-grid aCRPS and oracle location errors.
- Quantile grid and quadrature: inherited unchanged from the frozen scientific lane.
- Protected evaluation rows: never loaded.
- Article and Overleaf files: never modified.

The per-worker audit packet contains the score row, per-origin forecast details, VB
trace, warnings, source/control identities, fixture/oracle hashes, and artifact manifest.
Bulky fitted objects are not retained because downstream M1 deliberately refits a
matched normal initializer under its own frozen plan.

## Runtime and Reproducibility

- Host: Muscat only.
- R: pinned `4.6.0`.
- Maximum: 15 distinct physical cores, one worker per physical core.
- Reserve: at least three physical cores remain free.
- Threading: BLAS/OpenMP thread counts fixed to one.
- Capacity gates: at least 80 GiB free under `/data` and 128 GiB available memory.
- Git: dedicated branch only, clean and exactly synchronized with its upstream.
- Runtime: ignored scientific worktree only; no generated artifacts enter Git.
- Restart: an output is reusable only when artifact hashes, scientific HEAD, plan hash,
  control HEAD, and control-module hash all match.

## Launch Sequence

1. Run focused tests without production mutation.
2. Commit and push the dedicated control branch.
3. Freeze and verify the 90-row H1 plan in the ignored scientific runtime.
4. Run the production preflight against the frozen R3 and oracle evidence.
5. Audit live physical-core, memory, and disk capacity.
6. Launch H1 in a detached session and monitor early workers.
7. Close H1, verify all manifests, and inspect the four advanced scales.
8. Launch H2 only after the H1 decision explicitly authorizes it.
9. Close H2 and freeze, but do not launch, M1.
10. Commit the reproducibility closeout metadata and leave the branch clean and synced.

## Explicit Stops

The lane must stop rather than improvise if frozen hashes change, a protected path is
opened, source/control branches are dirty or unsynchronized, a plan identity changes,
or too few fit-capable/supported profiles remain. It must not silently widen grids,
change margins, select a reservoir seed, use article fixtures, or integrate an
intermediate result.
