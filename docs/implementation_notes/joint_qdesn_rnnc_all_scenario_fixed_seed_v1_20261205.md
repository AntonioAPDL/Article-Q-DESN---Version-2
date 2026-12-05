# RNNC all-scenario fixed-seed comparator campaign

## Purpose

This lane extends the completed `regime_shift` RNNC benchmark to the seven
remaining article mechanisms. It is a supplementary comparator campaign. It
does not replace, retune, or delay the primary MQ-QDESN campaign, and it cannot
change article authority automatically.

The implementation deliberately omits independent reservoir-seed replication.
For each mechanism, every candidate is evaluated under one common frozen
reservoir stream. This preserves paired candidate comparisons while avoiding a
large seed-sensitivity campaign that is not needed for a supplementary model.
The RNNC internal reservoir ensemble remains part of the fitted model and is
not a robustness replicate.

RNNC provenance remains
`independent_reconstruction_not_verified_matlab_port`. The source is frozen at
commit `49bef91ab4a3edf58e37e17de02f9f964b5bfa0a` on
`feature/copula-mqdesn-comparison-20261130`, and its recorded source files are
verified before work begins.

## Frozen comparison contract

- Seven remaining mechanisms are processed sequentially. The completed
  `regime_shift` result is not refit.
- The K7 grid is `0.05, 0.10, 0.25, 0.50, 0.75, 0.90, 0.95`, with the same
  finite-grid trapezoidal weights used by the MQ study.
- Selection uses 500 context rows, 1,000 fit rows, and a disjoint 300-row
  internal recursive calibration window (10 origins by 30 horizons).
- Protected evaluation is unavailable until selection is frozen. The final
  model is refit on 1,300 development rows and evaluated on 990 protected rows
  (33 origins by 30 horizons).
- Origins are teacher-forced; the 30 steps within each origin are recursive.
- The primary action is the parameter-mean plug-in predictive mixture using
  empirical quantile type 1. Posterior-integrated and type-8 actions remain
  sensitivity evidence.
- The primary metric is DGP-integrated finite-grid aCRPS. Realized aCRPS,
  quantile RMSE, fit RMSE, crossings, and per-quantile diagnostics are retained.

## Efficient selection

Each mechanism follows the same fail-closed sequence:

1. **Broad architecture screen:** 96 single-layer ESN candidates. The grid
   combines the established RNNC anchors, unrun historical expansion controls,
   four projections from the mechanism-specific MQ architecture, and 76
   deterministic low-discrepancy candidates. It spans 16--512 units, short and
   long lag sets through lag 90, leakage 0.02--1.00, spectral radius
   0.05--1.10, and broad recurrent/input sparsity and scale ranges.
2. **Optional boundary expansion:** 32 predeclared candidates open once only
   when fewer than 12 fit-capable candidates survive or at least 25% of the top
   candidates lie on a search boundary. This is parameter-space expansion, not
   seed replication.
3. **Architecture refinement:** 12 architectures receive a larger internal
   ensemble and posterior budget.
4. **Prior/bandwidth calibration:** the four strongest fit-capable
   architectures are crossed with 12 prespecified KDE-bandwidth and Weibull
   prior settings (48 cells).
5. **Qualification:** five fit-capable score leaders plus the native RNNC
   reference are compared with a higher-fidelity internal ensemble.
6. **Freeze:** the lowest DGP-integrated score among fit-capable candidates is
   selected. A candidate is fit-capable when its fit RMSE is within the larger
   of 0.01 or 15% of the best eligible fit RMSE. Nonfinite scores and raw
   crossings are ineligible during selection.

The search does not inspect protected outcomes and does not use the protected
evaluation to choose architecture, bandwidth, or prior controls.

## Protected fit and uncertainty

After the selection receipt is immutable, ten workers fit one 100-member RNNC
ensemble on the 1,300 development rows. The final score pools equal-weight
predictive paths across members before extracting quantiles. Posterior UQ then
reuses those exact fitted members: 20 workers construct 100 product-posterior
quantile-action draws using antithetic innovations. No posterior-UQ refit and
no seed replicate are performed.

Credible intervals therefore describe coefficient/readout and predictive
uncertainty conditional on the frozen reservoir ensemble. They do not estimate
reservoir-seed sensitivity. This limitation is explicit in every closeout.

## Runtime and recovery

The controller is resumable and runs only on `muscat.be.ucsc.edu` under pinned
R 4.6.0. Before every stage it inventories physical cores and chooses at most
20 currently idle physical cores, with one numerical thread per worker. It
always leaves at least eight physical cores outside RNNC and waits when fewer
than eight are safely available. `/data` free space and available memory must
remain above 100 GiB and 96 GiB, respectively.

Worker outputs are published atomically with SHA-256 manifests. A restarted
controller verifies and reuses completed workers. The ignored runtime is:

`application/cache/joint_qdesn_rnnc_all_scenario_fixed_seed_v1_20261205`

The controller records stage-specific capacity receipts and ends with a
seven-scenario review packet. It does not merge `main`, edit article files,
publish Overleaf, or promote RNNC results.

## Workload

Per mechanism, the ordinary path has 192 computational workers: 96 broad, 12
architecture, 48 calibration, 6 qualification, 10 final-fit shards, and 20 UQ
workers. The optional expansion adds at most 32 workers. Across seven
mechanisms this is 1,344 workers ordinarily and at most 1,568 with every
expansion. These are bounded one-thread jobs, not simultaneous cores.

## Review gates

A mechanism closes only when all plans and artifact manifests verify, the DGP
oracle passes its split-half and horizon-one checks, the protected chronology
matches the MQ task, all 100 posterior-action draws are present, and the final
state is `COMPLETE_REVIEW_ONLY`. Final article comparison requires a separate
combined projection with the frozen completed `regime_shift` RNNC result.
