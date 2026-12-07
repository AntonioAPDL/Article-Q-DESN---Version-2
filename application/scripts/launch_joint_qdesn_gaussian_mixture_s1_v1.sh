#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 4 ]]; then
  echo "Usage: $0 MODE RUNTIME_ROOT SOURCE_ROOT SCIENTIFIC_WORKTREE" >&2
  echo "MODE must be oracle, sentinel, or full." >&2
  exit 2
fi

MODE=$1
ROOT=$2
SOURCE_ROOT=$3
SCIENTIFIC_WORKTREE=$4
case "$MODE" in oracle|sentinel|full) ;; *) echo "MODE must be oracle, sentinel, or full." >&2; exit 2 ;; esac

CPU_LIST=${CPU_LIST:-}
R_BIN=${R_BIN:-/data/jaguir26/local/opt/R/4.6.0/bin/Rscript}
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
CONTROL_ROOT=$(git -C "$SCRIPT_DIR/../.." rev-parse --show-toplevel)
CONTROL_CONFIG="$CONTROL_ROOT/application/config/joint_qdesn_gaussian_mixture_s1_v1_execution.csv"
CONTROL_HEAD=$(git -C "$CONTROL_ROOT" rev-parse HEAD)
CONTROL_BRANCH=$(git -C "$CONTROL_ROOT" branch --show-current)

