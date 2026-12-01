# JOINT regime-shift local expansion execution

## Decision basis

The complete regime-shift broad screen contains 24,576 verified worker outputs,
covering 8,192 candidates on three unprotected selector fixtures. The corrected
combined analysis found 177 fit-capable candidates and 67 candidates improving
the matched baseline. The top 32 are stable across fixtures, but 23 of those 32
are on a searched boundary. This 71.875% concentration exceeds the frozen 25%
trigger, so the predeclared single local expansion is justified. No worker rerun
is needed to establish that decision; the original finalizer failure was only a
stage-specific worker-ID column-name mismatch.

## Corrected closeout

The R1A and R1B summaries differ in `r1a_worker_id` versus `r1b_worker_id` and
in one CSV-inference detail: `source_rhs_tau0` is entirely missing in R1A and
is therefore read as logical, while numeric metadata are present in R1B. The
corrected finalizer renames each worker ID to `screen_worker_id`, converts only
an all-missing logical `source_rhs_tau0` to numeric, requires all remaining
names and classes to be identical, and only then binds the rows. A non-missing
logical value is rejected. It preserves the original failed pipeline receipt
and reruns the finalizer alone. The fitted worker outputs, forecast operator,
scores, fixtures, and source commit are unchanged.

The completed local expansion also has no warning text in any worker. Base R
therefore reads that all-blank CSV column as logical, while the prior screen has
three genuine warning strings and reads it as character. The same strict
normalizer converts only an all-missing logical `warning_messages` column to
empty character strings; a non-missing logical value remains an error.

## Local design

The expansion is deterministic and balanced around the 32 stable eligible
anchors. It retains 32 previously unseen structural signatures per anchor,
for 1,024 candidates and 3,072 worker-context evaluations. It explores local
state budgets no larger than 84, short response lags, broader input scaling,
layer-specific leakage perturbations, subcritical and explicitly opted-in
spectral radii up to 1.20, and local recurrent/input sparsity changes. Depth and
reservoir seed remain anchored. Every candidate remains eligible for the joint
backend.

The selector fixtures, broad origins `1,5,10`, DGP oracle bank, Gaussian
posterior-predictive-mixture operator, recursive-path count, report uniforms,
scientific scorer commit, and all prior R1A/R1B artifacts remain fixed. Final
evaluation rows, article fixtures, and protected arm B remain closed.

## Runtime and stopping rule

The Muscat launcher admits at most 15 single-threaded workers on distinct
physical cores and requires at least three other physical cores, 80 GiB free
on `/data`, and 128 GiB available memory. Both the control and scientific
branches must be clean, pushed, and synchronized. Worker reuse requires valid
manifests plus exact scientific-commit and plan-hash identities.

After all 3,072 workers complete without failure, the finalizer recomputes the
combined 9,216-candidate evidence and freezes an R2 plan of at most 1,024
fit-capable candidates over ten calibration origins. It does not launch R2.
No second local expansion is permitted, even if the selected frontier remains
near a boundary.

## Explicit exclusions

This lane does not run VB, MCMC, protected confirmation, dense-grid models, or
article generation. It does not alter the frozen scientific source, retune on
evaluation data, merge main, touch Overleaf, or modify other scientific lanes.
