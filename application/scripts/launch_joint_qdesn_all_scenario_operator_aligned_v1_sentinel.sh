#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 ROOT" >&2
  exit 2
fi
ROOT=$1
CPU_LIST=${CPU_LIST:-}
R_BIN=${R_BIN:-/data/jaguir26/local/opt/R/4.6.0/bin/Rscript}
REPO_ROOT=$(git rev-parse --show-toplevel)
cd "$REPO_ROOT"

[[ $(hostname -f) == muscat.be.ucsc.edu ]] || {
  echo "The AOA infrastructure sentinel is authorized only on muscat.be.ucsc.edu." >&2
  exit 2
}
[[ -x $R_BIN ]] || { echo "Pinned R is unavailable: $R_BIN" >&2; exit 2; }
"$R_BIN" --version 2>&1 | head -1 | grep -q 'version 4.6.0' || {
  echo "The AOA sentinel requires R 4.6.0." >&2
  exit 2
}
[[ -n $CPU_LIST ]] || { echo "CPU_LIST must name reviewed physical-core CPU IDs." >&2; exit 2; }
IFS=',' read -r -a CPUS <<< "$CPU_LIST"
(( ${#CPUS[@]} >= 1 && ${#CPUS[@]} <= 15 )) || {
  echo "The sentinel requires 1-15 reviewed physical-core CPU IDs." >&2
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
done

[[ -f $ROOT/sentinel_worker_plan.csv ]] || { echo "Sentinel plan is absent." >&2; exit 2; }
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

lock="$ROOT/.sentinel_launch_lock"
mkdir "$lock" 2>/dev/null || { echo "Sentinel launch lock exists." >&2; exit 2; }
trap 'rmdir "$lock" 2>/dev/null || true' EXIT
mkdir -p "$ROOT/orchestration/sentinel"
printf 'recorded_at_utc,stage,cpu_list,physical_workers,data_free_gib,memory_available_gib,git_head,branch,upstream\n' \
  > "$ROOT/sentinel_capacity_receipt.csv"
printf '%s,sentinel,"%s",%d,%d,%d,%s,%s,%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  "$CPU_LIST" "${#CPUS[@]}" "$free_gib" "$available_gib" "$(git rev-parse HEAD)" \
  "$branch" "$upstream" >> "$ROOT/sentinel_capacity_receipt.csv"

mapfile -t IDS < <("$R_BIN" -e 'x <- read.csv(commandArgs(TRUE)[1], check.names=FALSE); cat(x$sentinel_worker_id, sep="\n")' \
  "$ROOT/sentinel_worker_plan.csv")
fifo="$ROOT/orchestration/sentinel/cpu_fifo"
rm -f "$fifo"; mkfifo "$fifo"; exec 9<>"$fifo"; rm -f "$fifo"
for cpu in "${CPUS[@]}"; do printf '%s\n' "$cpu" >&9; done
status=0
for worker_id in "${IDS[@]}"; do
  IFS= read -r cpu <&9
  {
    log="$ROOT/orchestration/sentinel/worker_$(printf '%05d' "$worker_id").log"
    if ! taskset -c "$cpu" nice -n 10 env OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 \
      MKL_NUM_THREADS=1 BLIS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 \
      "$R_BIN" application/scripts/run_joint_qdesn_all_scenario_operator_aligned_v1_sentinel.R \
      "$ROOT" "$worker_id" >"$log" 2>&1; then
      touch "$ROOT/orchestration/sentinel/WORKER_FAILURE"
    fi
    printf '%s\n' "$cpu" >&9
  } &
done
wait || status=$?
exec 9>&-
[[ ! -f $ROOT/orchestration/sentinel/WORKER_FAILURE ]] || status=1
"$R_BIN" application/scripts/check_joint_qdesn_all_scenario_operator_aligned_v1.R "$ROOT" || status=1
printf '%s\n' "$status" > "$ROOT/orchestration/sentinel/exit_status.txt"
exit "$status"
