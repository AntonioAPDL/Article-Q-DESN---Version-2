#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 SOURCE_SCENARIO_ROOT RUNTIME_ROOT" >&2
  exit 2
fi

SOURCE_SCENARIO_ROOT=$(realpath "$1")
RUNTIME_ROOT=$2
CPU_LIST=${CPU_LIST:-}
R_BIN=${R_BIN:-/data/jaguir26/local/opt/R/4.6.0/bin/Rscript}
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
CONTROL_ROOT=$(git -C "$SCRIPT_DIR/../.." rev-parse --show-toplevel)
CONFIG="$CONTROL_ROOT/application/config/joint_qdesn_regime_exal_diagnostic_mcmc_v1.csv"
CONTROL_BRANCH=$(git -C "$CONTROL_ROOT" branch --show-current)
CONTROL_HEAD=$(git -C "$CONTROL_ROOT" rev-parse HEAD)

value() {
  awk -F, -v name="$1" 'NR > 1 && $2 == name {gsub(/^"|"$/, "", $3); print $3}' "$CONFIG"
}

REQUIRED_SOURCE_BRANCH=$(value required_source_branch)
REQUIRED_SOURCE_HEAD=$(value required_source_head)
CONTROL_PARENT=$(value required_control_parent_head)
MAX_WORKERS=$(value maximum_physical_workers)
MIN_RESERVED=$(value minimum_reserved_physical_cores)
MIN_DATA=$(value minimum_data_free_gib)
MIN_MEMORY=$(value minimum_available_memory_gib)
PINNED_R=$(value pinned_r_version)
REQUIRED_HOST=$(value required_hostname)

[[ $(hostname -f) == "$REQUIRED_HOST" ]] || {
  echo "Regime diagnostics are authorized only on $REQUIRED_HOST." >&2
  exit 2
}
[[ -x $R_BIN ]] || { echo "Pinned R is unavailable: $R_BIN" >&2; exit 2; }
"$R_BIN" --version 2>&1 | head -1 | grep -q "version $PINNED_R" || {
  echo "Regime diagnostics require R $PINNED_R." >&2
  exit 2
}
[[ -n $CPU_LIST ]] || { echo "CPU_LIST must name free logical CPUs." >&2; exit 2; }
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
  if ps -eo psr=,pcpu=,comm= | awk -v siblings="$siblings" '
      BEGIN {n=split(siblings, ids, ","); for (i=1; i<=n; i++) selected[ids[i]]=1}
      selected[$1] && $2+0>=20 && $3 ~ /^(R|Rscript|python|python3)$/ {found=1}
      END {exit !found}'; then
    echo "Physical core $topology (logical CPUs $siblings) is occupied." >&2
    exit 2
  fi
done

[[ -z $(git -C "$CONTROL_ROOT" status --porcelain) ]] || {
  echo "Control worktree must be clean." >&2; exit 2;
}
git -C "$CONTROL_ROOT" merge-base --is-ancestor "$CONTROL_PARENT" "$CONTROL_HEAD" || {
  echo "Control branch does not descend from the frozen final-VB commit." >&2; exit 2;
}
[[ $CONTROL_BRANCH == work/joint-qdesn-regime-exal-diagnostic-mcmc-v1-20261202 ]] || {
  echo "Unexpected control branch: $CONTROL_BRANCH" >&2; exit 2;
}
CONTROL_UPSTREAM=$(git -C "$CONTROL_ROOT" rev-parse --abbrev-ref '@{upstream}' 2>/dev/null || true)
[[ -n $CONTROL_UPSTREAM &&
   $(git -C "$CONTROL_ROOT" rev-list --left-right --count "$CONTROL_UPSTREAM...HEAD") == $'0\t0' ]] || {
  echo "Control branch must be pushed and synchronized before launch." >&2; exit 2;
}

