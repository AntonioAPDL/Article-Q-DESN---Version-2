#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 4 ]]; then
  echo "Usage: $0 SCIENTIFIC_SCENARIO_ROOT DIAGNOSTIC_RUNTIME_ROOT RUNTIME_ROOT ATLAS_PDF" >&2
  exit 2
fi

SCIENTIFIC_ROOT=$(realpath "$1")
DIAGNOSTIC_ROOT=$(realpath "$2")
RUNTIME_ROOT=$3
ATLAS_PDF=$4
CPU_LIST=${CPU_LIST:-}
R_BIN=${R_BIN:-/data/jaguir26/local/opt/R/4.6.0/bin/Rscript}
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
CONTROL_ROOT=$(git -C "$SCRIPT_DIR/../.." rev-parse --show-toplevel)
CONFIG="$CONTROL_ROOT/application/config/joint_qdesn_regime_final_mcmc_score_v1.csv"
DRIVER="$CONTROL_ROOT/application/scripts/run_joint_qdesn_regime_final_mcmc_score_v1.R"
CONTROL_BRANCH=$(git -C "$CONTROL_ROOT" branch --show-current)
CONTROL_HEAD=$(git -C "$CONTROL_ROOT" rev-parse HEAD)

value() {
  awk -F, -v name="$1" 'NR > 1 && $2 == name {gsub(/^"|"$/, "", $3); print $3}' "$CONFIG"
}

REQUIRED_SCIENTIFIC_BRANCH=$(value required_scientific_branch)
REQUIRED_SCIENTIFIC_HEAD=$(value required_scientific_head)
REQUIRED_DIAGNOSTIC_BRANCH=$(value required_diagnostic_branch)
REQUIRED_DIAGNOSTIC_HEAD=$(value required_diagnostic_head)
REQUIRED_CONTROL_BRANCH=work/joint-qdesn-regime-final-mcmc-score-v1-20261202
MAX_WORKERS=$(value maximum_physical_workers)
MIN_RESERVED=$(value minimum_reserved_physical_cores)
MIN_DATA=$(value minimum_data_free_gib)
MIN_MEMORY=$(value minimum_available_memory_gib)
PINNED_R=$(value pinned_r_version)
REQUIRED_HOST=$(value required_hostname)

