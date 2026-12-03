#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 SCIENTIFIC_SOURCE_WORKTREE SCORE_SOURCE_WORKTREE" >&2
  exit 2
fi

SCIENTIFIC_ROOT=$(realpath "$1")
SCORE_ROOT=$(realpath "$2")
CPU_LIST=${CPU_LIST:-}
R_BIN=${R_BIN:-/data/jaguir26/local/opt/R/4.6.0/bin/Rscript}
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
CONTROL_ROOT=$(git -C "$SCRIPT_DIR/../.." rev-parse --show-toplevel)
CONFIG="$CONTROL_ROOT/application/config/joint_qdesn_regime_dense19_vb_al_v1.csv"
CONTROL_HEAD=$(git -C "$CONTROL_ROOT" rev-parse HEAD)
CONTROL_BRANCH=$(git -C "$CONTROL_ROOT" branch --show-current)

value() {
  awk -F, -v name="$1" 'NR > 1 && $2 == name {gsub(/^"|"$/, "", $3); print $3}' "$CONFIG"
}

RUN_TAG=$(value run_tag)
REQUIRED_SCIENTIFIC_HEAD=$(value required_scientific_head)
REQUIRED_SCIENTIFIC_BRANCH=$(value required_scientific_branch)
REQUIRED_SCORE_HEAD=$(value required_score_head)
REQUIRED_SCORE_BRANCH=$(value required_score_branch)
MAX_WORKERS=$(value maximum_physical_workers)
MIN_RESERVED=$(value minimum_reserved_physical_cores)
MIN_DATA=$(value minimum_data_free_gib)
MIN_MEMORY=$(value minimum_available_memory_gib)
PINNED_R=$(value pinned_r_version)
RUNTIME="$CONTROL_ROOT/application/cache/$RUN_TAG"
ORCHESTRATION="$CONTROL_ROOT/local_trackers/${RUN_TAG}_orchestration"
mkdir -p "$ORCHESTRATION"

[[ $(hostname -f) == muscat.be.ucsc.edu ]] || {
  echo "Dense-19 regime VB is authorized only on muscat.be.ucsc.edu." >&2
  exit 2
}
[[ -x $R_BIN ]] || { echo "Pinned R is unavailable: $R_BIN" >&2; exit 2; }
"$R_BIN" --version 2>&1 | head -1 | grep -q "version $PINNED_R" || {
  echo "Dense-19 regime VB requires R $PINNED_R." >&2
  exit 2
}
[[ $MAX_WORKERS == 1 && $CPU_LIST =~ ^[0-9]+$ ]] || {
  echo "The frozen contract requires exactly one logical CPU ID." >&2
  exit 2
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
  echo "Control worktree must be clean." >&2
  exit 2
}
CONTROL_UPSTREAM=$(git -C "$CONTROL_ROOT" rev-parse --abbrev-ref '@{upstream}' 2>/dev/null || true)
[[ -n $CONTROL_BRANCH && -n $CONTROL_UPSTREAM ]] || {
  echo "Control branch must track an upstream." >&2
  exit 2
}
[[ $(git -C "$CONTROL_ROOT" rev-list --left-right --count "$CONTROL_UPSTREAM...HEAD") == $'0\t0' ]] || {
  echo "Control branch is not synchronized with upstream." >&2
  exit 2
}

for role in scientific score; do
  if [[ $role == scientific ]]; then
    root=$SCIENTIFIC_ROOT
    required_head=$REQUIRED_SCIENTIFIC_HEAD
    required_branch=$REQUIRED_SCIENTIFIC_BRANCH
  else
    root=$SCORE_ROOT
    required_head=$REQUIRED_SCORE_HEAD
    required_branch=$REQUIRED_SCORE_BRANCH
  fi
  [[ $(git -C "$root" rev-parse HEAD) == "$required_head" &&
     $(git -C "$root" branch --show-current) == "$required_branch" ]] || {
    echo "$role source worktree is not at its frozen identity." >&2
    exit 2
  }
  [[ -z $(git -C "$root" status --porcelain) ]] || {
    echo "$role source worktree must be clean." >&2
    exit 2
  }
  upstream=$(git -C "$root" rev-parse --abbrev-ref '@{upstream}' 2>/dev/null || true)
  [[ -n $upstream &&
     $(git -C "$root" rev-list --left-right --count "$upstream...HEAD") == $'0\t0' ]] || {
    echo "$role source branch is not synchronized with upstream." >&2
    exit 2
  }
