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
[[ $(hostname -f) == jerez.be.ucsc.edu ]] || {
  echo "Predictive-mixture production is authorized only on Jerez." >&2; exit 2;
}
[[ $(git branch --show-current) == work/joint-qdesn-recursive-predictive-mixture-v1-20261128 ]] || {
  echo "Unexpected predictive-mixture branch." >&2; exit 2;
}
[[ -z $(git status --porcelain --untracked-files=no) ]] || {
  echo "Tracked worktree changes block predictive-mixture launch." >&2; exit 2;
}
IFS=',' read -r -a cpus <<< "$cpu_list"
[[ ${#cpus[@]} -eq 6 ]] || { echo "Exactly six physical CPU ids are required." >&2; exit 2; }
[[ $(printf '%s\n' "${cpus[@]}" | sort -u | wc -l) -eq 6 ]] || {
  echo "CPU ids must be distinct." >&2; exit 2;
}
available_gib=$(awk '/MemAvailable/ {printf "%d", $2/1024/1024}' /proc/meminfo)
free_gib=$(df -Pk "$repo" | awk 'NR==2 {printf "%d", $4/1024/1024}')
(( available_gib >= 32 )) || { echo "Available memory is below 32 GiB." >&2; exit 2; }
(( free_gib >= 10 )) || { echo "Free disk is below 10 GiB." >&2; exit 2; }

rscript=/data/jaguir26/local/opt/R/4.6.0/bin/Rscript
JOINT_QMIX_SOURCE_ROOT="$source_root" "$rscript" \
  application/tests/test_joint_qdesn_recursive_predictive_mixture.R
if [[ ! -f "$output_root/launch_readiness.csv" ]]; then
  "$rscript" application/scripts/prepare_joint_qdesn_recursive_predictive_mixture_v1.R \
    --source_root "$source_root" --output_root "$output_root"
fi
mkdir -p "$output_root/logs"
pids=()
for i in $(seq 1 6); do
  log="$output_root/logs/worker_$(printf '%04d' "$i").log"
  (
    if ! taskset -c "${cpus[$((i-1))]}" "$rscript" \
      application/scripts/run_joint_qdesn_recursive_predictive_mixture_v1_worker.R \
      --root "$output_root" --worker_id "$i" >"$log" 2>&1; then
      mkdir -p "$output_root/workers/worker_$(printf '%04d' "$i")"
      printf 'failed\n' > "$output_root/workers/worker_$(printf '%04d' "$i")/FAILED"
      exit 1
    fi
  ) &
  pids+=("$!")
done
status=0
for pid in "${pids[@]}"; do wait "$pid" || status=1; done
"$rscript" application/scripts/check_joint_qdesn_recursive_predictive_mixture_v1.R \
  --root "$output_root"
(( status == 0 )) || { echo "At least one predictive-mixture worker failed." >&2; exit 1; }
"$rscript" application/scripts/finalize_joint_qdesn_recursive_predictive_mixture_v1.R \
  --root "$output_root"
