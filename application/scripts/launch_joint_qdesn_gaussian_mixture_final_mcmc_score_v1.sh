#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 3 ]]; then
  echo "Usage: $0 SCIENTIFIC_SCENARIO_ROOT FINAL_VB_WORKTREE RUNTIME_ROOT" >&2
  exit 2
fi

SCIENTIFIC_ROOT=$(realpath "$1")
FINAL_VB_ROOT=$(realpath "$2")
RUNTIME_ROOT=$3
CPU_LIST=${CPU_LIST:-}
R_BIN=${R_BIN:-/data/jaguir26/local/opt/R/4.6.0/bin/Rscript}
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
CONTROL_ROOT=$(git -C "$SCRIPT_DIR/../.." rev-parse --show-toplevel)
CONFIG="$CONTROL_ROOT/application/config/joint_qdesn_gaussian_mixture_final_mcmc_score_v1.csv"
DRIVER="$CONTROL_ROOT/application/scripts/run_joint_qdesn_gaussian_mixture_final_mcmc_score_v1.R"
CONTROL_BRANCH=$(git -C "$CONTROL_ROOT" branch --show-current)
CONTROL_HEAD=$(git -C "$CONTROL_ROOT" rev-parse HEAD)

value() {
  awk -F, -v name="$1" 'NR > 1 && $2 == name {gsub(/^"|"$/, "", $3); print $3}' "$CONFIG"
}