done

free_gib=$(df -BG --output=avail /data | tail -1 | tr -dc '0-9')
available_gib=$(awk '/MemAvailable/ {printf "%d", $2/1024/1024}' /proc/meminfo)
(( free_gib >= MIN_DATA )) || { echo "/data free space is below $MIN_DATA GiB." >&2; exit 2; }
(( available_gib >= MIN_MEMORY )) || {
  echo "Available memory is below $MIN_MEMORY GiB." >&2
  exit 2
}

physical_total=$(lscpu -p=CORE,SOCKET,ONLINE | awk -F, \
  '$3=="Y" {seen[$1 ":" $2]=1} END {print length(seen)}')
busy_physical=$(ps -eo psr=,pcpu=,comm= | awk \
  '$2+0>=20 && $3 ~ /^(R|Rscript|python|python3)$/ {print $1}' | sort -u | \
  while read -r cpu; do
    lscpu -p=CPU,CORE,SOCKET,ONLINE | awk -F, -v cpu="$cpu" \
      '$1==cpu && $4=="Y" {print $2 ":" $3}'
  done)
occupied_or_selected=$(printf '%s\n%s\n' "$busy_physical" "$topology" | \
  sed '/^$/d' | sort -u | wc -l)
reserved=$((physical_total - occupied_or_selected))
(( reserved >= MIN_RESERVED )) || {
  echo "Launch would leave only $reserved free physical cores; $MIN_RESERVED are required." >&2
  exit 2
}

lock="$CONTROL_ROOT/local_trackers/.${RUN_TAG}_launch_lock"
mkdir "$lock" 2>/dev/null || { echo "Dense-19 launch lock exists." >&2; exit 2; }
trap 'rmdir "$lock" 2>/dev/null || true' EXIT

run_r() {
  local log=$1
  shift
  (
    cd "$CONTROL_ROOT"
    taskset -c "$CPU_LIST" nice -n 10 \
      env OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 \
      BLIS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 NUMEXPR_NUM_THREADS=1 \
      "$R_BIN" "$@"
  ) >"$log" 2>&1
}

run_r "$ORCHESTRATION/preflight.log" \
  "$CONTROL_ROOT/application/scripts/check_joint_qdesn_regime_dense19_vb_al_v1.R" \
  "$SCIENTIFIC_ROOT" "$SCORE_ROOT" "$CONTROL_ROOT"

if [[ ! -f $RUNTIME/preparation_manifest.csv ]]; then
  run_r "$ORCHESTRATION/prepare.log" \
    "$CONTROL_ROOT/application/scripts/prepare_joint_qdesn_regime_dense19_vb_al_v1.R" \
    "$SCIENTIFIC_ROOT" "$SCORE_ROOT" "$CONTROL_ROOT"
fi

printf 'recorded_at_utc,cpu_id,physical_core,reserved_free_physical_cores,data_free_gib,memory_available_gib,control_head,control_branch,control_upstream\n' \
  > "$RUNTIME/capacity_receipt.csv"
printf '%s,%s,%s,%d,%d,%d,%s,%s,%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  "$CPU_LIST" "$topology" "$reserved" "$free_gib" "$available_gib" \
  "$CONTROL_HEAD" "$CONTROL_BRANCH" "$CONTROL_UPSTREAM" \
  >> "$RUNTIME/capacity_receipt.csv"

(
  cd "$CONTROL_ROOT"
  taskset -c "$CPU_LIST" nice -n 10 \
    env OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 \
    BLIS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 NUMEXPR_NUM_THREADS=1 \
    JOINT_REGIME_DENSE19_CONTROL_HEAD="$CONTROL_HEAD" \
    "$R_BIN" "$CONTROL_ROOT/application/scripts/run_joint_qdesn_regime_dense19_vb_al_v1.R" \
    "$SCIENTIFIC_ROOT" "$SCORE_ROOT" "$CONTROL_ROOT"
) >"$ORCHESTRATION/worker_0001.log" 2>&1

run_r "$ORCHESTRATION/finalizer.log" \
  "$CONTROL_ROOT/application/scripts/finalize_joint_qdesn_regime_dense19_vb_al_v1.R" \
  "$CONTROL_ROOT"
run_r "$ORCHESTRATION/final_health.log" \
  "$CONTROL_ROOT/application/scripts/status_joint_qdesn_regime_dense19_vb_al_v1.R" \
  "$CONTROL_ROOT"
