#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 3 ]]; then
  echo "Usage: $0 FINAL_SOURCE_WORKTREE RNNC_MODULE_ROOT RUNTIME_ROOT" >&2
  exit 2
fi

FINAL_ROOT=$(realpath "$1")
RNNC_MODULE_ROOT=$(realpath "$2")
RUNTIME_ROOT=$(realpath "$3")
R_BIN=${R_BIN:-/data/jaguir26/local/opt/R/4.6.0/bin/Rscript}
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
CONTROL_ROOT=$(git -C "$SCRIPT_DIR/../.." rev-parse --show-toplevel)
CONFIG="$CONTROL_ROOT/application/config/joint_qdesn_regime_rnnc_benchmark_v1.csv"
DRIVER="$CONTROL_ROOT/application/scripts/run_joint_qdesn_regime_rnnc_benchmark_v1.R"
source "$CONTROL_ROOT/application/scripts/_joint_qdesn_regime_rnnc_capacity_v1.sh"

case "$RUNTIME_ROOT/" in "$CONTROL_ROOT/"*) ;; *)
  echo "Runtime must live inside the RNNC worktree." >&2; exit 2;;
esac
git -C "$CONTROL_ROOT" check-ignore -q "$RUNTIME_ROOT" || {
  echo "Runtime is not ignored by Git." >&2; exit 2;
}
[[ -f $RUNTIME_ROOT/selection_freeze.csv && -f $RUNTIME_ROOT/selection_freeze_receipt.csv ]] || {
  echo "A verified S1 selection freeze is required." >&2; exit 2;
}
[[ ! -e $RUNTIME_ROOT/final_plan.csv ]] || {
  echo "Final stage was already prepared; refusing an ambiguous relaunch." >&2; exit 2;
}

rnnc_capacity_preflight "$CONTROL_ROOT" "$CONFIG"
LOG_ROOT="${RUNTIME_ROOT}.final_orchestration"
mkdir -p "$LOG_ROOT"
LOCK="${RUNTIME_ROOT}.final_launch_lock"
mkdir "$LOCK" 2>/dev/null || { echo "RNNC final launch lock exists." >&2; exit 2; }
trap 'rmdir "$LOCK" 2>/dev/null || true' EXIT

export RNNC_TEST_MODULE_ROOT="$RNNC_MODULE_ROOT"
rnnc_run "${RNNC_CPUS[0]}" \
  "$CONTROL_ROOT/application/tests/test_joint_qdesn_regime_rnnc_benchmark_v1.R" \
  >"$LOG_ROOT/focused_test.log" 2>&1
rnnc_run "${RNNC_CPUS[0]}" "$DRIVER" prepare_final "$CONTROL_ROOT" \
  "$RUNTIME_ROOT" "$FINAL_ROOT" >"$LOG_ROOT/prepare_final.log" 2>&1
FINAL_COUNT=$(($(wc -l <"$RUNTIME_ROOT/final_plan.csv") - 1))
rnnc_run_workers final "$FINAL_COUNT" final_worker
rnnc_run "${RNNC_CPUS[0]}" "$DRIVER" finalize_final "$CONTROL_ROOT" \
  "$RUNTIME_ROOT" >"$LOG_ROOT/finalize_final.log" 2>&1
rnnc_run "${RNNC_CPUS[0]}" "$DRIVER" status "$CONTROL_ROOT" "$RUNTIME_ROOT" \
  >"$LOG_ROOT/final_status.log" 2>&1

echo "RNNC benchmark computation is complete for review only. Article promotion remains unauthorized."
