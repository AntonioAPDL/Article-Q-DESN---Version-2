#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
output_dir="${1:-${repo_root}/local_trackers/joint_qdesn_functional_coverage_v1_20261210}"
cpu_list="${2:-0,1,2,3}"
IFS=',' read -r -a cpus <<< "${cpu_list}"
models=(
  independent_qdesn_rhs
  joint_qdesn_rhs
  independent_exqdesn_rhs
  joint_exqdesn_rhs
)
if [[ "${#cpus[@]}" -ne "${#models[@]}" ]]; then
  printf 'Expected exactly four distinct CPUs; observed %d.\n' "${#cpus[@]}" >&2
  exit 2
fi
if [[ "$(printf '%s\n' "${cpus[@]}" | sort -u | wc -l)" -ne 4 ]]; then
  printf 'CPU list contains duplicates.\n' >&2
  exit 2
fi

mkdir -p "${output_dir}/replay_logs"
pids=()
for i in "${!models[@]}"; do
  model="${models[$i]}"
  cpu="${cpus[$i]}"
  log="${output_dir}/replay_logs/${model}.log"
  taskset -c "${cpu}" /data/jaguir26/local/opt/R/4.6.0/bin/Rscript \
    "${repo_root}/application/scripts/run_joint_qdesn_functional_coverage_replay_worker_v1.R" \
    "${output_dir}" "${model}" >"${log}" 2>&1 &
  pids+=("$!")
done

status=0
for pid in "${pids[@]}"; do
  if ! wait "${pid}"; then status=1; fi
done
if [[ "${status}" -ne 0 ]]; then
  printf 'At least one persistent VB replay failed; inspect %s/replay_logs.\n' \
    "${output_dir}" >&2
  exit "${status}"
fi
printf 'PERSISTENT_VB_REPLAYS_COMPLETE output=%s\n' "${output_dir}"
