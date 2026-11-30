#!/usr/bin/env bash
set -euo pipefail

ROOT=${ROOT:-application/cache/joint_qdesn_persistent_tail_operator_aligned_selection_v1_20261129}
STAGE=${STAGE:?Set STAGE to architecture_context, architecture_score, prior_score, final_vb, final_mcmc, or final_score}
CPU_LIST=${CPU_LIST:?Set CPU_LIST to a comma-separated list of distinct physical CPUs}
R_BIN=${R_BIN:-/data/jaguir26/local/opt/R/4.6.0/bin/Rscript}
WORKER_SCRIPT=application/scripts/run_joint_qdesn_persistent_tail_operator_aligned_selection_v1_worker.R

case "$STAGE" in
  architecture_context) PLAN=architecture_context_plan.csv ;;
  architecture_score) PLAN=architecture_score_plan.csv ;;
  prior_score) PLAN=prior_score_plan.csv ;;
  final_vb) PLAN=final/vb_plan.csv ;;
  final_mcmc) PLAN=final/mcmc_plan.csv ;;
  final_score) PLAN=final/score_plan.csv ;;
  *) echo "Unsupported stage: $STAGE" >&2; exit 2 ;;
esac

IFS=',' read -r -a CPUS <<< "$CPU_LIST"
if [[ ${#CPUS[@]} -lt 1 ]]; then
  echo "CPU_LIST is empty" >&2
  exit 2
fi

declare -A PHYSICAL=()
for cpu in "${CPUS[@]}"; do
  [[ $cpu =~ ^[0-9]+$ ]] || { echo "Invalid CPU: $cpu" >&2; exit 2; }
  topology=/sys/devices/system/cpu/cpu${cpu}/topology
  [[ -r "$topology/core_id" && -r "$topology/physical_package_id" ]] || {
    echo "CPU $cpu has no readable topology" >&2; exit 2;
  }
  key="$(<"$topology/physical_package_id"):$(<"$topology/core_id")"
  [[ -z ${PHYSICAL[$key]+x} ]] || {
    echo "CPU_LIST contains sibling threads for physical core $key" >&2; exit 2;
  }
  PHYSICAL[$key]=$cpu
done

PLAN_PATH="$ROOT/$PLAN"
[[ -f "$PLAN_PATH" && -f "$PLAN_PATH.sha256" ]] || {
  echo "Frozen plan or hash is absent: $PLAN_PATH" >&2; exit 2;
}
observed=$(sha256sum "$PLAN_PATH" | awk '{print $1}')
expected=$(tr -d '[:space:]' < "$PLAN_PATH.sha256")
[[ "$observed" == "$expected" ]] || { echo "Frozen plan hash failed" >&2; exit 2; }

mkdir -p "$ROOT/orchestration/$STAGE"
mapfile -t IDS < <("$R_BIN" -e \
  'x<-read.csv(commandArgs(TRUE)[1],check.names=FALSE);cat(x$worker_id,sep="\n")' \
  "$PLAN_PATH")

CPU_LOCK_DIR="$ROOT/orchestration/$STAGE/cpu_locks"
mkdir -p "$CPU_LOCK_DIR"

run_one() {
  local id=$1 cpu lock lock_fd log status
  local -a available_cpus
  IFS=',' read -r -a available_cpus <<< "$CPU_LIST"
  log=$(printf '%s/orchestration/%s/worker_%05d.log' "$ROOT" "$STAGE" "$id")

  while true; do
    for cpu in "${available_cpus[@]}"; do
      lock="$CPU_LOCK_DIR/cpu_${cpu}.lock"
      exec {lock_fd}>"$lock"
      if flock -n "$lock_fd"; then
        status=0
        taskset -c "$cpu" nice -n 10 "$R_BIN" "$WORKER_SCRIPT" \
          --root="$ROOT" --stage="$STAGE" --worker_id="$id" >"$log" 2>&1 || status=$?
        flock -u "$lock_fd"
        eval "exec ${lock_fd}>&-"
        return "$status"
      fi
      eval "exec ${lock_fd}>&-"
    done
    sleep 0.2
  done
}
export -f run_one
export ROOT STAGE R_BIN WORKER_SCRIPT CPU_LIST CPU_LOCK_DIR

printf '%s\n' "${IDS[@]}" | \
  xargs -r -P "${#CPUS[@]}" -n 1 bash -c 'run_one "$0"'

"$R_BIN" application/scripts/check_joint_qdesn_persistent_tail_operator_aligned_selection_v1.R \
  --root="$ROOT"
