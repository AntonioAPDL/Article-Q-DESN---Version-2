#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 3 ]]; then
  echo "Usage: $0 SOURCE_ROOT OUTPUT_ROOT CPU_LIST" >&2
  exit 64
fi
source_root=$1
output_root=$2
cpu_list=$3
repo=$(git rev-parse --show-toplevel)
cd "$repo"
rscript=/data/jaguir26/local/opt/R/4.6.0/bin/Rscript
branch=work/joint-qdesn-recursive-predictive-mixture-protected-v1-20261129

[[ $(hostname -f) == jerez.be.ucsc.edu ]] || { echo "Protected confirmation is authorized only on Jerez." >&2; exit 2; }
[[ $(git branch --show-current) == "$branch" ]] || { echo "Unexpected protected-confirmation branch." >&2; exit 2; }
[[ -z $(git status --porcelain --untracked-files=no) ]] || { echo "Tracked worktree changes block launch." >&2; exit 2; }
upstream=$(git rev-parse --abbrev-ref '@{upstream}' 2>/dev/null || true)
[[ -n $upstream && $(git rev-list --left-right --count "$upstream...HEAD") == $'0\t0' ]] || {
  echo "Protected-confirmation branch is not synchronized." >&2; exit 2;
}
[[ -x $rscript ]] || { echo "Pinned R 4.6.0 is absent." >&2; exit 2; }
"$rscript" --version 2>&1 | head -1 | grep -q 'version 4.6.0' || { echo "Pinned R 4.6.0 is required." >&2; exit 2; }
IFS=',' read -r -a cpus <<< "$cpu_list"
(( ${#cpus[@]} >= 1 && ${#cpus[@]} <= 15 )) || { echo "Use 1-15 physical CPU ids." >&2; exit 2; }
[[ $(printf '%s\n' "${cpus[@]}" | sort -u | wc -l) -eq ${#cpus[@]} ]] || { echo "CPU ids must be distinct." >&2; exit 2; }
declare -A physical=()
for cpu in "${cpus[@]}"; do
  [[ $cpu =~ ^[0-9]+$ ]] || { echo "Invalid CPU id: $cpu" >&2; exit 2; }
  topo=$(lscpu -p=CPU,CORE,SOCKET,ONLINE | awk -F, -v cpu="$cpu" '$1==cpu && $4=="Y" {print $2 ":" $3}')
  [[ -n $topo && -z ${physical[$topo]:-} ]] || { echo "CPU topology is duplicated or unavailable: $cpu" >&2; exit 2; }
  physical[$topo]=$cpu
done
free_gib=$(df -BG --output=avail /data | tail -1 | tr -dc '0-9')
available_gib=$(awk '/MemAvailable/ {printf "%d", $2/1024/1024}' /proc/meminfo)
(( free_gib >= 80 )) || { echo "Jerez free space is below 80 GiB." >&2; exit 2; }
(( available_gib >= 128 )) || { echo "Jerez available memory is below 128 GiB." >&2; exit 2; }
active=$(ps -u "$USER" -o comm=,args= | awk '$1 ~ /^R/ && tolower($0) ~ /(joint_qdesn|glofas|pricefm)/ {print}')
[[ -z $active ]] || { echo "Another scientific R process is active:" >&2; printf '%s\n' "$active" >&2; exit 2; }

"$rscript" application/tests/test_joint_qdesn_recursive_predictive_mixture_protected_v1.R
if [[ ! -f $output_root/launch_readiness.csv ]]; then
  "$rscript" application/scripts/prepare_joint_qdesn_recursive_predictive_mixture_protected_v1.R \
    --source_root "$source_root" --root "$output_root"
fi
mkdir -p "$output_root/orchestration"
printf 'recorded_at_utc,cpu_list,physical_workers,data_free_gib,memory_available_gib,git_head\n' > "$output_root/capacity_receipt.csv"
printf '%s,"%s",%d,%d,%d,%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$cpu_list" "${#cpus[@]}" \
  "$free_gib" "$available_gib" "$(git rev-parse HEAD)" >> "$output_root/capacity_receipt.csv"

run_stage() {
  local stage=$1 plan=$2
  local stage_dir="$output_root/orchestration/$stage"
  mkdir -p "$stage_dir"
  rm -f "$stage_dir/WORKER_FAILURE"
  mapfile -t ids < <("$rscript" -e 'x <- read.csv(commandArgs(TRUE)[1], check.names=FALSE); cat(x$worker_id, sep="\n")' "$output_root/$plan")
  local fifo="$stage_dir/cpu_fifo"
  rm -f "$fifo"; mkfifo "$fifo"; exec 9<>"$fifo"; rm -f "$fifo"
  for cpu in "${cpus[@]}"; do printf '%s\n' "$cpu" >&9; done
  for id in "${ids[@]}"; do
    IFS= read -r cpu <&9
    {
      log="$stage_dir/worker_$(printf '%05d' "$id").log"
      if ! taskset -c "$cpu" nice -n 10 env OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 \
        MKL_NUM_THREADS=1 BLIS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 NUMEXPR_NUM_THREADS=1 \
        "$rscript" application/scripts/run_joint_qdesn_recursive_predictive_mixture_protected_v1_worker.R \
        --root "$output_root" --stage "$stage" --worker_id "$id" >"$log" 2>&1; then
        touch "$stage_dir/WORKER_FAILURE"
      fi
      printf '%s\n' "$cpu" >&9
    } &
  done
  wait
  exec 9>&-
  [[ ! -f $stage_dir/WORKER_FAILURE ]] || { echo "$stage worker failure" >&2; return 1; }
  "$rscript" -e 'source("application/scripts/_joint_qdesn_recursive_predictive_mixture_protected_v1_bootstrap.R"); x <- app_joint_qmixpc_stage_health(commandArgs(TRUE)[1], commandArgs(TRUE)[2]); print(x, row.names=FALSE); stopifnot(x$completed == x$expected, x$failed == 0, x$remaining == 0)' "$output_root" "$stage"
}

run_stage qualification_context qualification_context_plan.csv
run_stage qualification qualification_plan.csv
run_stage mcmc mcmc_plan.csv
"$rscript" application/scripts/finalize_joint_qdesn_recursive_predictive_mixture_protected_v1.R \
  --root "$output_root" --stage mcmc
run_stage mcmc_score mcmc_score_plan.csv
"$rscript" application/scripts/finalize_joint_qdesn_recursive_predictive_mixture_protected_v1.R \
  --root "$output_root" --stage closeout
"$rscript" application/scripts/check_joint_qdesn_recursive_predictive_mixture_protected_v1.R \
  --root "$output_root"
