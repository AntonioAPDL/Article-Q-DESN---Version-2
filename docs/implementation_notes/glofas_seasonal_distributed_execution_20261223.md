# GloFAS seasonal experiments: Muscat and Jerez execution addendum

This changes execution only. The [input ablation](glofas_seasonal_input_ablation_20261223.md)
and [readout companion](glofas_seasonal_readout_companion_20261223.md) remain the
statistical plans. Keep the old no-calendar results as controls, not as queued
refits. No geometry sweep, new challenger, protected-window access, Part 3 or 4
fit, cleanup or promotion. The 36 finished hydrology controls are retained.

## Why this allocation

Muscat has 32 physical cores and other campaigns. Its high load earlier
coincided with observed reference job durations of 13 to 17 minutes, slower
than the planning estimate. Jerez has the same CPU generation and 32 physical
cores, and repeated samples during the audit were near 90% idle before other
work changed. The pinned R 4.6.0 runtime, checked package versions and BLAS/
LAPACK bytes match. The default Jerez R is 4.5.3 and is not used. Hummingbird
has Slurm headroom, but an idle scheduler slot is not an allocation. The small
remaining workload does not justify staging and qualifying a third runtime.

Use one thread per distinct physical core. Keep the 8 Muscat input slots and
3 companion slots, and initially use 12 input and 3 companion slots on Jerez.
Avoid affinities of other pinned workers; retain margin for their workloads.
Fixed per-worker assignments favor long reference jobs without giving Jerez
only the cheap discrepancy tail. CPU capacity never authorizes extra fits.
Use the live native timings to update ETA; do not promise multi-day execution
when decision gates can stop the work today.

## Handoff and reproducibility

1. Install both unchanged Git revisions on Jerez in detached worktrees at
   the same path, without switching any active checkout. Verify clean trees,
   the pinned R version and exact BLAS/LAPACK hashes. Transfer only deduplicated,
   hashed model packets from the frozen plans. Neither scoring packets nor
   protected outputs are sent; the file bundle is tens of MB, not GB.
2. Run one already-completed discrepancy annual job as a transport/precision
   witness on Jerez. Check dates, dimensions, fixed prior value, iteration and
   certificate parity and absolute forecast mean/SD differences <= 1e-7.
   This extra job is not evidence for scientific selection. If it fails,
   keep both Muscat controllers unchanged.
3. After parity, target only the original Python dispatcher PID for each lane.
   Its interrupt exits the submission loop, while the executor waits for
   admitted workers (including their scoring) to complete. Do not send
   Ctrl-C to the terminal/process group and do not kill R. Wait for the
   original runtime lock, verify no running/failed markers, and record
   preserved completions before relaunch. The unit test exercises this
   exact controller-only signal/executor behavior. If a drain is too slow
   or inconsistent, stop the handoff rather than force-killing jobs.
4. One Muscat coordinator per root holds the original runtime lock and
   produces explicit, non-overlapping host/CPU assignments per stage.
   Reuse hash-verified done jobs; route any fit-only receipt to local scoring.
   Jerez runs the exact worker via a managed SSH command and a per-cell lock,
   seals the input and fit/forecast/trace files, and returns those compact
   files. Muscat verifies the receipt, scores from the original sealed packet
   and groups the full panel with the original functions. The confirmation
   decision remains in Muscat; only eligible variants get dispatched.
5. Detached tmux on Muscat owns the two handoff supervisors and their SSH
   workers. On a fault, stop admission, drain admitted work, inspect both
   ends, and resume explicitly. No promise of reboot survival: completed
   artifacts are the restart point. Never reassign an unresolved remote
   failure to Muscat until Jerez's receipt and lock have been checked.
   Use fresh `run` only after a previous controller has released its lock;
   `handoff` is only for the original live controller, not ordinary resume.
   Pace incoming SSH and rsync connections, with bounded recovery for
   clear pre-authentication refusals and transient file transfers. Never
   automatically replay an ambiguous fit disconnect. Preserve the first
   assignment and failure receipt; resume under a new assignment only
   after the original workers drain and both sides are reconciled.

## Monitoring

`455_dispatch_glofas_seasonal_jerez.py` has `stage`, `parity`, `handoff`
and `run` actions. Pass the original `--runtime` and pinned `--worktree`,
one shared `--evidence` parity JSON and a lane-specific `--workspace` for
drain/assignment receipts. `--muscat` and `--jerez` are disjoint lists
across lanes on the respective host. Keep launch logs under the ignored
dispatch runtime. Existing `454_...py status` still reads live counts from
each original root. Within jobs, `fit_origin.json` distinguishes imported
fits, and `done.json` authenticates local scores.

Preserve the parent plans and all score, convergence and assignment evidence.
If transfer and coordination do not buy useful time for a future short tail,
run it on one qualified host. A winning development arm is only eligibility
to investigate, not a new authority.
