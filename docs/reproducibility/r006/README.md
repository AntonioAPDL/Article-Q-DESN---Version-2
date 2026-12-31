# R006 | December 2026 simulation review candidate

Start with [the coordinator handoff](COORDINATOR_HANDOFF.md) for scope,
replacement text, remaining checks and the publication boundary.

Not the article of record. This directory reproduces the corrected raw
forecast tables from compact summaries, **not** fits, selection, path
generation or original scoring. No raw data, chain arrays, protected
outcomes, cluster commands or test permissions are included.

Run from the repository root:

    bash docs/reproducibility/r006/build.sh

Requires Bash, GNU sha256sum, Python 3.11 (stdlib), pdflatex with geometry
and booktabs (tested with TeX Live 2018). A new temporary directory contains
supplement.pdf, six TeX tables, standalone.csv, mq.csv, paired.csv and
holds.csv. Check the printed path. Input and output manifests lock the
summaries and tables, not PDF timestamps. Use a checkout of this commit:
the historical article CSV is deliberately pinned to the Version 2 main
snapshot ce54c280153723f97a2ad46dce33cedefbd8a505.

## Evidence trail

- V151 ledger projection: 296 unit/method keys. Forecast seeds (not fitting
  seeds), SHA-256 parent identities in chain order, V137 standalone pair
  or V139 MQ issuance ID, realized loss and fixed empirical reference.
  Expected loss is only available for standalone Normal and issued MQ;
  baseline is the MQ expected reference. Held rows have no scores.
  V121 mq_designs records historical and corrected designs and priors.
- V152 presentation: standalone tables are realized check loss on issued
  response quantiles. MQ expected and realized tables score pooled
  predictive CDF inversion. Both use origins 9000:9960 by 30, leads 1:30,
  targets 9001:9990. Training ends at 9000. Prefix columns are overlapping
  historical differences, not extra replications. No test-based selection.
  MCMC posterior means in the old score summary reproduce eight historical
  numerical rankings; they are not the new point-action scores.
- V153 diagnostics: diagnostics and triggers describe four held TT1300
  MCMC routes. For parameters, review if rank R-hat >1.05, minimum ESS
  <100 or mean MCSE/SD >.10; for fitted quantities >1.01, <400 or >.05.
  Axis existence itself triggered separate review. Regions are midpoint
  transitions, not region probabilities. Local records chain mean range,
  maximum half drift and maximum leave-one-chain-out change in SD units.
  V151 spans are fitted training q95-q05 ratios to oracle, not coverage.
- V154 dynamic_map maps initial training receipt sets. training_match
  documents the 84 VB file checks against the original V84 receipts
  (42 histories, two models each). The dynamic training packet digest is
  7ae70fe90fb9e1903e5ae365782f082d0424c0934fe10b58e070a046319e764d.
  For each family, level and N, dynamic y was compared to static y times
  training SD plus training mean, after checking dates and scaling.
  Maximum absolute discrepancy 1.43e-14 or less. V153 previously verified
  the 126 DQLM MCMC chain files. This does not verify subsequent prefixes.
  V73 reference_parity records RNNC action maps, not winner validation.

To audit upstream results request the R006 V119/V121 training inputs,
V137/V139 parents and issuance receipts and V141b score bundles from the
study custodian using the unit IDs and hashes. Access is separate; no
public raw retrieval or complete portable fitting environment is claimed.
See [article review](ARTICLE_REVIEW.md) for the editorial decision.
See [dynamic comparator readiness](DYNAMIC.md) for the separate training
audit, synthetic forecast tests and unissued prefix workload.