value() { awk -F, -v name="$1" 'NR > 1 && $2 == name {print $3}' "$CONTROL_CONFIG"; }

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
  echo "Gaussian-mixture S1 is authorized only on muscat.be.ucsc.edu." >&2; exit 2;
}
[[ -x $R_BIN ]] || { echo "Pinned R is unavailable: $R_BIN" >&2; exit 2; }
"$R_BIN" --version 2>&1 | head -1 | grep -q "version $PINNED_R" || {
  echo "Gaussian-mixture S1 requires R $PINNED_R." >&2; exit 2;
}
[[ -n $CPU_LIST ]] || { echo "CPU_LIST is required." >&2; exit 2; }
IFS=',' read -r -a CPUS <<< "$CPU_LIST"
(( ${#CPUS[@]} >= 1 && ${#CPUS[@]} <= MAX_WORKERS )) || {
  echo "Gaussian-mixture S1 requires 1-$MAX_WORKERS reviewed physical CPU IDs." >&2; exit 2;
}
if [[ $MODE == sentinel && ${#CPUS[@]} -ne 1 ]]; then
  echo "The S1 production sentinel requires exactly one CPU." >&2; exit 2;
fi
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
    echo "CPU $cpu shares a physical core with CPU ${PHYSICAL[$topology]}." >&2; exit 2;
  }
  PHYSICAL[$topology]=$cpu
  assert_cpu_free "$cpu"
done

[[ -z $(git -C "$CONTROL_ROOT" status --porcelain) ]] || {
  echo "Control worktree must be clean." >&2; exit 2;
}
git -C "$CONTROL_ROOT" merge-base --is-ancestor "$CONTROL_PARENT" "$CONTROL_HEAD" || {
  echo "Control branch does not descend from the frozen T1 closeout." >&2; exit 2;
}
CONTROL_UPSTREAM=$(git -C "$CONTROL_ROOT" rev-parse --abbrev-ref '@{upstream}' 2>/dev/null || true)
[[ -n $CONTROL_BRANCH && -n $CONTROL_UPSTREAM ]] || {
  echo "Control branch must track an upstream." >&2; exit 2;
}
[[ $CONTROL_BRANCH == "$REQUIRED_CONTROL_BRANCH" ]] || {
  echo "Control branch is not the authorized Gaussian-mixture S1 branch." >&2; exit 2;
}
[[ $(git -C "$CONTROL_ROOT" rev-list --left-right --count "$CONTROL_UPSTREAM...HEAD") == $'0\t0' ]] || {
  echo "Control branch is not synchronized with upstream." >&2; exit 2;
}

SCIENTIFIC_WORKTREE=$(realpath "$SCIENTIFIC_WORKTREE")
[[ $(git -C "$SCIENTIFIC_WORKTREE" rev-parse HEAD) == "$REQUIRED_HEAD" ]] || {
  echo "Scientific worktree is not at the frozen scorer commit." >&2; exit 2;
}
[[ $(git -C "$SCIENTIFIC_WORKTREE" branch --show-current) == "$REQUIRED_BRANCH" ]] || {
  echo "Scientific worktree branch is not the frozen scorer branch." >&2; exit 2;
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
[[ -f $SCENARIO_ROOT/t1_final_manifest.csv &&
   -f $SCENARIO_ROOT/s1_challenger_plan.csv &&
   -f $SCENARIO_ROOT/s1_fixture_manifest.csv &&
   -f $SOURCE_SCENARIO/frozen_execution_contract.csv &&
   -f $SOURCE_ROOT/frozen_contract.csv &&
   -f $SOURCE_ROOT/stronger_window_base_contract.csv ]] || {
  echo "Frozen T1 closeout, S1 plans, or immutable source contracts are absent." >&2; exit 2;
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
  echo "Launch would leave only $reserved free physical cores; $MIN_RESERVED are required." >&2
  exit 2
}

lock="$SCENARIO_ROOT/.gaussian_mixture_s1_launch_lock"
mkdir "$lock" 2>/dev/null || { echo "Gaussian-mixture S1 launch lock exists." >&2; exit 2; }
trap 'rmdir "$lock" 2>/dev/null || true' EXIT

(
  cd "$SCIENTIFIC_WORKTREE"
  "$R_BIN" "$CONTROL_ROOT/application/scripts/check_joint_qdesn_gaussian_mixture_s1_v1.R" \
    "$ROOT" "$SOURCE_ROOT" "$CONTROL_ROOT"
)
for cpu in "${CPUS[@]}"; do assert_cpu_free "$cpu"; done

orchestration="$SCENARIO_ROOT/orchestration/gaussian_mixture_s1"
mkdir -p "$orchestration"
printf 'recorded_at_utc,mode,cpu_list,physical_workers,reserved_free_physical_cores,data_free_gib,memory_available_gib,scientific_head,scientific_branch,control_head,control_branch,control_upstream\n' \
  > "$SCENARIO_ROOT/gaussian_mixture_s1_${MODE}_capacity_receipt.csv"
printf '%s,%s,"%s",%d,%d,%d,%d,%s,%s,%s,%s,%s\n' \
  "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$MODE" "$CPU_LIST" "${#CPUS[@]}" "$reserved" \
  "$free_gib" "$available_gib" "$REQUIRED_HEAD" "$REQUIRED_BRANCH" \
  "$CONTROL_HEAD" "$CONTROL_BRANCH" "$CONTROL_UPSTREAM" \
  >> "$SCENARIO_ROOT/gaussian_mixture_s1_${MODE}_capacity_receipt.csv"

run_one() {
  local stage=$1 worker_id=$2 cpu=$3
  local log="$orchestration/${stage}_worker_$(printf '%05d' "$worker_id").log"
  cd "$SCIENTIFIC_WORKTREE"
  taskset -c "$cpu" nice -n 10 \
    env OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 \
    BLIS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 NUMEXPR_NUM_THREADS=1 \
    JOINT_GAUSSIAN_MIXTURE_S1_CONTROL_HEAD="$CONTROL_HEAD" \
    "$R_BIN" "$CONTROL_ROOT/application/scripts/run_joint_qdesn_gaussian_mixture_s1_v1.R" \
    "$ROOT" "$SOURCE_ROOT" "$CONTROL_ROOT" "$stage" "$worker_id" >"$log" 2>&1
}

run_ids() {
  local stage=$1; shift
  local ids=("$@") marker="$orchestration/${stage^^}_WORKER_FAILURE"
  rm -f "$marker"
  if (( ${#ids[@]} > 0 )); then
    local fifo="$orchestration/${stage}_cpu_fifo"
    rm -f "$fifo"; mkfifo "$fifo"; exec 9<>"$fifo"; rm -f "$fifo"
    for cpu in "${CPUS[@]}"; do printf '%s\n' "$cpu" >&9; done
    for worker_id in "${ids[@]}"; do
      IFS= read -r cpu <&9
      { if ! run_one "$stage" "$worker_id" "$cpu"; then touch "$marker"; fi
        printf '%s\n' "$cpu" >&9; } &
    done
    wait; exec 9>&-
  fi
  [[ ! -f $marker ]]
}

if [[ $MODE == oracle ]]; then
  (
    cd "$SCIENTIFIC_WORKTREE"
    "$R_BIN" "$CONTROL_ROOT/application/scripts/prepare_joint_qdesn_gaussian_mixture_s1_v1.R" \
      "$ROOT" "$SOURCE_ROOT" "$CONTROL_ROOT"
  ) >"$orchestration/oracle_prepare.log" 2>&1
  mapfile -t IDS < <(
    cd "$SCIENTIFIC_WORKTREE"
    "$R_BIN" -e '
      args <- commandArgs(TRUE); control_root <- normalizePath(args[[2]],mustWork=TRUE)
      source(file.path(control_root,"application","scripts","_joint_qdesn_gaussian_mixture_s1_v1_bootstrap.R"))
      contract <- app_joint_gaussian_mixture_s1_read_contract(control_root)
      scenario <- app_joint_gaussian_mixture_s1_scenario_root(args[[1]],contract)
      plan <- app_read_csv(file.path(scenario,"s1_oracle_worker_plan.csv"))
      state <- app_joint_gaussian_mixture_s1_control_state(control_root); hash <- app_joint_gaussian_mixture_s1_plan_hash(scenario,"s1_oracle")
      dirs <- vapply(plan$s1_oracle_worker_id,function(id) app_joint_gaussian_mixture_s1_oracle_worker_dir(scenario,id),character(1))
      ok <- vapply(dirs,app_joint_gaussian_mixture_s1_artifact_reusable,logical(1),scientific_head=args[[3]],plan_sha256=hash,
        control_head=args[[4]],control_module_sha256=state$module_sha256,required="origin_marginal_oracle.rds")
      if(any(!ok)) cat(plan$s1_oracle_worker_id[!ok],sep="\n")
    ' "$ROOT" "$CONTROL_ROOT" "$REQUIRED_HEAD" "$CONTROL_HEAD"
  )
  run_ids oracle "${IDS[@]}"
  (
    cd "$SCIENTIFIC_WORKTREE"
    JOINT_GAUSSIAN_MIXTURE_S1_CONTROL_HEAD="$CONTROL_HEAD" \
      "$R_BIN" "$CONTROL_ROOT/application/scripts/finalize_joint_qdesn_gaussian_mixture_s1_v1.R" \
      "$ROOT" "$SOURCE_ROOT" "$CONTROL_ROOT" oracle
  ) >"$orchestration/oracle_finalizer.log" 2>&1
  exit 0
fi

[[ -f $SCENARIO_ROOT/s1_oracle_final_manifest.csv ]] || {
  echo "A complete S1 oracle bank is required before model fitting." >&2; exit 2;
}

sentinel_id=$(
  cd "$SCIENTIFIC_WORKTREE"
  "$R_BIN" -e '
    x <- read.csv(file.path(commandArgs(TRUE)[[1]],"scenarios","gaussian_mixture_bridge","s1_worker_plan.csv"),stringsAsFactors=FALSE,check.names=FALSE)
    keep <- x$qualification_role=="authority" & x$replicate_id==min(x$replicate_id)
    stopifnot(sum(keep)==1); cat(x$s1_worker_id[keep])
  ' "$ROOT"
)

if [[ $MODE == sentinel ]]; then
  run_one s1 "$sentinel_id" "${CPUS[0]}"
  (
    cd "$SCIENTIFIC_WORKTREE"
    JOINT_GAUSSIAN_MIXTURE_S1_CONTROL_HEAD="$CONTROL_HEAD" "$R_BIN" -e '
      args <- commandArgs(TRUE); control_root <- normalizePath(args[[2]],mustWork=TRUE)
      source(file.path(control_root,"application","scripts","_joint_qdesn_gaussian_mixture_s1_v1_bootstrap.R"))
      contract <- app_joint_gaussian_mixture_s1_read_contract(control_root)
      scenario <- app_joint_gaussian_mixture_s1_scenario_root(args[[1]],contract)
      id <- as.integer(args[[3]])
      state <- app_joint_gaussian_mixture_s1_control_state(control_root)
      hash <- app_joint_gaussian_mixture_s1_plan_hash(scenario,"s1"); directory <- app_joint_gaussian_mixture_s1_worker_dir(scenario,id)
      stopifnot(app_joint_gaussian_mixture_s1_artifact_reusable(directory,contract$scientific_head,hash,state$head,state$module_sha256,"detail.csv"))
      summary <- app_read_csv(file.path(directory,"summary.csv"))
      stopifnot(summary$status=="completed",app_as_bool_vec(summary$hard_functional_pass),summary$protected_rows_loaded==0,
        is.finite(summary$canonical_three_level_dgp_expected_quantile_score),summary$feedback_policy==contract$feedback_policy,
        summary$qualification_role=="authority")
      write.csv(data.frame(status="S1_SENTINEL_PASS",worker_id=id,control_head=state$head,
        control_module_sha256=state$module_sha256,worker_manifest_sha256=app_sha256_file(file.path(directory,"artifact_manifest.csv"))),
        file.path(scenario,"s1_sentinel_receipt.csv"),row.names=FALSE)
    ' "$ROOT" "$CONTROL_ROOT" "$sentinel_id"
  )
  exit 0
fi

[[ -f $SCENARIO_ROOT/s1_sentinel_receipt.csv ]] || {
  echo "A passing S1 authority sentinel is required before the full launch." >&2; exit 2;
}
(
  cd "$SCIENTIFIC_WORKTREE"
  JOINT_GAUSSIAN_MIXTURE_S1_CONTROL_HEAD="$CONTROL_HEAD" "$R_BIN" -e '
    args <- commandArgs(TRUE); control_root <- normalizePath(args[[2]],mustWork=TRUE)
    source(file.path(control_root,"application","scripts","_joint_qdesn_gaussian_mixture_s1_v1_bootstrap.R"))
    contract <- app_joint_gaussian_mixture_s1_read_contract(control_root)
    scenario <- app_joint_gaussian_mixture_s1_scenario_root(args[[1]],contract)
    receipt <- app_read_csv(file.path(scenario,"s1_sentinel_receipt.csv"))
    state <- app_joint_gaussian_mixture_s1_control_state(control_root)
    hash <- app_joint_gaussian_mixture_s1_plan_hash(scenario,"s1")
    stopifnot(nrow(receipt)==1L,receipt$status=="S1_SENTINEL_PASS",
      receipt$control_head==state$head,receipt$control_module_sha256==state$module_sha256,
      app_joint_gaussian_mixture_s1_artifact_reusable(
        app_joint_gaussian_mixture_s1_worker_dir(scenario,receipt$worker_id),
        contract$scientific_head,hash,state$head,state$module_sha256,"detail.csv"))
  ' "$ROOT" "$CONTROL_ROOT"
) || { echo "The S1 authority sentinel is stale or incompatible." >&2; exit 2; }
mapfile -t IDS < <(
  cd "$SCIENTIFIC_WORKTREE"
  "$R_BIN" -e '
    args <- commandArgs(TRUE); control_root <- normalizePath(args[[2]],mustWork=TRUE)
    source(file.path(control_root,"application","scripts","_joint_qdesn_gaussian_mixture_s1_v1_bootstrap.R"))
    contract <- app_joint_gaussian_mixture_s1_read_contract(control_root)
    scenario <- app_joint_gaussian_mixture_s1_scenario_root(args[[1]],contract)
    plan <- app_read_csv(file.path(scenario,"s1_worker_plan.csv"))
    state <- app_joint_gaussian_mixture_s1_control_state(control_root); hash <- app_joint_gaussian_mixture_s1_plan_hash(scenario,"s1")
    dirs <- vapply(plan$s1_worker_id,function(id) app_joint_gaussian_mixture_s1_worker_dir(scenario,id),character(1))
    ok <- vapply(dirs,app_joint_gaussian_mixture_s1_artifact_reusable,logical(1),scientific_head=args[[3]],plan_sha256=hash,
      control_head=args[[4]],control_module_sha256=state$module_sha256,required="detail.csv")
    if(any(!ok)) cat(plan$s1_worker_id[!ok],sep="\n")
  ' "$ROOT" "$CONTROL_ROOT" "$REQUIRED_HEAD" "$CONTROL_HEAD"
)
run_ids s1 "${IDS[@]}"
status=0
(
  cd "$SCIENTIFIC_WORKTREE"
  JOINT_GAUSSIAN_MIXTURE_S1_CONTROL_HEAD="$CONTROL_HEAD" \
    "$R_BIN" "$CONTROL_ROOT/application/scripts/finalize_joint_qdesn_gaussian_mixture_s1_v1.R" \
    "$ROOT" "$SOURCE_ROOT" "$CONTROL_ROOT" s1
) >"$orchestration/s1_finalizer.log" 2>&1 || status=1
(
  cd "$SCIENTIFIC_WORKTREE"
  "$R_BIN" "$CONTROL_ROOT/application/scripts/status_joint_qdesn_gaussian_mixture_s1_v1.R" \
    "$ROOT" "$SOURCE_ROOT" "$CONTROL_ROOT"
) >"$orchestration/final_health.log" 2>&1 || status=1
printf '%s\n' "$status" >"$orchestration/exit_status.txt"
exit "$status"
