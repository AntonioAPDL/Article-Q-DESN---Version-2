#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 7 ]]; then
  echo "Usage: $0 CONTROL_ROOT SOURCE_ROOT SOURCE_RUNTIME RUNTIME_ROOT MQ_RUNTIME OUTPUT_DIR CPU_LIST" >&2
  exit 2
fi

CONTROL_ROOT=$(realpath "$1")
SOURCE_ROOT=$(realpath "$2")
SOURCE_RUNTIME=$(realpath "$3")
RUNTIME_ROOT=$4
MQ_RUNTIME=$(realpath "$5")
OUTPUT_DIR=$6
CPU_LIST=$7
R_BIN=/data/jaguir26/local/opt/R/4.6.0/bin/Rscript
RUNNER="$CONTROL_ROOT/application/scripts/run_joint_qdesn_regime_rnnc_posterior_uq_v1.R"
ATLAS="$CONTROL_ROOT/application/scripts/build_joint_qdesn_regime_rnnc_posterior_uq_v1_atlas.R"
LOG_ROOT="$CONTROL_ROOT/local_trackers/joint_qdesn_regime_rnnc_posterior_uq_v1_20261205_orchestration"

mkdir -p "$LOG_ROOT" "$OUTPUT_DIR"
printf '%s\n' "$$" > "$LOG_ROOT/controller.pid"
IFS=',' read -r -a CPUS <<< "$CPU_LIST"
if [[ ${#CPUS[@]} -ne 20 ]]; then
  echo "Exactly 20 distinct logical CPU IDs are required." >&2
  exit 3
fi
if [[ $(printf '%s\n' "${CPUS[@]}" | sort -u | wc -l) -ne 20 ]]; then
  echo "CPU IDs must be distinct." >&2
  exit 3
fi

export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
export VECLIB_MAXIMUM_THREADS=1 NUMEXPR_NUM_THREADS=1

fail() {
  "$R_BIN" "$RUNNER" mark-state "$CONTROL_ROOT" "$RUNTIME_ROOT" \
    FAILED "$1" >/dev/null 2>&1 || true
  printf '%s\n' "$1" > "$LOG_ROOT/FAILED"
  exit 1
}

if [[ ! -d "$RUNTIME_ROOT" ]]; then
  "$R_BIN" "$RUNNER" prepare "$CONTROL_ROOT" "$SOURCE_ROOT" \
    "$SOURCE_RUNTIME" "$RUNTIME_ROOT" > "$LOG_ROOT/prepare.log" 2>&1 || \
    fail "prepare failed"
fi

"$R_BIN" "$RUNNER" mark-state "$CONTROL_ROOT" "$RUNTIME_ROOT" \
  POSTERIOR_REFIT_RUNNING "Ten exact frozen-winner refit workers are active."
run_stage() {
  local command=$1
  local prefix=$2
  local count=$3
  local pids=()
  for worker in $(seq 1 "$count"); do
    local cpu=${CPUS[$((worker - 1))]}
    taskset -c "$cpu" "$R_BIN" "$RUNNER" "$command" "$CONTROL_ROOT" \
      "$RUNTIME_ROOT" "$worker" > \
      "$LOG_ROOT/${prefix}_$(printf '%02d' "$worker").log" 2>&1 &
    pids+=("$!")
  done
  local failed=0
  for pid in "${pids[@]}"; do
    if ! wait "$pid"; then failed=1; fi
  done
  [[ $failed -eq 0 ]] || fail "$prefix workers failed"
}

run_stage fit-worker fit_worker 10
"$R_BIN" "$RUNNER" status "$CONTROL_ROOT" "$RUNTIME_ROOT" > \
  "$LOG_ROOT/status_after_fit.log" 2>&1
"$R_BIN" "$RUNNER" mark-state "$CONTROL_ROOT" "$RUNTIME_ROOT" \
  POSTERIOR_UQ_RUNNING "Refit gate passed; posterior quantile-action UQ is active."
run_stage uq-worker uq_worker 20
"$R_BIN" "$RUNNER" finalize "$CONTROL_ROOT" "$RUNTIME_ROOT" > \
  "$LOG_ROOT/finalize.log" 2>&1 || fail "finalize failed"
"$R_BIN" "$ATLAS" "$RUNTIME_ROOT" "$MQ_RUNTIME" "$OUTPUT_DIR" > \
  "$LOG_ROOT/atlas.log" 2>&1 || fail "atlas failed"
"$R_BIN" "$RUNNER" status "$CONTROL_ROOT" "$RUNTIME_ROOT" > \
  "$LOG_ROOT/final_status.log" 2>&1
touch "$LOG_ROOT/COMPLETE"
