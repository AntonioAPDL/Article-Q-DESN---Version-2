#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 CAMPAIGN_ROOT FROZEN_SCIENTIFIC_WORKTREE" >&2
  exit 2
fi

ROOT=$1
SCIENTIFIC_WORKTREE=$2
CPU_LIST=${CPU_LIST:-}
R_BIN=${R_BIN:-/data/jaguir26/local/opt/R/4.6.0/bin/Rscript}
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
CONTROL_ROOT=$(git -C "$SCRIPT_DIR/../.." rev-parse --show-toplevel)
CONTROL_CONFIG="$CONTROL_ROOT/application/config/joint_qdesn_gaussian_mixture_r1b_v1_execution.csv"
CONTROL_HEAD=$(git -C "$CONTROL_ROOT" rev-parse HEAD)
CONTROL_BRANCH=$(git -C "$CONTROL_ROOT" branch --show-current)

value() {
  awk -F, -v name="$1" 'NR > 1 && $2 == name {print $3}' "$CONTROL_CONFIG"
}

REQUIRED_HEAD=$(value required_scientific_head)
REQUIRED_BRANCH=$(value required_scientific_branch)
REQUIRED_CONTROL_BRANCH=$(value required_control_branch)
MAX_WORKERS=$(value maximum_physical_workers)
MIN_RESERVED=$(value minimum_reserved_physical_cores)
MIN_DATA=$(value minimum_data_free_gib)
MIN_MEMORY=$(value minimum_available_memory_gib)
PINNED_R=$(value pinned_r_version)

