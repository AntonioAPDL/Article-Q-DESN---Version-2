#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 3 ]]; then
  echo "Usage: $0 SOURCE_CAMPAIGN_ROOT PREDECESSOR_ROOT RUNTIME_ROOT" >&2
  exit 2
fi

SOURCE_ROOT=$1
PREDECESSOR_ROOT=$2
ROOT=$3
SCENARIO_ROOT="$ROOT/scenarios/gaussian_mixture_bridge"
R_BIN=${R_BIN:-/data/jaguir26/local/opt/R/4.6.0/bin/Rscript}
CPU_LIST=${CPU_LIST:-}
REPO_ROOT=$(git rev-parse --show-toplevel)
cd "$REPO_ROOT"

[[ $(hostname -f) == muscat.be.ucsc.edu ]] || {
  echo "This Gaussian-mixture R1A launch is authorized only on Muscat." >&2
  exit 2
}
[[ -x $R_BIN ]] || { echo "Pinned R is unavailable: $R_BIN" >&2; exit 2; }
"$R_BIN" --version 2>&1 | head -1 | grep -q 'version 4.6.0' || {
  echo "The Gaussian-mixture R1A launch requires R 4.6.0." >&2
  exit 2
}
[[ -z $(git status --porcelain --untracked-files=all) ]] || {
  echo "Execution worktree must be clean." >&2; exit 2;
}
branch=$(git branch --show-current)
[[ $branch == work/joint-qdesn-gaussian-mixture-r1a-v1-20261206 ]] || {
  echo "Unexpected execution branch: $branch" >&2; exit 2;
}
upstream=$(git rev-parse --abbrev-ref '@{upstream}' 2>/dev/null || true)
[[ -n $upstream ]] || { echo "Execution branch must track an upstream." >&2; exit 2; }
[[ $(git rev-list --left-right --count "$upstream...HEAD") == $'0\t0' ]] || {
  echo "Execution branch is not synchronized with upstream." >&2; exit 2;
}

