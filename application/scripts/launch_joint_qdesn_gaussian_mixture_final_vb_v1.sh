#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 3 ]]; then
  echo "Usage: $0 RUNTIME_ROOT SOURCE_ROOT SCIENTIFIC_WORKTREE" >&2
  exit 2
fi

ROOT=$1
SOURCE_ROOT=$2
SCIENTIFIC_WORKTREE=$(realpath "$3")
CPU_LIST=${CPU_LIST:-}
R_BIN=${R_BIN:-/data/jaguir26/local/opt/R/4.6.0/bin/Rscript}
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
CONTROL_ROOT=$(git -C "$SCRIPT_DIR/../.." rev-parse --show-toplevel)
CONFIG="$CONTROL_ROOT/application/config/joint_qdesn_gaussian_mixture_final_vb_v1_execution.csv"
CONTROL_HEAD=$(git -C "$CONTROL_ROOT" rev-parse HEAD)
CONTROL_BRANCH=$(git -C "$CONTROL_ROOT" branch --show-current)

value() { awk -F, -v name="$1" 'NR > 1 && $2 == name {gsub(/^"|"$/, "", $3); print $3}' "$CONFIG"; }

REQUIRED_HEAD=$(value required_scientific_head)
REQUIRED_BRANCH=$(value required_scientific_branch)
CONTROL_PARENT=$(value required_control_parent_head)
REQUIRED_CONTROL_BRANCH=$(value required_control_branch)
MAX_WORKERS=$(value maximum_physical_workers)
MIN_RESERVED=$(value minimum_reserved_physical_cores)
MIN_DATA=$(value minimum_data_free_gib)
MIN_MEMORY=$(value minimum_available_memory_gib)
PINNED_R=$(value pinned_r_version)

[[ $(hostname -f) == muscat.be.ucsc.edu ]] || {
  echo "Gaussian-mixture final VB is authorized only on muscat.be.ucsc.edu." >&2; exit 2;
}
[[ -x $R_BIN ]] || { echo "Pinned R is unavailable: $R_BIN" >&2; exit 2; }
"$R_BIN" --version 2>&1 | head -1 | grep -q "version $PINNED_R" || {
  echo "Gaussian-mixture final VB requires R $PINNED_R." >&2; exit 2;
}
[[ $MAX_WORKERS == 1 && $CPU_LIST =~ ^[0-9]+$ ]] || {
  echo "The frozen contract requires exactly one logical CPU ID." >&2; exit 2;
}

topology=$(lscpu -p=CPU,CORE,SOCKET,ONLINE | awk -F, -v cpu="$CPU_LIST" \
  '$1==cpu && $4=="Y" {print $2 ":" $3}')
[[ -n $topology ]] || { echo "Cannot inspect CPU $CPU_LIST." >&2; exit 2; }
siblings=$(lscpu -p=CPU,CORE,SOCKET,ONLINE | awk -F, -v topology="$topology" \
  '$4=="Y" && ($2 ":" $3)==topology {print $1}' | paste -sd, -)
if ps -eo psr=,pcpu=,comm= | awk -v siblings="$siblings" '
    BEGIN {n=split(siblings, ids, ","); for (i=1; i<=n; i++) selected[ids[i]]=1}
    selected[$1] && $2+0>=20 && $3 ~ /^(R|Rscript|python|python3)$/ {found=1}
    END {exit !found}'; then
  echo "Physical core for CPU $CPU_LIST (logical CPUs $siblings) is occupied." >&2
  exit 2
fi

