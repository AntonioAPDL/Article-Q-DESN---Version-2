# JOINT regime-shift RNNC calibration V2

## Decision

RNNC V1 was a valid native benchmark but not a competitive calibration. It evaluated four
anchors and skipped its twelve-point expansion because the best anchor was less than 25%
worse than the MQ validation reference. That gate answered whether the reconstruction was
catastrophic; it did not answer whether RNNC had been tuned fairly. V2 therefore performs a
mandatory, staged architecture and prior search. V1 remains frozen and reproducible.

This lane is selection-only. It cannot read the previously evaluated final window, cannot
change article authority, and cannot promote RNNC. Its output is one frozen specification
for a later fresh protected comparison.

## Frozen scientific contract

- Scenario: `regime_shift` only.
- Chronology: 500 context rows, 1000 fitting rows, and 300 unprotected calibration rows.
- Calibration: ten teacher-forced origins separated by observed 30-row blocks; each origin
  contains a fully recursive 30-step forecast.
- Grid: `0.05, 0.10, 0.25, 0.50, 0.75, 0.90, 0.95` with the frozen trapezoidal weights.
- Primary action: pooled reservoir paths, empirical type-1 quantiles, posterior-mean
  readout parameters fixed for each recursive path.
- Primary ranking: mean matched-replicate DGP-integrated finite-grid aCRPS.
- Secondary evidence: realized aCRPS, oracle quantile RMSE, fit RMSE, type-8 sensitivity,
  lambda diagnostics, runtime, and crossing counts.
- Context observations are used only to initialize states. KDE margins and readouts use
  the 1000 fitting rows only. No future observation enters a recursive block.

## Search

### A. Mandatory broad screen

The 64 frozen architectures comprise four V1 anchors, twelve V1 expansion points that were
never run, four MQ-informed single-layer transfers, and 44 deterministic low-discrepancy
points. The search spans 24--320 states, seven short and long lag patterns, leak 0.05--1,
spectral radius 0.05--0.99, connection probability 0.03--0.40, input probability
0.03--1, input scale 0.003--0.70, and bias scale 0.003--0.30. Two separated S1 replicates,
four reservoir members, and 150 warmup plus 150 stored lambda draws are used. The top eight
scores plus four deterministic diversity points advance; the V1 paper anchor is retained.

### B. Architecture qualification

The twelve advancing architectures run on all five S1 replicates with ten members and
400 warmup plus 400 stored draws. Four architectures advance, including the V1 baseline.

### C. Margin and shrinkage calibration

Each of the four architectures receives nine prespecified settings. KDE bandwidth
multipliers span 0.5--2. The Weibull prior settings span shape 0.3--2 and scale 0.25--25,
including the V1 default. Three separated S1 replicates, six members, and 300 plus 300
lambda iterations are used. Eight configurations advance, retaining the baseline default
and the best setting from each architecture.

### D. Full qualification and freeze

Eight configurations run on all five S1 replicates with fifteen members, 800 warmup,
800 stored draws, and 40 paths per member and origin. The mean-score minimum is frozen when
it improves on the V1 baseline. Matched replicate wins label the evidence as supported or
descriptive; they do not silently reverse the declared mean-score rule.

## Gates and interpretation

Every advancing cell must be complete, finite, provenance-compatible, and noncrossing.
Scalar lambda diagnostics are review evidence rather than a rigid rejection gate unless
they accompany unstable score or quantile functionals. Failures are closed and visible.
The final freeze records exact controls, hashes, source receipts, budgets, and an explicit
requirement for fresh protected confirmation.

RNNC remains an independent R reconstruction, not a verified port of the authors' final
MATLAB implementation. A stronger tuned RNNC is a fairer benchmark, but no result from this
lane establishes equivalence, article superiority, or authority replacement.

## Runtime and integration boundaries

The controller uses at most five distinct physical Muscat cores and leaves at least five
physical cores outside the launch after active-work accounting. It uses pinned R 4.6.0,
one numerical thread per worker, an ignored runtime, atomic artifacts, frozen plans, and
hash receipts. It does not modify V1, other active campaigns, article files, `main`, or
Overleaf. Only the eventual complete and audited final comparison should be integrated.