declare -A CORE_CPUS=()
declare -A CPU_TO_CORE=()
while IFS=, read -r cpu core socket online; do
  [[ $cpu =~ ^# ]] && continue
  [[ $online == Y ]] || continue
  key="${socket}:${core}"
  CORE_CPUS[$key]="${CORE_CPUS[$key]:-}${CORE_CPUS[$key]:+,}${cpu}"
  CPU_TO_CORE[$cpu]=$key
done < <(lscpu -p=CPU,CORE,SOCKET,ONLINE)

declare -A OCCUPIED=()
while read -r psr pcpu comm; do
  [[ -n ${CPU_TO_CORE[$psr]:-} ]] || continue
  awk -v x="$pcpu" 'BEGIN { exit !(x + 0 >= 20) }' || continue
  [[ $comm =~ ^(R|Rscript|python|python3)$ ]] || continue
  OCCUPIED[${CPU_TO_CORE[$psr]}]=1
done < <(ps -eLo psr=,pcpu=,comm=)

mapfile -t FREE_KEYS < <(for key in "${!CORE_CPUS[@]}"; do
  [[ -z ${OCCUPIED[$key]:-} ]] && printf '%s\n' "$key"
done | sort -t: -k1,1n -k2,2n)
free_physical=${#FREE_KEYS[@]}
(( free_physical >= 9 )) || {
  echo "Capacity blocked: fewer than nine free physical cores; eight must remain reserved." >&2
  exit 3
}

if [[ -z $CPU_LIST ]]; then
  worker_count=$((free_physical - 8))
  (( worker_count > 15 )) && worker_count=15
  CPUS=()
  for key in "${FREE_KEYS[@]:0:worker_count}"; do
    IFS=',' read -r representative _ <<< "${CORE_CPUS[$key]}"
    CPUS+=("$representative")
  done
  CPU_LIST=$(IFS=,; echo "${CPUS[*]}")
else
  IFS=',' read -r -a CPUS <<< "$CPU_LIST"
fi
(( ${#CPUS[@]} >= 1 && ${#CPUS[@]} <= 15 )) || {
  echo "The launch requires 1-15 physical-core CPU IDs." >&2; exit 2;
}
[[ $(printf '%s\n' "${CPUS[@]}" | sort -u | wc -l) -eq ${#CPUS[@]} ]] || {
  echo "CPU_LIST contains duplicates." >&2; exit 2;
}
declare -A SELECTED_CORES=()
for cpu in "${CPUS[@]}"; do
  [[ $cpu =~ ^[0-9]+$ && -n ${CPU_TO_CORE[$cpu]:-} ]] || {
    echo "Invalid or offline CPU ID: $cpu" >&2; exit 2;
  }
  key=${CPU_TO_CORE[$cpu]}
  [[ -z ${SELECTED_CORES[$key]:-} ]] || {
    echo "CPU $cpu shares physical core $key with another selected CPU." >&2; exit 2;
  }
  [[ -z ${OCCUPIED[$key]:-} ]] || {
    echo "CPU $cpu or its sibling is occupied by a compute process." >&2; exit 3;
  }
  SELECTED_CORES[$key]=1
done
reserved_after_launch=$((free_physical - ${#CPUS[@]}))
(( reserved_after_launch >= 8 )) || {
  echo "Capacity blocked: launch would reserve fewer than eight free physical cores." >&2
  exit 3
}

free_gib=$(df -BG --output=avail /data | tail -1 | tr -dc '0-9')
available_gib=$(awk '/MemAvailable/ {printf "%d", $2/1024/1024}' /proc/meminfo)
(( free_gib >= 80 )) || { echo "/data free space is below 80 GiB." >&2; exit 3; }
(( available_gib >= 128 )) || { echo "Available memory is below 128 GiB." >&2; exit 3; }

"$R_BIN" application/tests/test_joint_qdesn_gaussian_mixture_r1a_v1.R
"$R_BIN" application/tests/test_joint_qdesn_gaussian_mixture_r1a_v1_source_guard.R
"$R_BIN" application/scripts/prepare_joint_qdesn_gaussian_mixture_r1a_v1.R \
  "$SOURCE_ROOT" "$PREDECESSOR_ROOT" "$ROOT"

lock="$ROOT/.gaussian_mixture_r1a_launch_lock"
mkdir "$lock" 2>/dev/null || {
  echo "Gaussian-mixture R1A launch lock already exists." >&2; exit 2;
}
trap 'rmdir "$lock" 2>/dev/null || true' EXIT
orchestration="$SCENARIO_ROOT/orchestration/gaussian_mixture_r1a"
mkdir -p "$orchestration"
printf '%s\n' 'recorded_at_utc,stage,cpu_list,physical_workers,free_physical_before,reserved_free_physical_cores,data_free_gib,memory_available_gib,git_head,branch,upstream' \
  > "$SCENARIO_ROOT/r1a_capacity_receipt.csv"
printf '%s,gaussian_mixture_r1a,"%s",%d,%d,%d,%d,%d,%s,%s,%s\n' \
  "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$CPU_LIST" "${#CPUS[@]}" \
  "$free_physical" "$reserved_after_launch" "$free_gib" "$available_gib" \
  "$(git rev-parse HEAD)" "$branch" "$upstream" \
  >> "$SCENARIO_ROOT/r1a_capacity_receipt.csv"

run_stage() {
  local stage=$1
  local worker_script=application/scripts/run_joint_qdesn_all_scenario_operator_aligned_v1_ridge.R
  [[ $stage == oracle ]] && worker_script=application/scripts/run_joint_qdesn_all_scenario_operator_aligned_v1_oracle.R
  local marker="$orchestration/${stage}_WORKER_FAILURE"
  rm -f "$marker"
  mapfile -t IDS < <("$R_BIN" -e '
    source("application/scripts/_joint_qdesn_gaussian_mixture_r1a_v1_bootstrap.R")
    args <- commandArgs(TRUE); scenario_root <- normalizePath(args[[1L]])
    stage <- args[[2L]]; spec <- app_joint_aoa_stage_spec(stage)
    app_joint_aoa_verify_plan(scenario_root, stage)
    plan <- app_read_csv(file.path(scenario_root, spec[["plan"]]))
    ids <- plan[[spec[["id"]]]]
    dirs <- vapply(ids, function(id) app_joint_aoa_worker_dir(scenario_root,
      stage, id), character(1L))
    expected_head <- app_joint_shared_git_state()$head[[1L]]
    expected_plan <- readLines(file.path(scenario_root,
      paste0(stage, "_plan.sha256")), warn = FALSE)[[1L]]
    reusable <- vapply(dirs, app_joint_aoa_worker_reusable, logical(1L),
      expected_head = expected_head, expected_plan = expected_plan)
    pending <- ids[!reusable]
    if (length(pending)) cat(pending, sep = "\n")
  ' "$SCENARIO_ROOT" "$stage")
  (( ${#IDS[@]} > 0 )) || return 0
  local fifo="$orchestration/${stage}_cpu_fifo"
  rm -f "$fifo"; mkfifo "$fifo"; exec 9<>"$fifo"; rm -f "$fifo"
  for cpu in "${CPUS[@]}"; do printf '%s\n' "$cpu" >&9; done
  for worker_id in "${IDS[@]}"; do
    IFS= read -r cpu <&9
    {
      log="$orchestration/${stage}_worker_$(printf '%05d' "$worker_id").log"
      if ! taskset -c "$cpu" nice -n 10 env OMP_NUM_THREADS=1 \
        OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 BLIS_NUM_THREADS=1 \
        VECLIB_MAXIMUM_THREADS=1 "$R_BIN" "$worker_script" \
        "$SCENARIO_ROOT" "$stage" "$worker_id" >"$log" 2>&1; then
        touch "$marker"
      fi
      printf '%s\n' "$cpu" >&9
    } &
  done
  wait
  exec 9>&-
  [[ ! -f $marker ]]
}

status=0
run_stage oracle || status=1
if (( status == 0 )); then
  "$R_BIN" application/scripts/finalize_joint_qdesn_all_scenario_operator_aligned_v1_oracles.R \
    "$SCENARIO_ROOT" >"$orchestration/oracle_finalizer.log" 2>&1 || status=1
fi
if (( status == 0 )); then run_stage r1a_baseline || status=1; fi
if (( status == 0 )); then
  "$R_BIN" application/scripts/finalize_joint_qdesn_all_scenario_operator_aligned_v1_r1a_baseline.R \
    "$SCENARIO_ROOT" >"$orchestration/r1a_baseline_finalizer.log" 2>&1 || status=1
fi
if (( status == 0 )); then run_stage r1a || status=1; fi
if (( status == 0 )); then
  "$R_BIN" application/scripts/finalize_joint_qdesn_all_scenario_operator_aligned_v1_r1a.R \
    "$SCENARIO_ROOT" >"$orchestration/r1a_finalizer.log" 2>&1 || status=1
fi
"$R_BIN" application/scripts/status_joint_qdesn_gaussian_mixture_r1a_v1.R \
  "$ROOT" >"$orchestration/final_health.log" 2>&1 || status=1
printf '%s\n' "$status" > "$orchestration/exit_status.txt"
exit "$status"