[[ -z $(git -C "$CONTROL_ROOT" status --porcelain) ]] || {
  echo "Control worktree must be clean." >&2; exit 2;
}
git -C "$CONTROL_ROOT" merge-base --is-ancestor "$CONTROL_PARENT" "$CONTROL_HEAD" || {
  echo "Control branch does not descend from the frozen S1 closeout." >&2; exit 2;
}
CONTROL_UPSTREAM=$(git -C "$CONTROL_ROOT" rev-parse --abbrev-ref '@{upstream}' 2>/dev/null || true)
[[ -n $CONTROL_BRANCH && -n $CONTROL_UPSTREAM ]] || {
  echo "Control branch must track an upstream." >&2; exit 2;
}
[[ $CONTROL_BRANCH == "$REQUIRED_CONTROL_BRANCH" ]] || {
  echo "Control branch is not the authorized Gaussian-mixture final-VB branch." >&2; exit 2;
}
[[ $(git -C "$CONTROL_ROOT" rev-list --left-right --count "$CONTROL_UPSTREAM...HEAD") == $'0\t0' ]] || {
  echo "Control branch is not synchronized with upstream." >&2; exit 2;
}
[[ $(git -C "$SCIENTIFIC_WORKTREE" rev-parse HEAD) == "$REQUIRED_HEAD" &&
   $(git -C "$SCIENTIFIC_WORKTREE" branch --show-current) == "$REQUIRED_BRANCH" ]] || {
  echo "Scientific worktree is not the frozen scorer source." >&2; exit 2;
}
[[ -z $(git -C "$SCIENTIFIC_WORKTREE" status --porcelain) ]] || {
  echo "Scientific worktree must be clean." >&2; exit 2;
}
SCIENTIFIC_UPSTREAM=$(git -C "$SCIENTIFIC_WORKTREE" rev-parse --abbrev-ref '@{upstream}' 2>/dev/null || true)
[[ -n $SCIENTIFIC_UPSTREAM &&
   $(git -C "$SCIENTIFIC_WORKTREE" rev-list --left-right --count "$SCIENTIFIC_UPSTREAM...HEAD") == $'0\t0' ]] || {
  echo "Scientific branch is not synchronized with upstream." >&2; exit 2;
}

