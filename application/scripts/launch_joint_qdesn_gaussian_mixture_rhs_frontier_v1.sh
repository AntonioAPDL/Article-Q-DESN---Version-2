#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 4 ]]; then
  echo "Usage: $0 STAGE RUNTIME_ROOT SOURCE_ROOT SCIENTIFIC_WORKTREE" >&2
  exit 2
fi

STAGE=$1
RUNTIME_ROOT=$2
SOURCE_ROOT=$3
SCIENTIFIC_WORKTREE=$4
case "$STAGE" in f1|f2|f3) ;; *) echo "STAGE must be f1, f2, or f3." >&2; exit 2 ;; esac

CPU_LIST=${CPU_LIST:-}
R_BIN=${R_BIN:-/data/jaguir26/local/opt/R/4.6.0/bin/Rscript}
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
CONTROL_ROOT=$(git -C "$SCRIPT_DIR/../.." rev-parse --show-toplevel)
CONTROL_CONFIG="$CONTROL_ROOT/application/config/joint_qdesn_gaussian_mixture_rhs_frontier_v1_execution.csv"
CONTROL_HEAD=$(git -C "$CONTROL_ROOT" rev-parse HEAD)
CONTROL_BRANCH=$(git -C "$CONTROL_ROOT" branch --show-current)

