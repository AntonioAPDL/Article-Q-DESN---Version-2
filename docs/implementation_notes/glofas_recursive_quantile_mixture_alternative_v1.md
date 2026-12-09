# GloFAS Recursive Quantile-Mixture Alternative v1

## Scope

This lane evaluates a shared-grid recursive predictive mixture as an alternative
forecast operator for the already fitted GloFAS quantile DESNs. It does not
replace the accepted Normal-RHS external-driver authority and does not alter any
DESN screening result, fit, prior, or article asset.

At each horizon and for each posterior/inner-path particle, the operator:

1. advances the fitted reservoir using that particle's previously generated
   response path;
2. evaluates all seven quantile readouts on the same state;
3. applies the frozen monotone quantile-grid contract;
4. interpolates the finite quantile CDF, with bounded exponential tails;
5. samples one response and inserts it into unavailable future response lags.

The primary numerical contract is 126 posterior draws times 16 inner paths
(2,016 particles). The bounded mechanism pilot uses 126 times 4 (504 particles).
Thirty-two stratified uniforms summarize the particle mixture at the seven
reported probabilities.

## Statistical Boundaries

- The GloFAS VB artifacts retain full covariance within each quantile block but
  no native cross-quantile covariance. v1 therefore uses a fixed variational
  product coupling across tau and labels that approximation in every run.
- A replay at the protected Dec-25 origin is diagnostic only. It is not eligible
  for operator selection or article authority.
- Part 2 directly forecasts discrepancy. Corrected USGS quantiles remain
  unavailable without a declared future GloFAS reference path.
- Part 3 requires a predeclared dependence coupling between generated USGS and
  discrepancy innovations. The intended first candidate is a frozen Gaussian
  copula estimated from the accepted Part 3 Normal-RHS innovation law.
- Part 4 changes its posterior target if its Gaussian latent-path prior is
  replaced. No Part 4 refit is authorized until Parts 1-3 pass valid internal
  qualification.

## Qualification Ladder

1. Unit and R/C++ equivalence tests.
2. Tiny authoritative-data smoke for one Part 1 family.
3. Bounded Part 1/2 mechanism pilot for all four quantile families.
4. Valid internal qualification using held-out origins or limited origin-specific
   readout refits with the Search III geometry frozen.
5. Part 3 Gaussian-copula experiment, only after Parts 1/2 pass.
6. Optional Part 4 Gaussian moment-matched prior experiment, only after Part 3.
7. One protected final replay after every choice is frozen.

The launcher and runner hard-code `selection_eligible = FALSE` and
`article_authority_eligible = FALSE` for the mechanism pilot. Promotion requires
a separate, reviewed qualification contract.

## Files

- `application/R/glofas_recursive_quantile_mixture.R`: numerical and artifact API.
- `application/src/glofas_recursive_quantile_mixture.cpp`: sparse, particle-batched D=1 backend.
- `application/scripts/457_run_glofas_recursive_qmix_pilot.R`: one bounded job.
- `application/scripts/458_check_glofas_recursive_qmix_pilot.R`: health and authority guard.
- `application/scripts/459_launch_glofas_recursive_qmix_pilot.py`: resumable eight-job Part 1/2 launcher.
- `application/scripts/460_build_glofas_recursive_qmix_mechanism_report.R`: protected diagnostic comparison and closeout.
- `application/tests/test_glofas_recursive_quantile_mixture.R`: numerical and R/C++ parity tests.

## Bounded Pilot Result

The 504-particle mechanism pilot completed 8/8 Part 1/2 jobs with zero
failures. All canonical output grids were finite and noncrossing, and no tail
slope cap was activated. Independent fits required substantially more
particle-level isotonic contraction than joint fits.

The protected Part 1 replay is not selection eligible, but it is uniformly
unfavorable as a mechanism diagnostic: mean check loss increased by 0.054 to
0.107 across the four families relative to the accepted Normal-driver operator.
Part 2 cannot be scored as corrected USGS without future retrospective GloFAS.

The original gate therefore stopped before Part 3 coupling or Part 4 refitting.
On 2026-12-08 the operator explicitly authorized a protected Part 3/4
continuation despite that unfavorable result. This continuation is an
alternative-mechanism experiment, not model selection and not an authority
candidate. The accepted Normal-driver authority remains unchanged.

## Protected Part 3/4 Continuation

Part 3 uses 125 posterior draws and four inner response draws per posterior
draw, giving exactly 500 aligned paths. USGS and discrepancy transitions use a
frozen Gaussian copula with correlation `-1/sqrt(2)`, which is the innovation
correlation implied by the accepted Part 3 Normal construction
`Y = q + sigma*z_reference` and
`D = d + sigma*(z_glofas - z_reference)`. Each component recursively updates
its own reservoir from its generated path, and every path enforces
`GloFAS = USGS + discrepancy`.

Part 4 changes only the quantile models' truth-free future-USGS prior. The
prior is a stabilized joint Gaussian moment match to the first 28 issued days
of the 500 Part 3 joint-AL USGS paths. The accepted truth-free design,
200-iteration configurations,
Normal-RHS initializer, ensemble likelihood, scoring firewall and dependency
graph remain fixed. Normal Ridge and Normal RHS are not refitted. All 16
quantile fits are written to a new runtime and remain explicitly ineligible
for selection or article authority.

Additional files:

- `application/scripts/461_run_glofas_part3_recursive_qmix.R`: one Part 3
  matched-path qmix family.
- `application/scripts/462_prepare_glofas_part4_recursive_qmix_prior.R`:
  fail-closed construction of the isolated Part 4 runtime and qmix prior.
- `application/scripts/463_launch_glofas_part4_recursive_qmix_prior.py`:
  dependency-aware, one-thread-per-fit Part 4 scheduler.