if [[ $ROOT = /* ]]; then ROOT=$(realpath "$ROOT"); else ROOT=$(realpath "$SCIENTIFIC_WORKTREE/$ROOT"); fi
if [[ $SOURCE_ROOT = /* ]]; then SOURCE_ROOT=$(realpath "$SOURCE_ROOT"); else SOURCE_ROOT=$(realpath "$SCIENTIFIC_WORKTREE/$SOURCE_ROOT"); fi
case "$ROOT/" in "$SCIENTIFIC_WORKTREE/"*) ;; *)
  echo "Runtime root must live inside the frozen scientific worktree." >&2; exit 2;; esac
case "$SOURCE_ROOT/" in "$SCIENTIFIC_WORKTREE/"*) ;; *)
  echo "Source root must live inside the frozen scientific worktree." >&2; exit 2;; esac
SCENARIO_ROOT="$ROOT/scenarios/gaussian_mixture_bridge"
SOURCE_SCENARIO="$SOURCE_ROOT/scenarios/gaussian_mixture_bridge"
[[ -f $SCENARIO_ROOT/s1_final_manifest.csv &&
   -f $SCENARIO_ROOT/t1_final_manifest.csv &&
   -f $SOURCE_SCENARIO/frozen_execution_contract.csv &&
   -f $SOURCE_ROOT/stronger_window_base_contract.csv &&
   -f $SOURCE_ROOT/frozen_scenarios.csv ]] || {
  echo "Frozen S1, T1, or source campaign inputs are absent." >&2; exit 2;
}

free_gib=$(df -BG --output=avail /data | tail -1 | tr -dc '0-9')
available_gib=$(awk '/MemAvailable/ {printf "%d", $2/1024/1024}' /proc/meminfo)
(( free_gib >= MIN_DATA )) || { echo "/data free space is below $MIN_DATA GiB." >&2; exit 2; }
(( available_gib >= MIN_MEMORY )) || { echo "Available memory is below $MIN_MEMORY GiB." >&2; exit 2; }

physical_total=$(lscpu -p=CORE,SOCKET,ONLINE | awk -F, '$3=="Y" {seen[$1 ":" $2]=1} END {print length(seen)}')
busy_physical=$(ps -eo psr=,pcpu=,comm= | awk \
  '$2+0>=20 && $3 ~ /^(R|Rscript|python|python3)$/ {print $1}' | sort -u | \
  while read -r cpu; do lscpu -p=CPU,CORE,SOCKET,ONLINE | awk -F, -v cpu="$cpu" \
    '$1==cpu && $4=="Y" {print $2 ":" $3}'; done)
occupied_or_selected=$(printf '%s\n%s\n' "$busy_physical" "$topology" | sed '/^$/d' | sort -u | wc -l)
reserved=$((physical_total - occupied_or_selected))
(( reserved >= MIN_RESERVED )) || {
  echo "Launch would leave only $reserved free physical cores; $MIN_RESERVED are required." >&2; exit 2;
}

lock="$SCENARIO_ROOT/.gaussian_mixture_final_vb_launch_lock"
mkdir "$lock" 2>/dev/null || { echo "Gaussian-mixture final VB launch lock exists." >&2; exit 2; }
trap 'rmdir "$lock" 2>/dev/null || true' EXIT
orchestration="$SCENARIO_ROOT/orchestration/gaussian_mixture_final_vb"
mkdir -p "$orchestration"

(
  cd "$SCIENTIFIC_WORKTREE"
  taskset -c "$CPU_LIST" nice -n 10 \
    env OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 \
    BLIS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 NUMEXPR_NUM_THREADS=1 \
    "$R_BIN" "$CONTROL_ROOT/application/scripts/check_joint_qdesn_gaussian_mixture_final_vb_v1.R" \
    "$ROOT" "$SOURCE_ROOT" "$CONTROL_ROOT"
) >"$orchestration/preflight.log" 2>&1

if [[ ! -f $SCENARIO_ROOT/final/preparation_manifest.csv ]]; then
  (
    cd "$SCIENTIFIC_WORKTREE"
    taskset -c "$CPU_LIST" nice -n 10 \
      env OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 \
      BLIS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 NUMEXPR_NUM_THREADS=1 \
      "$R_BIN" "$CONTROL_ROOT/application/scripts/prepare_joint_qdesn_gaussian_mixture_final_vb_v1.R" \
      "$ROOT" "$SOURCE_ROOT" "$CONTROL_ROOT"
  ) >"$orchestration/prepare.log" 2>&1
fi

printf 'recorded_at_utc,cpu_id,physical_core,reserved_free_physical_cores,data_free_gib,memory_available_gib,scientific_head,control_head,control_branch,control_upstream\n' \
  > "$SCENARIO_ROOT/gaussian_mixture_final_vb_capacity_receipt.csv"
printf '%s,%s,%s,%d,%d,%d,%s,%s,%s,%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  "$CPU_LIST" "$topology" "$reserved" "$free_gib" "$available_gib" "$REQUIRED_HEAD" \
  "$CONTROL_HEAD" "$CONTROL_BRANCH" "$CONTROL_UPSTREAM" \
  >> "$SCENARIO_ROOT/gaussian_mixture_final_vb_capacity_receipt.csv"

(
  cd "$SCIENTIFIC_WORKTREE"
  taskset -c "$CPU_LIST" nice -n 10 \
    env OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 \
    BLIS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 NUMEXPR_NUM_THREADS=1 \
    JOINT_GAUSSIAN_MIXTURE_FINAL_VB_CONTROL_HEAD="$CONTROL_HEAD" \
    "$R_BIN" "$CONTROL_ROOT/application/scripts/run_joint_qdesn_gaussian_mixture_final_vb_v1.R" \
      "$ROOT" "$SOURCE_ROOT" "$CONTROL_ROOT" 1
) >"$orchestration/worker_00001.log" 2>&1

(
  cd "$SCIENTIFIC_WORKTREE"
  taskset -c "$CPU_LIST" nice -n 10 \
    env OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 \
    BLIS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 NUMEXPR_NUM_THREADS=1 \
    "$R_BIN" "$CONTROL_ROOT/application/scripts/finalize_joint_qdesn_gaussian_mixture_final_vb_v1.R" \
    "$ROOT" "$SOURCE_ROOT" "$CONTROL_ROOT"
) >"$orchestration/finalizer.log" 2>&1

(
  cd "$SCIENTIFIC_WORKTREE"
  taskset -c "$CPU_LIST" nice -n 10 \
    env OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 \
    BLIS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 NUMEXPR_NUM_THREADS=1 \
    "$R_BIN" "$CONTROL_ROOT/application/scripts/status_joint_qdesn_gaussian_mixture_final_vb_v1.R" \
    "$ROOT" "$SOURCE_ROOT" "$CONTROL_ROOT"
) >"$orchestration/final_health.log" 2>&1
