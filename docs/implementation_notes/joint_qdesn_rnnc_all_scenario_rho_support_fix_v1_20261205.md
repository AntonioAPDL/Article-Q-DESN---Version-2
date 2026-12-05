# RNNC all-scenario spectral-radius support correction

## Diagnosis

The first fixed-seed all-scenario RNNC controller prepared the
`persistent_heavy_tail` fixture correctly, then failed closed in the first
broad-screen batch. Twenty-one workers completed and three workers exited with:

`Use spectral_radius in (0,1) for this illustrative pipeline.`

The external RNNC source at frozen commit
`49bef91ab4a3edf58e37e17de02f9f964b5bfa0a` enforces this support before
reservoir construction. The original controller generated eight of 96 broad
candidates with radius at least one: two scenario projections and six
space-filling candidates. This is a control-grid defect, not a fitted-model or
capacity failure.

## Correction

The corrected grid preserves the original candidate counts, fixed scientific
seed, ESN widths, lag sets, leakage, sparsity, scaling, bandwidth, and prior
calibration. It changes only the unsupported radius region:

- scenario projections are capped at 0.99;
- broad space-filling radii span 0.05 through strictly less than 0.99;
- optional high-radius candidates span 0.80 through strictly less than 0.99;
- the upper-boundary indicator is moved to 0.98; and
- grid validation rejects every radius greater than or equal to one.

Focused tests require both broad and optional grids to remain inside the
external source support for all seven scenarios. The failed runtime remains
unchanged as an audit receipt. No completed worker is copied because the
corrected worker-plan identity differs; execution starts in a fresh ignored
runtime.

## Boundaries

This correction does not change the frozen RNNC source, seed policy, data
split, oracle, recursive operators, selection functional, posterior-UQ design,
article authority, or any MQ/K-grid work. It does not add seed replicates or
automatically promote RNNC results.
