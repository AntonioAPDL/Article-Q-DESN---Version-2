# Asymmetric-tail local-expansion endpoint correction

## Finding

The first prelaunch sentinel intentionally exercised the proposed alpha=1
endpoint. Worker 1 completed its artifact transaction and manifest but was
classified as contract-disqualified with the exact reason:

    Invalid reservoir alpha.

The frozen reservoir implementation requires one leakage value per layer and
enforces 0 < alpha < 1 in application/R/latent_path_design.R. The sentinel
loaded zero protected rows, used scientific commit
4fae1006d8b67622c61853e05d085e8fb32e0165, and failed before any production
campaign was launched.

## Correction

The scientific model support remains unchanged. The local search now extends
the former 0.9995 boundary to the strict-subunit grid points 0.99975 and
0.9999. Candidate generation guarantees alpha=0.9999 proposals for every
source anchor and explicitly rejects any alpha greater than or equal to one.

The invalid prelaunch freeze and sentinel are retained in ignored runtime under
orchestration/asymmetric_tail_local1_invalid_alpha1_preflight. Their plan,
freeze artifacts, worker output, hashes, and rejection reason are preserved.
They are not eligible for reuse by the corrected plan.

## Consequence

No completed R1A or R1B output changed, no protected data were opened, and no
scientific score was selected from the rejected sentinel. A corrected control
commit, regenerated source manifest, fresh local plan hash, full preflight, and
new strict-subunit sentinel are required before production launch.