REQUIRED_SCIENTIFIC_BRANCH=$(value required_scientific_branch)
REQUIRED_SCIENTIFIC_HEAD=$(value required_scientific_head)
REQUIRED_FINAL_VB_BRANCH=$(value required_final_vb_branch)
REQUIRED_FINAL_VB_HEAD=$(value required_final_vb_head)
REQUIRED_CONTROL_BRANCH=work/joint-qdesn-gaussian-mixture-final-mcmc-score-v1-20261207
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
git -C "$CONTROL_ROOT" merge-base --is-ancestor "$REQUIRED_FINAL_VB_HEAD" "$CONTROL_HEAD" || {
  echo "Control branch does not descend from the frozen final-VB closeout." >&2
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
verify_frozen_worktree "$FINAL_VB_ROOT" "$REQUIRED_FINAL_VB_BRANCH" \
  "$REQUIRED_FINAL_VB_HEAD" "Frozen final-VB source"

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

run_workers() {
  local stage=$1 action=$2 count=$3 next=0 active=0
  local slot id cpu pid finished failed any_completed
  shift 3
  local -a WORKER_IDS=("$@")
  declare -A PID_CPU=()
  declare -A PID_ID=()
  declare -A SEEN_WORKER=()

  if (( ${#WORKER_IDS[@]} == 0 )); then
    for ((id=1; id<=count; id++)); do WORKER_IDS+=("$id"); done
  fi
  (( ${#WORKER_IDS[@]} == count )) || {
    echo "$stage worker order must contain exactly $count IDs." >&2
    exit 2
  }
  for id in "${WORKER_IDS[@]}"; do
    [[ $id =~ ^[0-9]+$ && $id -ge 1 && $id -le $count &&
       -z ${SEEN_WORKER[$id]+x} ]] || {
      echo "$stage worker order contains an invalid or duplicate ID: $id" >&2
      exit 2
    }
    SEEN_WORKER[$id]=1
  done

  launch_worker() {
    local worker_cpu=$1 worker_id=$2 worker_pid
    run_r "$worker_cpu" "$DRIVER" "$action" "$CONTROL_ROOT" \
      "$RUNTIME_ROOT" "$worker_id" \
      >"$LOG_ROOT/${stage}_worker_$(printf '%04d' "$worker_id").log" 2>&1 &
    worker_pid=$!
    PID_CPU[$worker_pid]=$worker_cpu
    PID_ID[$worker_pid]=$worker_id
    active=$((active + 1))
  }

  for ((slot=0; slot<${#CPUS[@]} && next<count; slot++)); do
    launch_worker "${CPUS[$slot]}" "${WORKER_IDS[$next]}"
    next=$((next + 1))
  done

  while (( active > 0 )); do
    any_completed=0
    failed=0
    for pid in "${!PID_CPU[@]}"; do
      if ! kill -0 "$pid" 2>/dev/null; then
        any_completed=1
        cpu=${PID_CPU[$pid]}
        id=${PID_ID[$pid]}
        if ! wait "$pid"; then
          echo "$stage worker $id failed on logical CPU $cpu." >&2
          failed=1
        fi
        unset "PID_CPU[$pid]" "PID_ID[$pid]"
        active=$((active - 1))
        if (( failed == 0 && next < count )); then
          launch_worker "$cpu" "${WORKER_IDS[$next]}"
          next=$((next + 1))
        fi
      fi
    done
    if (( failed != 0 )); then
      for pid in "${!PID_CPU[@]}"; do kill "$pid" 2>/dev/null || true; done
      for pid in "${!PID_CPU[@]}"; do wait "$pid" 2>/dev/null || true; done
      exit 1
    fi
    if (( any_completed == 0 )); then sleep 2; fi
  done
}

export JOINT_GAUSSIAN_MIXTURE_FINAL_SCIENTIFIC_ROOT="$SCIENTIFIC_ROOT"
export JOINT_GAUSSIAN_MIXTURE_FINAL_VB_ROOT="$FINAL_VB_ROOT"
run_r "${CPUS[0]}" \
  "$CONTROL_ROOT/application/tests/test_joint_qdesn_gaussian_mixture_final_mcmc_score_v1.R" \
  >"$LOG_ROOT/focused_test.log" 2>&1
run_r "${CPUS[0]}" \
  "$CONTROL_ROOT/application/tests/test_joint_qdesn_gaussian_mixture_final_mcmc_score_v1_source_guard.R" \
  >"$LOG_ROOT/source_guard_test.log" 2>&1
run_r "${CPUS[0]}" "$DRIVER" prepare "$CONTROL_ROOT" "$SCIENTIFIC_ROOT" \
  "$FINAL_VB_ROOT" "$RUNTIME_ROOT" >"$LOG_ROOT/prepare.log" 2>&1

printf 'recorded_at_utc,cpu_list,selected_physical_cores,reserved_physical_cores,data_free_gib,memory_available_gib,scientific_head,final_vb_head,control_head\n' \
  > "$RUNTIME_ROOT/capacity_receipt.csv"
printf '%s,"%s","%s",%d,%d,%d,%s,%s,%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  "$CPU_LIST" "${SELECTED_CORES[*]}" "$reserved" "$free_gib" "$available_gib" \
  "$REQUIRED_SCIENTIFIC_HEAD" "$REQUIRED_FINAL_VB_HEAD" "$CONTROL_HEAD" \
  >> "$RUNTIME_ROOT/capacity_receipt.csv"

run_workers mcmc mcmc 12 7 8 9 10 11 12 1 2 3 4 5 6
run_r "${CPUS[0]}" "$DRIVER" finalize_mcmc "$CONTROL_ROOT" "$RUNTIME_ROOT" \
  >"$LOG_ROOT/mcmc_finalizer.log" 2>&1
run_workers oracle oracle 8
run_r "${CPUS[0]}" "$DRIVER" finalize_oracle "$CONTROL_ROOT" "$RUNTIME_ROOT" \
  >"$LOG_ROOT/oracle_finalizer.log" 2>&1
run_workers score score 8
run_r "${CPUS[0]}" "$DRIVER" finalize_score "$CONTROL_ROOT" "$RUNTIME_ROOT" \
  >"$LOG_ROOT/score_finalizer.log" 2>&1
run_r "${CPUS[0]}" "$DRIVER" status "$CONTROL_ROOT" "$RUNTIME_ROOT" \
  >"$LOG_ROOT/final_health.log" 2>&1

echo "Gaussian-mixture final VB/MCMC predictive-mixture score packet closed."
echo "Scenario and article promotion remain blocked for explicit scientific review."