[[ $(hostname -f) == "$REQUIRED_HOST" ]] || {
  echo "This continuation is authorized only on $REQUIRED_HOST." >&2
  exit 2
}
[[ -x $R_BIN ]] || { echo "Pinned R is unavailable: $R_BIN" >&2; exit 2; }
"$R_BIN" --version 2>&1 | head -1 | grep -q "version $PINNED_R" || {
  echo "This continuation requires R $PINNED_R." >&2
  exit 2
}
[[ -n $CPU_LIST ]] || { echo "CPU_LIST must name reviewed free logical CPUs." >&2; exit 2; }
IFS=',' read -r -a CPUS <<< "$CPU_LIST"
(( ${#CPUS[@]} >= 1 && ${#CPUS[@]} <= MAX_WORKERS )) || {
  echo "CPU_LIST must contain between 1 and $MAX_WORKERS CPUs." >&2
  exit 2
}

declare -A SEEN_CPU=()
declare -A SEEN_CORE=()
SELECTED_CORES=()
for cpu in "${CPUS[@]}"; do
  [[ $cpu =~ ^[0-9]+$ && -z ${SEEN_CPU[$cpu]+x} ]] || {
    echo "CPU_LIST contains an invalid or duplicate CPU: $cpu" >&2
    exit 2
  }
  SEEN_CPU[$cpu]=1
  topology=$(lscpu -p=CPU,CORE,SOCKET,ONLINE | awk -F, -v cpu="$cpu" \
    '$1==cpu && $4=="Y" {print $2 ":" $3}')
  [[ -n $topology && -z ${SEEN_CORE[$topology]+x} ]] || {
    echo "CPU $cpu is unavailable or shares a selected physical core." >&2
    exit 2
  }
  SEEN_CORE[$topology]=1
  SELECTED_CORES+=("$topology")
  siblings=$(lscpu -p=CPU,CORE,SOCKET,ONLINE | awk -F, -v topology="$topology" \
    '$4=="Y" && ($2 ":" $3)==topology {print $1}' | paste -sd, -)
  if ps -eLo psr=,pcpu=,comm= | awk -v siblings="$siblings" '
      BEGIN {n=split(siblings, ids, ","); for (i=1; i<=n; i++) selected[ids[i]]=1}
      selected[$1] && $2+0>=20 && $3 ~ /^(R|Rscript|python|python3)$/ {found=1}
      END {exit !found}'; then
    echo "Physical core $topology (logical CPUs $siblings) is occupied." >&2
    exit 2
  fi
done

[[ -z $(git -C "$CONTROL_ROOT" status --porcelain --untracked-files=all) ]] || {
  echo "Control worktree must be clean before launch." >&2
  exit 2
}
[[ $CONTROL_BRANCH == "$REQUIRED_CONTROL_BRANCH" ]] || {
  echo "Unexpected control branch: $CONTROL_BRANCH" >&2
  exit 2
}
git -C "$CONTROL_ROOT" merge-base --is-ancestor "$REQUIRED_DIAGNOSTIC_HEAD" "$CONTROL_HEAD" || {
  echo "Control branch does not descend from the frozen diagnostic closeout." >&2
  exit 2
}
CONTROL_UPSTREAM=$(git -C "$CONTROL_ROOT" rev-parse --abbrev-ref '@{upstream}' 2>/dev/null || true)
[[ -n $CONTROL_UPSTREAM &&
   $(git -C "$CONTROL_ROOT" rev-list --left-right --count "$CONTROL_UPSTREAM...HEAD") == $'0\t0' ]] || {
  echo "Control branch must be pushed and synchronized before launch." >&2
  exit 2
}

verify_frozen_worktree() {
  local path=$1 branch=$2 head=$3 label=$4 worktree upstream
  worktree=$(git -C "$path" rev-parse --show-toplevel)
  [[ $(git -C "$worktree" rev-parse HEAD) == "$head" &&
     $(git -C "$worktree" branch --show-current) == "$branch" &&
     -z $(git -C "$worktree" status --porcelain --untracked-files=all) ]] || {
    echo "$label identity or cleanliness changed." >&2
    exit 2
  }
  upstream=$(git -C "$worktree" rev-parse --abbrev-ref '@{upstream}' 2>/dev/null || true)
  [[ -n $upstream &&
     $(git -C "$worktree" rev-list --left-right --count "$upstream...HEAD") == $'0\t0' ]] || {
    echo "$label is not pushed and synchronized." >&2
    exit 2
  }
}
verify_frozen_worktree "$SCIENTIFIC_ROOT" "$REQUIRED_SCIENTIFIC_BRANCH" \
  "$REQUIRED_SCIENTIFIC_HEAD" "Frozen scientific source"
verify_frozen_worktree "$DIAGNOSTIC_ROOT" "$REQUIRED_DIAGNOSTIC_BRANCH" \
  "$REQUIRED_DIAGNOSTIC_HEAD" "Frozen D2 diagnostic source"

if [[ $RUNTIME_ROOT != /* ]]; then RUNTIME_ROOT="$CONTROL_ROOT/$RUNTIME_ROOT"; fi
mkdir -p "$(dirname "$RUNTIME_ROOT")"
RUNTIME_PARENT=$(realpath "$(dirname "$RUNTIME_ROOT")")
RUNTIME_ROOT="$RUNTIME_PARENT/$(basename "$RUNTIME_ROOT")"
case "$RUNTIME_ROOT/" in "$CONTROL_ROOT/"*) ;; *)
  echo "Runtime root must live inside the continuation worktree." >&2; exit 2;;
esac
[[ ! -e $RUNTIME_ROOT ]] || { echo "Runtime root already exists: $RUNTIME_ROOT" >&2; exit 2; }
git -C "$CONTROL_ROOT" check-ignore -q "$RUNTIME_ROOT" || {
  echo "Runtime root is not ignored by Git: $RUNTIME_ROOT" >&2
  exit 2
}

if [[ $ATLAS_PDF != /* ]]; then ATLAS_PDF="$CONTROL_ROOT/$ATLAS_PDF"; fi
mkdir -p "$(dirname "$ATLAS_PDF")"
ATLAS_PARENT=$(realpath "$(dirname "$ATLAS_PDF")")
ATLAS_PDF="$ATLAS_PARENT/$(basename "$ATLAS_PDF")"
case "$ATLAS_PDF" in "$CONTROL_ROOT"/*) ;; *)
  echo "Atlas must live inside the continuation worktree." >&2; exit 2;;
esac
[[ ! -e $ATLAS_PDF ]] || { echo "Atlas output already exists: $ATLAS_PDF" >&2; exit 2; }
git -C "$CONTROL_ROOT" check-ignore -q "$ATLAS_PDF" || {
  echo "Atlas output is not ignored by Git: $ATLAS_PDF" >&2
  exit 2
}

free_gib=$(df -BG --output=avail /data | tail -1 | tr -dc '0-9')
available_gib=$(awk '/MemAvailable/ {printf "%d", $2/1024/1024}' /proc/meminfo)
(( free_gib >= MIN_DATA )) || { echo "/data free space is below $MIN_DATA GiB." >&2; exit 2; }
(( available_gib >= MIN_MEMORY )) || { echo "Available memory is below $MIN_MEMORY GiB." >&2; exit 2; }
physical_total=$(lscpu -p=CORE,SOCKET,ONLINE | awk -F, '$3=="Y" {seen[$1 ":" $2]=1} END {print length(seen)}')
busy_cores=$(ps -eLo psr=,pcpu=,comm= | awk \
  '$2+0>=20 && $3 ~ /^(R|Rscript|python|python3)$/ {print $1}' | sort -u | \
  while read -r cpu; do lscpu -p=CPU,CORE,SOCKET,ONLINE | awk -F, -v cpu="$cpu" \
    '$1==cpu && $4=="Y" {print $2 ":" $3}'; done | sort -u)
occupied_or_selected=$({
  printf '%s\n' "$busy_cores"
  printf '%s\n' "${SELECTED_CORES[@]}"
} | sed '/^$/d' | sort -u | wc -l)
reserved=$((physical_total - occupied_or_selected))
(( reserved >= MIN_RESERVED )) || {
  echo "Launch would leave only $reserved physical cores; $MIN_RESERVED are required." >&2
  exit 2
}

LOCK="${RUNTIME_ROOT}.launch_lock"
mkdir "$LOCK" 2>/dev/null || { echo "Continuation launch lock exists." >&2; exit 2; }
trap 'rmdir "$LOCK" 2>/dev/null || true' EXIT
LOG_ROOT="${RUNTIME_ROOT}.orchestration"
mkdir -p "$LOG_ROOT"

run_r() {
  local cpu=$1; shift
  (
    cd "$CONTROL_ROOT"
    taskset -c "$cpu" nice -n 10 env \
      OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 \
      BLIS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 NUMEXPR_NUM_THREADS=1 \
      "$R_BIN" "$@"
  )
}

run_uniform_workers() {
  local stage=$1 action=$2 count=$3 first slot id cpu pid failed
  for ((first=1; first<=count; first+=${#CPUS[@]})); do
    pids=(); failed=0
    for ((slot=0; slot<${#CPUS[@]} && first+slot<=count; slot++)); do
      id=$((first+slot)); cpu=${CPUS[$slot]}
      run_r "$cpu" "$DRIVER" "$action" "$CONTROL_ROOT" "$RUNTIME_ROOT" "$id" \
        >"$LOG_ROOT/${stage}_worker_$(printf '%04d' "$id").log" 2>&1 &
      pids+=("$!")
    done
    for pid in "${pids[@]}"; do wait "$pid" || failed=1; done
    (( failed == 0 )) || { echo "$stage worker batch failed." >&2; exit 1; }
  done
}

run_mcmc_oracle_workers() {
  local kinds=(mcmc mcmc mcmc mcmc oracle oracle oracle oracle oracle oracle oracle oracle)
  local ids=(2 3 5 6 1 2 3 4 5 6 7 8)
  local first slot index cpu pid failed stage id
  for ((first=0; first<${#kinds[@]}; first+=${#CPUS[@]})); do
    pids=(); failed=0
    for ((slot=0; slot<${#CPUS[@]} && first+slot<${#kinds[@]}; slot++)); do
      index=$((first+slot)); cpu=${CPUS[$slot]}; stage=${kinds[$index]}; id=${ids[$index]}
      run_r "$cpu" "$DRIVER" "$stage" "$CONTROL_ROOT" "$RUNTIME_ROOT" "$id" \
        >"$LOG_ROOT/${stage}_worker_$(printf '%04d' "$id").log" 2>&1 &
      pids+=("$!")
    done
    for pid in "${pids[@]}"; do wait "$pid" || failed=1; done
    (( failed == 0 )) || { echo "MCMC/oracle worker batch failed." >&2; exit 1; }
  done
}

export JOINT_REGIME_FINAL_SCIENTIFIC_ROOT="$SCIENTIFIC_ROOT"
export JOINT_REGIME_FINAL_DIAGNOSTIC_ROOT="$DIAGNOSTIC_ROOT"
run_r "${CPUS[0]}" \
  "$CONTROL_ROOT/application/tests/test_joint_qdesn_regime_final_mcmc_score_v1.R" \
  >"$LOG_ROOT/focused_test.log" 2>&1
run_r "${CPUS[0]}" "$DRIVER" atlas "$CONTROL_ROOT" "$SCIENTIFIC_ROOT" \
  "$DIAGNOSTIC_ROOT" "$ATLAS_PDF" >"$LOG_ROOT/atlas.log" 2>&1
run_r "${CPUS[0]}" "$DRIVER" prepare "$CONTROL_ROOT" "$SCIENTIFIC_ROOT" \
  "$DIAGNOSTIC_ROOT" "$RUNTIME_ROOT" >"$LOG_ROOT/prepare.log" 2>&1

printf 'recorded_at_utc,cpu_list,selected_physical_cores,reserved_physical_cores,data_free_gib,memory_available_gib,scientific_head,diagnostic_head,control_head\n' \
  > "$RUNTIME_ROOT/capacity_receipt.csv"
printf '%s,"%s","%s",%d,%d,%d,%s,%s,%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  "$CPU_LIST" "${SELECTED_CORES[*]}" "$reserved" "$free_gib" "$available_gib" \
  "$REQUIRED_SCIENTIFIC_HEAD" "$REQUIRED_DIAGNOSTIC_HEAD" "$CONTROL_HEAD" \
  >> "$RUNTIME_ROOT/capacity_receipt.csv"

run_mcmc_oracle_workers
run_r "${CPUS[0]}" "$DRIVER" finalize_mcmc "$CONTROL_ROOT" "$RUNTIME_ROOT" \
  >"$LOG_ROOT/mcmc_finalizer.log" 2>&1
run_r "${CPUS[0]}" "$DRIVER" finalize_oracle "$CONTROL_ROOT" "$RUNTIME_ROOT" \
  >"$LOG_ROOT/oracle_finalizer.log" 2>&1
run_uniform_workers score score 8
run_r "${CPUS[0]}" "$DRIVER" finalize_score "$CONTROL_ROOT" "$RUNTIME_ROOT" \
  >"$LOG_ROOT/score_finalizer.log" 2>&1
run_r "${CPUS[0]}" "$DRIVER" status "$CONTROL_ROOT" "$RUNTIME_ROOT" \
  >"$LOG_ROOT/final_health.log" 2>&1

echo "Regime-shift selected-model MCMC and predictive-mixture score packet closed."
echo "Scenario/article promotion remains blocked pending arm-B baseline normalization."