[[ $(hostname -f) == muscat.be.ucsc.edu ]] || {
  echo "Gaussian-mixture R1B is authorized only on muscat.be.ucsc.edu." >&2
  exit 2
}
[[ -x $R_BIN ]] || { echo "Pinned R is unavailable: $R_BIN" >&2; exit 2; }
"$R_BIN" --version 2>&1 | head -1 | grep -q "version $PINNED_R" || {
  echo "Gaussian-mixture R1B requires R $PINNED_R." >&2
  exit 2
}
[[ -n $CPU_LIST ]] || { echo "CPU_LIST is required." >&2; exit 2; }
IFS=',' read -r -a CPUS <<< "$CPU_LIST"
(( ${#CPUS[@]} >= 1 && ${#CPUS[@]} <= MAX_WORKERS )) || {
  echo "Gaussian-mixture R1B requires 1-$MAX_WORKERS reviewed physical CPU IDs." >&2
  exit 2
}
[[ $(printf '%s\n' "${CPUS[@]}" | sort -u | wc -l) -eq ${#CPUS[@]} ]] || {
  echo "CPU_LIST contains duplicates." >&2
  exit 2
}

declare -A PHYSICAL=()
assert_cpu_free() {
  local cpu=$1
  local topology siblings
  topology=$(lscpu -p=CPU,CORE,SOCKET,ONLINE | awk -F, -v cpu="$cpu" \
    '$1==cpu && $4=="Y" {print $2 ":" $3}')
  siblings=$(lscpu -p=CPU,CORE,SOCKET,ONLINE | awk -F, -v topology="$topology" \
    '$4=="Y" && ($2 ":" $3)==topology {print $1}' | paste -sd, -)
  if ps -eo psr=,pcpu=,comm= | awk -v siblings="$siblings" '
      BEGIN {n=split(siblings, ids, ","); for (i=1; i<=n; i++) selected[ids[i]]=1}
      selected[$1] && $2+0>=20 && $3 ~ /^(R|Rscript|python|python3)$/ {found=1}
      END {exit !found}'; then
    echo "Physical core for CPU $cpu (logical CPUs $siblings) is occupied." >&2
    exit 2
  fi
}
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
  assert_cpu_free "$cpu"
done

[[ -z $(git -C "$CONTROL_ROOT" status --porcelain) ]] || {
  echo "Control worktree must be clean." >&2; exit 2;
}
CONTROL_UPSTREAM=$(git -C "$CONTROL_ROOT" rev-parse --abbrev-ref '@{upstream}' 2>/dev/null || true)
[[ -n $CONTROL_BRANCH && -n $CONTROL_UPSTREAM ]] || {
  echo "Control branch must track an upstream." >&2; exit 2;
}
[[ $CONTROL_BRANCH == "$REQUIRED_CONTROL_BRANCH" ]] || {
  echo "Unexpected control branch: $CONTROL_BRANCH" >&2; exit 2;
}
[[ $(git -C "$CONTROL_ROOT" rev-list --left-right --count "$CONTROL_UPSTREAM...HEAD") == $'0\t0' ]] || {
  echo "Control branch is not synchronized with upstream." >&2; exit 2;
}

SCIENTIFIC_WORKTREE=$(realpath "$SCIENTIFIC_WORKTREE")
[[ $(git -C "$SCIENTIFIC_WORKTREE" rev-parse HEAD) == "$REQUIRED_HEAD" ]] || {
  echo "Scientific worktree is not at the frozen R1A source commit." >&2; exit 2;
}
[[ $(git -C "$SCIENTIFIC_WORKTREE" branch --show-current) == "$REQUIRED_BRANCH" ]] || {
  echo "Scientific worktree branch is not the frozen R1A branch." >&2; exit 2;
}
[[ -z $(git -C "$SCIENTIFIC_WORKTREE" status --porcelain) ]] || {
  echo "Scientific worktree must be clean." >&2; exit 2;
}
SCIENTIFIC_UPSTREAM=$(git -C "$SCIENTIFIC_WORKTREE" rev-parse --abbrev-ref '@{upstream}' 2>/dev/null || true)
[[ -n $SCIENTIFIC_UPSTREAM &&
   $(git -C "$SCIENTIFIC_WORKTREE" rev-list --left-right --count "$SCIENTIFIC_UPSTREAM...HEAD") == $'0\t0' ]] || {
  echo "Scientific branch is not synchronized with upstream." >&2; exit 2;
}

if [[ $ROOT = /* ]]; then
  ROOT=$(realpath "$ROOT")
else
  ROOT=$(realpath "$SCIENTIFIC_WORKTREE/$ROOT")
fi
case "$ROOT/" in
  "$SCIENTIFIC_WORKTREE/"*) ;;
  *) echo "Campaign root must live inside the frozen scientific worktree." >&2; exit 2 ;;
esac
SCENARIO_ROOT="$ROOT/scenarios/gaussian_mixture_bridge"
[[ -f $SCENARIO_ROOT/r1b_worker_plan.csv ]] || { echo "Frozen R1B plan is absent." >&2; exit 2; }
free_gib=$(df -BG --output=avail /data | tail -1 | tr -dc '0-9')
available_gib=$(awk '/MemAvailable/ {printf "%d", $2/1024/1024}' /proc/meminfo)
(( free_gib >= MIN_DATA )) || { echo "/data free space is below $MIN_DATA GiB." >&2; exit 2; }
(( available_gib >= MIN_MEMORY )) || { echo "Available memory is below $MIN_MEMORY GiB." >&2; exit 2; }

physical_total=$(lscpu -p=CORE,SOCKET,ONLINE | awk -F, '$3=="Y" {seen[$1 ":" $2]=1} END {print length(seen)}')
selected_physical=$(printf '%s\n' "${!PHYSICAL[@]}" | sed '/^$/d' | sort -u)
busy_physical=$(ps -eo psr=,pcpu=,comm= | awk '$2+0>=20 && $3 ~ /^(R|Rscript|python|python3)$/ {print $1}' | \
  sort -u | while read -r cpu; do lscpu -p=CPU,CORE,SOCKET,ONLINE | awk -F, -v cpu="$cpu" \
    '$1==cpu && $4=="Y" {print $2 ":" $3}'; done)
occupied_or_selected=$(printf '%s\n%s\n' "$busy_physical" "$selected_physical" | \
  sed '/^$/d' | sort -u | wc -l)
reserved=$((physical_total - occupied_or_selected))
(( reserved >= MIN_RESERVED )) || {
  echo "Launch would leave only $reserved free physical cores; $MIN_RESERVED are required." >&2
  exit 2
}

lock="$SCENARIO_ROOT/.gaussian_mixture_r1b_launch_lock"
mkdir "$lock" 2>/dev/null || {
  echo "Gaussian-mixture R1B launch lock exists." >&2; exit 2;
}
trap 'rmdir "$lock" 2>/dev/null || true' EXIT

(
  cd "$SCIENTIFIC_WORKTREE"
  "$R_BIN" "$CONTROL_ROOT/application/scripts/check_joint_qdesn_gaussian_mixture_r1b_v1.R" \
    "$ROOT" "$CONTROL_ROOT"
)

# Close the short preflight race before any worker is admitted.
for cpu in "${CPUS[@]}"; do assert_cpu_free "$cpu"; done

orchestration="$SCENARIO_ROOT/orchestration/gaussian_mixture_r1b"
mkdir -p "$orchestration"
printf 'recorded_at_utc,stage,cpu_list,physical_workers,reserved_free_physical_cores,data_free_gib,memory_available_gib,scientific_head,scientific_branch,control_head,control_branch,control_upstream\n' \
  > "$SCENARIO_ROOT/gaussian_mixture_r1b_capacity_receipt.csv"
printf '%s,gaussian_mixture_r1b,"%s",%d,%d,%d,%d,%s,%s,%s,%s,%s\n' \
  "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$CPU_LIST" "${#CPUS[@]}" "$reserved" \
  "$free_gib" "$available_gib" "$REQUIRED_HEAD" "$REQUIRED_BRANCH" \
  "$CONTROL_HEAD" "$CONTROL_BRANCH" "$CONTROL_UPSTREAM" \
  >> "$SCENARIO_ROOT/gaussian_mixture_r1b_capacity_receipt.csv"

marker="$orchestration/r1b_WORKER_FAILURE"
rm -f "$marker"
mapfile -t IDS < <(
  cd "$SCIENTIFIC_WORKTREE"
  "$R_BIN" -e '
    source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
    args <- commandArgs(TRUE); root <- app_joint_aoa_scenario_root(
      args[[1]], "gaussian_mixture_bridge")
    stage <- "r1b"; spec <- app_joint_aoa_stage_spec(stage)
    app_joint_aoa_verify_plan(root, stage)
    plan <- app_read_csv(file.path(root, spec[["plan"]]))
    ids <- plan[[spec[["id"]]]]
    dirs <- vapply(ids, function(id) app_joint_aoa_worker_dir(root, stage, id), character(1))
    expected_head <- args[[2]]
    expected_plan <- readLines(file.path(root, "r1b_plan.sha256"), warn = FALSE)[[1L]]
    reusable <- vapply(dirs, app_joint_aoa_worker_reusable, logical(1),
      expected_head = expected_head, expected_plan = expected_plan)
    pending <- ids[!reusable]
    if (length(pending)) cat(pending, sep="\n")
  ' "$ROOT" "$REQUIRED_HEAD"
)

if (( ${#IDS[@]} > 0 )); then
  fifo="$orchestration/r1b_cpu_fifo"
  rm -f "$fifo"; mkfifo "$fifo"; exec 9<>"$fifo"; rm -f "$fifo"
  for cpu in "${CPUS[@]}"; do printf '%s\n' "$cpu" >&9; done
  for worker_id in "${IDS[@]}"; do
    IFS= read -r cpu <&9
    {
      log="$orchestration/r1b_worker_$(printf '%05d' "$worker_id").log"
      if ! cd "$SCIENTIFIC_WORKTREE" || ! taskset -c "$cpu" nice -n 10 \
        env OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 \
        BLIS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 \
        "$R_BIN" application/scripts/run_joint_qdesn_all_scenario_operator_aligned_v1_ridge.R \
        "$SCENARIO_ROOT" r1b "$worker_id" >"$log" 2>&1; then
        touch "$marker"
      fi
      printf '%s\n' "$cpu" >&9
    } &
  done
  wait
  exec 9>&-
fi

status=0
[[ ! -f $marker ]] || status=1
if (( status == 0 )); then
  (
    cd "$SCIENTIFIC_WORKTREE"
    JOINT_AOA_CONTROL_HEAD="$CONTROL_HEAD" JOINT_AOA_CONTROL_BRANCH="$CONTROL_BRANCH" \
      "$R_BIN" "$CONTROL_ROOT/application/scripts/finalize_joint_qdesn_gaussian_mixture_r1b_v1.R" \
      "$ROOT" "$CONTROL_ROOT"
  ) >"$orchestration/r1b_finalizer.log" 2>&1 || status=1
fi
(
  cd "$SCIENTIFIC_WORKTREE"
  "$R_BIN" "$CONTROL_ROOT/application/scripts/status_joint_qdesn_gaussian_mixture_r1b_v1.R" \
    "$ROOT" "$CONTROL_ROOT"
) >"$orchestration/final_health.log" 2>&1 || status=1
printf '%s\n' "$status" > "$orchestration/exit_status.txt"
exit "$status"
