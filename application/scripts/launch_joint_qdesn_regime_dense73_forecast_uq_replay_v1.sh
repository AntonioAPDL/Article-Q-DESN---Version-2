#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 4 ]]; then
  echo "Usage: $0 SOURCE_K73_ROOT BASELINE_AUDIT_DIR WORKERS CPU_LIST" >&2
  exit 2
fi

CONTROL_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SOURCE_ROOT="$1"
BASELINE_AUDIT_DIR="$2"
WORKERS="$3"
CPU_LIST="$4"
R_BIN="/data/jaguir26/local/opt/R/4.6.0/bin/Rscript"
RUN_TAG="joint_qdesn_regime_dense73_forecast_uq_replay_v1_20261207"
OUTPUT_ROOT="$CONTROL_ROOT/application/cache/$RUN_TAG"
LOG_ROOT="$CONTROL_ROOT/local_trackers/$RUN_TAG"

[[ -x "$R_BIN" ]] || { echo "Pinned R 4.6.0 is absent." >&2; exit 1; }
[[ "$WORKERS" =~ ^[1-8]$ ]] || { echo "WORKERS must be between 1 and 8." >&2; exit 1; }
IFS=',' read -r -a CPUS <<< "$CPU_LIST"
[[ ${#CPUS[@]} -ge $WORKERS ]] || { echo "CPU_LIST has fewer CPUs than WORKERS." >&2; exit 1; }
mkdir -p "$LOG_ROOT"

export OMP_NUM_THREADS=1
export OPENBLAS_NUM_THREADS=1
export MKL_NUM_THREADS=1
export VECLIB_MAXIMUM_THREADS=1
export NUMEXPR_NUM_THREADS=1

cd "$CONTROL_ROOT"
taskset -c "$CPU_LIST" "$R_BIN" \
  application/tests/test_joint_qdesn_regime_dense73_forecast_uq_replay_v1.R \
  | tee "$LOG_ROOT/test.log"
taskset -c "$CPU_LIST" "$R_BIN" \
  application/scripts/run_joint_qdesn_regime_dense73_forecast_uq_replay_v1.R \
  "$SOURCE_ROOT" "$BASELINE_AUDIT_DIR" "$OUTPUT_ROOT" "$WORKERS" \
  2>&1 | tee "$LOG_ROOT/replay.log"
