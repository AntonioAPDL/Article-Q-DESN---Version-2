# JOINT student-t R2 closeout dispatch repair

## Diagnosis

All 1,416 frozen R2 workers and all three full-origin oracle workers completed
without failure. The original closeout stopped before writing aggregate or
selection artifacts because the copied R2 finalizer called
`app_joint_aoa_r1b_apply_screen_rules`. Student-t R1B already implements the
intended, case-specific rule as `app_joint_stt_r1b_apply_screen_rules`; no
scientific rule, score, worker, or model fit was missing.

## Repair contract

This additive lane dispatches the closeout to the already tracked Student-t
rule. It verifies every worker manifest and finite terminal summary, requires
the exact original worker control HEAD, branch, module hash, and plan hash, and
reuses zero incompatible artifacts. It does not run a worker, load protected
evaluation rows, change scores, alter the oracle, rescreen architectures, or
modify the frozen R2 source module.

The corrected closeout records both identities: the original worker-producing
control and this repair control. It adds explicit repair fields to the decision
and provenance, writes `r2_closeout_repair_receipt.csv`, and rebuilds and
verifies `r2_final_manifest.csv`. The downstream R3 lane may be frozen only
from those corrected, verified artifacts.

## Verification and execution

Before execution, the lane must pass R parsing, the focused production
preflight, exact additive source guard, predecessor R2 regression, and
`git diff --check`. The repair branch must then be committed, pushed, clean,
and synchronized. Execution uses pinned R 4.6.0 from the immutable scientific
worktree and requires `JOINT_AOA_REPAIR_HEAD` to equal the committed repair
HEAD. A successful run must report 1,416 completed workers, zero failed or
contract-disqualified workers, zero reruns, no protected rows, a frozen
576-worker R3 plan, and a fully verified rebuilt manifest.

This is a closeout correction only. It does not authorize R3 execution, RHS,
quantile VB, MCMC, article integration, or Overleaf publication.