SOURCE_WORKTREE=$(git -C "$SOURCE_SCENARIO_ROOT" rev-parse --show-toplevel)
[[ $(git -C "$SOURCE_WORKTREE" rev-parse HEAD) == "$REQUIRED_SOURCE_HEAD" &&
   $(git -C "$SOURCE_WORKTREE" branch --show-current) == "$REQUIRED_SOURCE_BRANCH" &&
   -z $(git -C "$SOURCE_WORKTREE" status --porcelain) ]] || {
  echo "Frozen scientific source identity or cleanliness changed." >&2; exit 2;
}
SOURCE_UPSTREAM=$(git -C "$SOURCE_WORKTREE" rev-parse --abbrev-ref '@{upstream}' 2>/dev/null || true)
[[ -n $SOURCE_UPSTREAM &&
   $(git -C "$SOURCE_WORKTREE" rev-list --left-right --count "$SOURCE_UPSTREAM...HEAD") == $'0\t0' ]] || {
  echo "Frozen scientific source is not synchronized." >&2; exit 2;
}

if [[ $RUNTIME_ROOT != /* ]]; then RUNTIME_ROOT="$CONTROL_ROOT/$RUNTIME_ROOT"; fi
mkdir -p "$(dirname "$RUNTIME_ROOT")"
RUNTIME_PARENT=$(realpath "$(dirname "$RUNTIME_ROOT")")
RUNTIME_ROOT="$RUNTIME_PARENT/$(basename "$RUNTIME_ROOT")"
case "$RUNTIME_ROOT/" in "$CONTROL_ROOT/"*) ;; *)
  echo "Runtime root must live inside the continuation worktree." >&2; exit 2;;
esac
[[ ! -e $RUNTIME_ROOT ]] || { echo "Runtime root already exists: $RUNTIME_ROOT" >&2; exit 2; }

free_gib=$(df -BG --output=avail /data | tail -1 | tr -dc '0-9')
available_gib=$(awk '/MemAvailable/ {printf "%d", $2/1024/1024}' /proc/meminfo)
(( free_gib >= MIN_DATA )) || { echo "/data free space is below $MIN_DATA GiB." >&2; exit 2; }
(( available_gib >= MIN_MEMORY )) || { echo "Available memory is below $MIN_MEMORY GiB." >&2; exit 2; }
physical_total=$(lscpu -p=CORE,SOCKET,ONLINE | awk -F, '$3=="Y" {seen[$1 ":" $2]=1} END {print length(seen)}')
busy_cores=$(ps -eo psr=,pcpu=,comm= | awk \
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
mkdir "$LOCK" 2>/dev/null || { echo "Diagnostic launch lock exists." >&2; exit 2; }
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

run_workers() {
  local stage=$1 script=$2 count=$3 extra=$4
  local first slot id cpu pid failed
  for ((first=1; first<=count; first+=${#CPUS[@]})); do
    pids=()
    failed=0
    for ((slot=0; slot<${#CPUS[@]} && first+slot<=count; slot++)); do
      id=$((first+slot)); cpu=${CPUS[$slot]}
      run_r "$cpu" "$script" "$RUNTIME_ROOT" "$CONTROL_ROOT" $extra "$id" \
        >"$LOG_ROOT/${stage}_worker_$(printf '%04d' "$id").log" 2>&1 &
      pids+=("$!")
    done
    for pid in "${pids[@]}"; do wait "$pid" || failed=1; done
    (( failed == 0 )) || { echo "$stage worker batch failed." >&2; exit 1; }
  done
}

run_r "${CPUS[0]}" "$CONTROL_ROOT/application/tests/test_joint_qdesn_regime_exal_diagnostic_mcmc_v1.R" \
  >"$LOG_ROOT/focused_test.log" 2>&1
run_r "${CPUS[0]}" "$CONTROL_ROOT/application/scripts/prepare_joint_qdesn_regime_exal_diagnostic_mcmc_v1.R" \
  "$SOURCE_SCENARIO_ROOT" "$RUNTIME_ROOT" "$CONTROL_ROOT" >"$LOG_ROOT/prepare.log" 2>&1

printf 'recorded_at_utc,cpu_list,selected_physical_cores,reserved_physical_cores,data_free_gib,memory_available_gib,source_head,control_head\n' \
  > "$RUNTIME_ROOT/capacity_receipt.csv"
printf '%s,"%s","%s",%d,%d,%d,%s,%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  "$CPU_LIST" "${SELECTED_CORES[*]}" "$reserved" "$free_gib" "$available_gib" \
  "$REQUIRED_SOURCE_HEAD" "$CONTROL_HEAD" >> "$RUNTIME_ROOT/capacity_receipt.csv"

run_workers d1_independent \
  "$CONTROL_ROOT/application/scripts/run_joint_qdesn_regime_exal_diagnostic_vb_v1.R" 18 independent
run_r "${CPUS[0]}" \
  "$CONTROL_ROOT/application/scripts/finalize_joint_qdesn_regime_exal_diagnostic_vb_v1.R" \
  "$RUNTIME_ROOT" independent "$CONTROL_ROOT" >"$LOG_ROOT/d1_independent_finalizer.log" 2>&1

d2_authorized=$("$R_BIN" -e 'x<-read.csv(commandArgs(TRUE)[1],check.names=FALSE);cat(tolower(as.character(x$d2_authorized[1])))' \
  "$RUNTIME_ROOT/d1_independent_decision.csv")
if [[ $d2_authorized != true ]]; then
  run_workers d1_joint \
    "$CONTROL_ROOT/application/scripts/run_joint_qdesn_regime_exal_diagnostic_vb_v1.R" 6 joint
  run_r "${CPUS[0]}" \
    "$CONTROL_ROOT/application/scripts/finalize_joint_qdesn_regime_exal_diagnostic_vb_v1.R" \
    "$RUNTIME_ROOT" joint "$CONTROL_ROOT" >"$LOG_ROOT/d1_joint_finalizer.log" 2>&1
  d2_authorized=$("$R_BIN" -e 'x<-read.csv(commandArgs(TRUE)[1],check.names=FALSE);cat(tolower(as.character(x$d2_authorized[1])))' \
    "$RUNTIME_ROOT/d1_joint_decision.csv")
fi

if [[ $d2_authorized != true ]]; then
  run_r "${CPUS[0]}" \
    "$CONTROL_ROOT/application/scripts/status_joint_qdesn_regime_exal_diagnostic_mcmc_v1.R" \
    "$RUNTIME_ROOT" "$CONTROL_ROOT" >"$LOG_ROOT/final_health.log" 2>&1
  echo "D1 found material optimization-basin instability; D2 remains blocked." >&2
  exit 0
fi

run_r "${CPUS[0]}" \
  "$CONTROL_ROOT/application/scripts/prepare_joint_qdesn_regime_exal_mcmc_sentinel_v1.R" \
  "$RUNTIME_ROOT" "$CONTROL_ROOT" >"$LOG_ROOT/d2_prepare.log" 2>&1
run_workers d2 "$CONTROL_ROOT/application/scripts/run_joint_qdesn_regime_exal_mcmc_sentinel_v1.R" 8 ""
run_r "${CPUS[0]}" \
  "$CONTROL_ROOT/application/scripts/finalize_joint_qdesn_regime_exal_mcmc_sentinel_v1.R" \
  "$RUNTIME_ROOT" "$CONTROL_ROOT" >"$LOG_ROOT/d2_finalizer.log" 2>&1
run_r "${CPUS[0]}" \
  "$CONTROL_ROOT/application/scripts/status_joint_qdesn_regime_exal_diagnostic_mcmc_v1.R" \
  "$RUNTIME_ROOT" "$CONTROL_ROOT" >"$LOG_ROOT/final_health.log" 2>&1

echo "Regime exAL D1/D2 diagnostic lane closed. Full production MCMC was not launched."
