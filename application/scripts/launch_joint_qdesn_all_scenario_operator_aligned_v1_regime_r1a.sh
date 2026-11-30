#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 CAMPAIGN_ROOT" >&2
  exit 2
fi

ROOT=$1
SCENARIO_ROOT="$ROOT/scenarios/regime_shift"
CPU_LIST=${CPU_LIST:-}
R_BIN=${R_BIN:-/data/jaguir26/local/opt/R/4.6.0/bin/Rscript}
REPO_ROOT=$(git rev-parse --show-toplevel)
cd "$REPO_ROOT"

[[ $(hostname -f) == muscat.be.ucsc.edu ]] || {
  echo "The regime-shift R1A launch is authorized only on muscat.be.ucsc.edu." >&2
  exit 2
}
[[ -x $R_BIN ]] || { echo "Pinned R is unavailable: $R_BIN" >&2; exit 2; }
"$R_BIN" --version 2>&1 | head -1 | grep -q 'version 4.6.0' || {
  echo "The regime-shift R1A launch requires R 4.6.0." >&2
  exit 2
}
[[ -n $CPU_LIST ]] || { echo "CPU_LIST must name reviewed physical-core CPU IDs." >&2; exit 2; }
IFS=',' read -r -a CPUS <<< "$CPU_LIST"
(( ${#CPUS[@]} >= 1 && ${#CPUS[@]} <= 15 )) || {
  echo "The launch requires 1-15 reviewed physical-core CPU IDs." >&2
  exit 2
}
[[ $(printf '%s\n' "${CPUS[@]}" | sort -u | wc -l) -eq ${#CPUS[@]} ]] || {
  echo "CPU_LIST contains duplicates." >&2
  exit 2
}

declare -A PHYSICAL=()
for cpu in "${CPUS[@]}"; do
  [[ $cpu =~ ^[0-9]+$ ]] || { echo "Invalid CPU ID: $cpu" >&2; exit 2; }
  topology=$(lscpu -p=CPU,CORE,SOCKET,ONLINE | awk -F, -v cpu="$cpu" \
    '$1==cpu && $4=="Y" {print $2 ":" $3}')
  [[ -n $topology ]] || { echo "Cannot inspect CPU $cpu." >&2; exit 2; }
  [[ -z ${PHYSICAL[$topology]:-} ]] || {
    echo "CPU $cpu shares a physical core with CPU ${PHYSICAL[$topology]}." >&2
    exit 2
  }
  PHYSICAL[$topology]=$cpu
  if ps -eo psr=,pcpu=,comm= | awk -v cpu="$cpu" \
      '$1==cpu && $2+0>=20 && $3 ~ /^(R|Rscript|python|python3)$/ {found=1} END {exit !found}'; then
    echo "CPU $cpu is already occupied by a compute process." >&2
    exit 2
  fi
done

[[ -z $(git status --porcelain) ]] || { echo "Execution worktree must be clean." >&2; exit 2; }
branch=$(git branch --show-current)
upstream=$(git rev-parse --abbrev-ref '@{upstream}' 2>/dev/null || true)
[[ -n $branch && -n $upstream ]] || { echo "Execution branch must track an upstream." >&2; exit 2; }
[[ $(git rev-list --left-right --count "$upstream...HEAD") == $'0\t0' ]] || {
  echo "Execution branch is not synchronized with upstream." >&2
  exit 2
}

free_gib=$(df -BG --output=avail /data | tail -1 | tr -dc '0-9')
available_gib=$(awk '/MemAvailable/ {printf "%d", $2/1024/1024}' /proc/meminfo)
(( free_gib >= 80 )) || { echo "/data free space is below 80 GiB." >&2; exit 2; }
(( available_gib >= 128 )) || { echo "Available memory is below 128 GiB." >&2; exit 2; }
[[ -f $SCENARIO_ROOT/r1a_worker_plan.csv ]] || { echo "Frozen R1A plan is absent." >&2; exit 2; }

lock="$SCENARIO_ROOT/.regime_r1a_launch_lock"
mkdir "$lock" 2>/dev/null || { echo "Regime-shift launch lock exists." >&2; exit 2; }
trap 'rmdir "$lock" 2>/dev/null || true' EXIT

"$R_BIN" application/scripts/prepare_joint_qdesn_all_scenario_operator_aligned_v1_regime_execution.R \
  "$ROOT"

orchestration="$SCENARIO_ROOT/orchestration/regime_r1a"
mkdir -p "$orchestration"
printf 'recorded_at_utc,stage,cpu_list,physical_workers,reserved_free_physical_cores,data_free_gib,memory_available_gib,git_head,branch,upstream\n' \
  > "$SCENARIO_ROOT/regime_r1a_capacity_receipt.csv"
printf '%s,regime_r1a,"%s",%d,4,%d,%d,%s,%s,%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  "$CPU_LIST" "${#CPUS[@]}" "$free_gib" "$available_gib" "$(git rev-parse HEAD)" \
  "$branch" "$upstream" >> "$SCENARIO_ROOT/regime_r1a_capacity_receipt.csv"

run_stage() {
  local stage=$1
  local worker_script=application/scripts/run_joint_qdesn_all_scenario_operator_aligned_v1_ridge.R
  if [[ $stage == oracle ]]; then
    worker_script=application/scripts/run_joint_qdesn_all_scenario_operator_aligned_v1_oracle.R
  fi
  local marker="$orchestration/${stage}_WORKER_FAILURE"
  rm -f "$marker"
  mapfile -t IDS < <("$R_BIN" -e '
    source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
    args <- commandArgs(TRUE); root <- app_joint_aoa_scenario_root(args[[1]])
    stage <- args[[2]]; spec <- app_joint_aoa_stage_spec(stage)
    app_joint_aoa_verify_plan(root, stage)
    plan <- app_read_csv(file.path(root, spec[["plan"]]))
    ids <- plan[[spec[["id"]]]]
    dirs <- vapply(ids, function(id) app_joint_aoa_worker_dir(root, stage, id), character(1))
    expected_head <- app_joint_shared_git_state()$head[[1L]]
    expected_plan <- readLines(file.path(root, paste0(stage, "_plan.sha256")),
      warn = FALSE)[[1L]]
    reusable <- vapply(dirs, app_joint_aoa_worker_reusable, logical(1),
      expected_head = expected_head, expected_plan = expected_plan)
    pending <- ids[!reusable]
    if (length(pending)) cat(pending, sep="\n")
  ' "$ROOT" "$stage")
  if (( ${#IDS[@]} == 0 )); then
    return 0
  fi
  local fifo="$orchestration/${stage}_cpu_fifo"
  rm -f "$fifo"; mkfifo "$fifo"; exec 9<>"$fifo"; rm -f "$fifo"
  for cpu in "${CPUS[@]}"; do printf '%s\n' "$cpu" >&9; done
  for worker_id in "${IDS[@]}"; do
    IFS= read -r cpu <&9
    {
      log="$orchestration/${stage}_worker_$(printf '%05d' "$worker_id").log"
      if ! taskset -c "$cpu" nice -n 10 env OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 \
        MKL_NUM_THREADS=1 BLIS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 \
        "$R_BIN" "$worker_script" \
        "$ROOT" "$stage" "$worker_id" >"$log" 2>&1; then
        touch "$marker"
      fi
      printf '%s\n' "$cpu" >&9
    } &
  done
  wait
  exec 9>&-
  [[ ! -f $marker ]] || return 1
}

status=0
run_stage oracle || status=1
if (( status == 0 )); then
  "$R_BIN" application/scripts/finalize_joint_qdesn_all_scenario_operator_aligned_v1_oracles.R \
    "$ROOT" >"$orchestration/oracle_finalizer.log" 2>&1 || status=1
fi
if (( status == 0 )); then
  run_stage r1a_baseline || status=1
fi
if (( status == 0 )); then
  "$R_BIN" application/scripts/finalize_joint_qdesn_all_scenario_operator_aligned_v1_r1a_baseline.R \
    "$ROOT" >"$orchestration/r1a_baseline_finalizer.log" 2>&1 || status=1
fi
if (( status == 0 )); then
  run_stage r1a || status=1
fi
if (( status == 0 )); then
  "$R_BIN" application/scripts/finalize_joint_qdesn_all_scenario_operator_aligned_v1_r1a.R \
    "$ROOT" >"$orchestration/r1a_finalizer.log" 2>&1 || status=1
fi

"$R_BIN" application/scripts/status_joint_qdesn_all_scenario_operator_aligned_v1_regime.R \
  "$ROOT" >"$orchestration/final_health.log" 2>&1 || status=1
printf '%s\n' "$status" > "$orchestration/exit_status.txt"
exit "$status"