value() {
  awk -F, -v name="$1" 'NR > 1 && $2 == name {print $3}' "$CONTROL_CONFIG"
}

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
  echo "Gaussian-mixture RHS frontier is authorized only on muscat.be.ucsc.edu." >&2; exit 2;
}
[[ -x $R_BIN ]] || { echo "Pinned R is unavailable: $R_BIN" >&2; exit 2; }
"$R_BIN" --version 2>&1 | head -1 | grep -q "version $PINNED_R" || {
  echo "Gaussian-mixture RHS frontier requires R $PINNED_R." >&2; exit 2;
}
[[ -n $CPU_LIST ]] || { echo "CPU_LIST is required." >&2; exit 2; }
IFS=',' read -r -a CPUS <<< "$CPU_LIST"
(( ${#CPUS[@]} >= 1 && ${#CPUS[@]} <= MAX_WORKERS )) || {
  echo "RHS frontier requires 1-$MAX_WORKERS reviewed physical CPU IDs." >&2; exit 2;
}
[[ $(printf '%s\n' "${CPUS[@]}" | sort -u | wc -l) -eq ${#CPUS[@]} ]] || {
  echo "CPU_LIST contains duplicates." >&2; exit 2;
}

declare -A PHYSICAL=()
assert_cpu_free() {
  local cpu=$1 topology siblings
  topology=$(lscpu -p=CPU,CORE,SOCKET,ONLINE | awk -F, -v cpu="$cpu" \
    '$1==cpu && $4=="Y" {print $2 ":" $3}')
  siblings=$(lscpu -p=CPU,CORE,SOCKET,ONLINE | awk -F, -v topology="$topology" \
    '$4=="Y" && ($2 ":" $3)==topology {print $1}' | paste -sd, -)
  if ps -eo psr=,pcpu=,comm= | awk -v siblings="$siblings" '
      BEGIN {n=split(siblings, ids, ","); for (i=1; i<=n; i++) selected[ids[i]]=1}
      selected[$1] && $2+0>=20 && $3 ~ /^(R|Rscript|python|python3)$/ {found=1}
      END {exit !found}'; then
    echo "Physical core for CPU $cpu (logical CPUs $siblings) is occupied." >&2; exit 2;
  fi
}
for cpu in "${CPUS[@]}"; do
  [[ $cpu =~ ^[0-9]+$ ]] || { echo "Invalid CPU ID: $cpu" >&2; exit 2; }
  topology=$(lscpu -p=CPU,CORE,SOCKET,ONLINE | awk -F, -v cpu="$cpu" \
    '$1==cpu && $4=="Y" {print $2 ":" $3}')
  [[ -n $topology ]] || { echo "Cannot inspect CPU $cpu." >&2; exit 2; }
  [[ -z ${PHYSICAL[$topology]:-} ]] || {
    echo "CPU $cpu shares a physical core with CPU ${PHYSICAL[$topology]}." >&2; exit 2;
  }
  PHYSICAL[$topology]=$cpu
  assert_cpu_free "$cpu"
done

[[ -z $(git -C "$CONTROL_ROOT" status --porcelain) ]] || {
  echo "Control worktree must be clean." >&2; exit 2;
}
git -C "$CONTROL_ROOT" merge-base --is-ancestor "$CONTROL_PARENT" "$CONTROL_HEAD" || {
  echo "Control branch does not descend from the frozen Gaussian-mixture R3 closeout." >&2; exit 2;
}
CONTROL_UPSTREAM=$(git -C "$CONTROL_ROOT" rev-parse --abbrev-ref '@{upstream}' 2>/dev/null || true)
[[ -n $CONTROL_BRANCH && -n $CONTROL_UPSTREAM ]] || {
  echo "Control branch must track an upstream." >&2; exit 2;
}
[[ $CONTROL_BRANCH == "$REQUIRED_CONTROL_BRANCH" ]] || {
  echo "Control branch is not the authorized RHS frontier branch." >&2; exit 2;
}
[[ $(git -C "$CONTROL_ROOT" rev-list --left-right --count "$CONTROL_UPSTREAM...HEAD") == $'0\t0' ]] || {
  echo "Control branch is not synchronized with upstream." >&2; exit 2;
}

SCIENTIFIC_WORKTREE=$(realpath "$SCIENTIFIC_WORKTREE")
[[ $(git -C "$SCIENTIFIC_WORKTREE" rev-parse HEAD) == "$REQUIRED_HEAD" ]] || {
  echo "Scientific worktree is not at the frozen scorer commit." >&2; exit 2;
}
[[ $(git -C "$SCIENTIFIC_WORKTREE" branch --show-current) == "$REQUIRED_BRANCH" ]] || {
  echo "Scientific worktree branch is not frozen." >&2; exit 2;
}
[[ -z $(git -C "$SCIENTIFIC_WORKTREE" status --porcelain) ]] || {
  echo "Scientific worktree must be clean." >&2; exit 2;
}
SCIENTIFIC_UPSTREAM=$(git -C "$SCIENTIFIC_WORKTREE" rev-parse --abbrev-ref '@{upstream}' 2>/dev/null || true)
[[ -n $SCIENTIFIC_UPSTREAM &&
   $(git -C "$SCIENTIFIC_WORKTREE" rev-list --left-right --count "$SCIENTIFIC_UPSTREAM...HEAD") == $'0\t0' ]] || {
  echo "Scientific branch is not synchronized with upstream." >&2; exit 2;
}

resolve_inside_scientific() {
  local path=$1
  if [[ $path = /* ]]; then realpath -m "$path"; else realpath -m "$SCIENTIFIC_WORKTREE/$path"; fi
}
RUNTIME_ROOT=$(resolve_inside_scientific "$RUNTIME_ROOT")
SOURCE_ROOT=$(resolve_inside_scientific "$SOURCE_ROOT")
case "$RUNTIME_ROOT/" in "$SCIENTIFIC_WORKTREE/"*) ;; *)
  echo "Runtime root must live inside the scientific worktree." >&2; exit 2 ;; esac
case "$SOURCE_ROOT/" in "$SCIENTIFIC_WORKTREE/"*) ;; *)
  echo "Source root must live inside the scientific worktree." >&2; exit 2 ;; esac
SCENARIO_ROOT="$RUNTIME_ROOT/scenarios/gaussian_mixture_bridge"
SOURCE_SCENARIO="$SOURCE_ROOT/scenarios/gaussian_mixture_bridge"
[[ -f $SOURCE_SCENARIO/r3_final_manifest.csv ]] || {
  echo "Frozen R3 source evidence is absent." >&2; exit 2;
}

free_gib=$(df -BG --output=avail /data | tail -1 | tr -dc '0-9')
available_gib=$(awk '/MemAvailable/ {printf "%d", $2/1024/1024}' /proc/meminfo)
(( free_gib >= MIN_DATA )) || { echo "/data free space is below $MIN_DATA GiB." >&2; exit 2; }
(( available_gib >= MIN_MEMORY )) || {
  echo "Available memory is below $MIN_MEMORY GiB." >&2; exit 2;
}
physical_total=$(lscpu -p=CORE,SOCKET,ONLINE | awk -F, '$3=="Y" {seen[$1 ":" $2]=1} END {print length(seen)}')
selected_physical=$(printf '%s\n' "${!PHYSICAL[@]}" | sed '/^$/d' | sort -u)
busy_physical=$(ps -eo psr=,pcpu=,comm= | awk \
  '$2+0>=20 && $3 ~ /^(R|Rscript|python|python3)$/ {print $1}' | sort -u | \
  while read -r cpu; do lscpu -p=CPU,CORE,SOCKET,ONLINE | awk -F, -v cpu="$cpu" \
    '$1==cpu && $4=="Y" {print $2 ":" $3}'; done)
occupied_or_selected=$(printf '%s\n%s\n' "$busy_physical" "$selected_physical" | \
  sed '/^$/d' | sort -u | wc -l)
reserved=$((physical_total - occupied_or_selected))
(( reserved >= MIN_RESERVED )) || {
  echo "Launch would leave only $reserved free physical cores; $MIN_RESERVED required." >&2; exit 2;
}

mkdir -p "$SCENARIO_ROOT"
lock="$SCENARIO_ROOT/.rhsf_${STAGE}_launch_lock"
mkdir "$lock" 2>/dev/null || { echo "RHS frontier $STAGE launch lock exists." >&2; exit 2; }
trap 'rmdir "$lock" 2>/dev/null || true' EXIT

if [[ $STAGE == f1 ]]; then
  (
    cd "$SCIENTIFIC_WORKTREE"
    "$R_BIN" "$CONTROL_ROOT/application/scripts/prepare_joint_qdesn_gaussian_mixture_rhs_frontier_v1.R" \
      "$RUNTIME_ROOT" "$SOURCE_ROOT" "$CONTROL_ROOT"
  )
fi
(
  cd "$SCIENTIFIC_WORKTREE"
  "$R_BIN" "$CONTROL_ROOT/application/scripts/check_joint_qdesn_gaussian_mixture_rhs_frontier_v1.R" \
    "$RUNTIME_ROOT" "$SOURCE_ROOT" "$CONTROL_ROOT" "$STAGE"
)
for cpu in "${CPUS[@]}"; do assert_cpu_free "$cpu"; done

mkdir -p "$SCENARIO_ROOT/rhsf_${STAGE}_workers"
orchestration="$SCENARIO_ROOT/orchestration/rhs_frontier_${STAGE}"
mkdir -p "$orchestration"
printf 'recorded_at_utc,stage,cpu_list,physical_workers,reserved_free_physical_cores,data_free_gib,memory_available_gib,scientific_head,scientific_branch,control_head,control_branch,control_upstream\n' \
  > "$SCENARIO_ROOT/rhsf_${STAGE}_capacity_receipt.csv"
printf '%s,%s,"%s",%d,%d,%d,%d,%s,%s,%s,%s,%s\n' \
  "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$STAGE" "$CPU_LIST" "${#CPUS[@]}" "$reserved" \
  "$free_gib" "$available_gib" "$REQUIRED_HEAD" "$REQUIRED_BRANCH" \
  "$CONTROL_HEAD" "$CONTROL_BRANCH" "$CONTROL_UPSTREAM" \
  >> "$SCENARIO_ROOT/rhsf_${STAGE}_capacity_receipt.csv"

marker="$orchestration/${STAGE^^}_WORKER_FAILURE"
rm -f "$marker"
mapfile -t IDS < <(
  cd "$SCIENTIFIC_WORKTREE"
  "$R_BIN" -e '
    source("application/scripts/_joint_qdesn_all_scenario_operator_aligned_v1_bootstrap.R")
    a <- commandArgs(TRUE); cr <- normalizePath(a[[3]], mustWork=TRUE)
    source(file.path(cr,"application/R/joint_qdesn_gaussian_mixture_r1b_v1.R"))
    source(file.path(cr,"application/R/joint_qdesn_gaussian_mixture_local_expansion_v1.R"))
    source(file.path(cr,"application/R/joint_qdesn_gaussian_mixture_r2_v1.R"))
    source(file.path(cr,"application/R/joint_qdesn_gaussian_mixture_r3_v1.R"))
    source(file.path(cr,"application/R/joint_qdesn_gaussian_mixture_rhs_frontier_v1.R"))
    c <- app_joint_gmb_rhsf_read_contract(cr); sr <- app_joint_gmb_rhsf_scenario_root(a[[1]],c)
    stage <- a[[4]]; spec <- app_joint_gmb_rhsf_stage_spec(stage)
    p <- app_read_csv(file.path(sr,spec[["plan"]])); ph <- readLines(file.path(sr,paste0("rhsf_",stage,"_plan.sha256")),warn=FALSE)[[1]]
    cs <- app_joint_gmb_rhsf_control_state(cr)
    dirs <- vapply(p[[spec[["id"]]]],function(id)app_joint_gmb_rhsf_worker_dir(sr,stage,id),character(1))
    reuse <- vapply(dirs,app_joint_gmb_rhsf_worker_reusable,logical(1),scientific_head=a[[5]],plan_sha256=ph,control_head=a[[6]],control_module_sha256=cs$module_sha256,control_branch=a[[7]])
    pending <- p[[spec[["id"]]]][!reuse]; if(length(pending)) cat(pending,sep="\n")
  ' "$RUNTIME_ROOT" "$SOURCE_ROOT" "$CONTROL_ROOT" "$STAGE" "$REQUIRED_HEAD" \
    "$CONTROL_HEAD" "$CONTROL_BRANCH"
)

if (( ${#IDS[@]} > 0 )); then
  fifo="$orchestration/${STAGE}_cpu_fifo"
  rm -f "$fifo"; mkfifo "$fifo"; exec 9<>"$fifo"; rm -f "$fifo"
  for cpu in "${CPUS[@]}"; do printf '%s\n' "$cpu" >&9; done
  for worker_id in "${IDS[@]}"; do
    IFS= read -r cpu <&9
    {
      log="$orchestration/${STAGE}_worker_$(printf '%05d' "$worker_id").log"
      if ! cd "$SCIENTIFIC_WORKTREE" || ! taskset -c "$cpu" nice -n 10 \
        env OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 \
        BLIS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 NUMEXPR_NUM_THREADS=1 \
        JOINT_GMB_RHSF_CONTROL_HEAD="$CONTROL_HEAD" \
        JOINT_GMB_RHSF_CONTROL_BRANCH="$CONTROL_BRANCH" \
        "$R_BIN" "$CONTROL_ROOT/application/scripts/run_joint_qdesn_gaussian_mixture_rhs_frontier_v1.R" \
        "$RUNTIME_ROOT" "$SOURCE_ROOT" "$CONTROL_ROOT" "$STAGE" "$worker_id" \
        >"$log" 2>&1; then touch "$marker"; fi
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
    JOINT_GMB_RHSF_CONTROL_HEAD="$CONTROL_HEAD" \
      JOINT_GMB_RHSF_CONTROL_BRANCH="$CONTROL_BRANCH" \
      "$R_BIN" "$CONTROL_ROOT/application/scripts/finalize_joint_qdesn_gaussian_mixture_rhs_frontier_v1.R" \
      "$RUNTIME_ROOT" "$SOURCE_ROOT" "$CONTROL_ROOT" "$STAGE"
  ) >"$orchestration/${STAGE}_finalizer.log" 2>&1 || status=1
fi
(
  cd "$SCIENTIFIC_WORKTREE"
  "$R_BIN" "$CONTROL_ROOT/application/scripts/status_joint_qdesn_gaussian_mixture_rhs_frontier_v1.R" \
    "$RUNTIME_ROOT" "$CONTROL_ROOT" "$STAGE"
) >"$orchestration/final_health.log" 2>&1 || status=1
printf '%s\n' "$status" > "$orchestration/exit_status.txt"
exit "$status"
