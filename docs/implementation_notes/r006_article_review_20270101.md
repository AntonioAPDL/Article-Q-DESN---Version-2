# R006 simulation revision | coordinator review

Base: ce54c280153723f97a2ad46dce33cedefbd8a505. The owner accepted the
descriptive scope and revision on 2027-01-01. This is a proposed manuscript
change, not an independent review signature, deployment or submission.

The frozen reporting branch work/r006-reporting-rc-20261230 at
0cdb9b8f15f8e0e54af12d895404897647a03517 is separate. In a clean checkout
of that exact commit run bash docs/reproducibility/r006/build.sh. Compare
the six single, expected and realized TeX tables at 500 and 1300 to
tables/r006_* with the prefix removed. The results table counts issued
entries, lower losses versus the fixed empirical reference and lower
joint expected loss among matched pairs. The design and exclusion tables
summarize the reviewed fixed training records and mask. Restricted inputs
and working PDFs are intentionally absent. Preserve historical artifacts
as archives, not corrected evidence.

Review 168 standalone and 97 issued multiquantile entries, 31 holds,
41 matched pairs and 23 unavailable comparisons. Do not claim dynamic
competitiveness, raw noncrossing, calibration, or historical superiority.
Direct oracle rechecks covered 90 of 990 targets per issued MQ entry.

Before integration, obtain the independent scientific, eligibility,
figure and editorial dispositions and resolve consequential exceptions.
Review the reporting branch separately; do not implicitly promote its
experimental tools. Follow AGENTS.md and CONTRIBUTING.md from fresh
origin/main. Recheck the manifest-only builds with pdflatex, bibtex and
repeat pdflatex to stable references. Preserve the streamflow and price
sections, application overrides and notices. The existing PriceFM abstract
placeholder is outside this revision. Pending GloFAS restrictions apply.
Do not publish an Overleaf snapshot from this branch.
