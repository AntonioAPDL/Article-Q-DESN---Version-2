#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 3 ]]; then
  echo "Usage: $0 SELECTOR_WORKTREE RNNC_MODULE_ROOT RUNTIME_ROOT" >&2
  exit 2
fi

SELECTOR_ROOT=$(realpath "$1")
RNNC_MODULE_ROOT=$(realpath "$2")
RUNTIME_ROOT=$3
R_BIN=${R_BIN:-/data/jaguir26/local/opt/R/4.6.0/bin/Rscript}
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
CONTROL_ROOT=$(git -C "$SCRIPT_DIR/../.." rev-parse --show-toplevel)
CONFIG="$CONTROL_ROOT/application/config/joint_qdesn_regime_rnnc_benchmark_v1.csv"
DRIVER="$CONTROL_ROOT/application/scripts/run_joint_qdesn_regime_rnnc_benchmark_v1.R"
source "$CONTROL_ROOT/application/scripts/_joint_qdesn_regime_rnnc_capacity_v1.sh"

BASE_HEAD=$(rnnc_config_value "$CONFIG" required_control_base_head)
git -C "$CONTROL_ROOT" merge-base --is-ancestor "$BASE_HEAD" HEAD || {
  echo "RNNC lane no longer descends from the frozen regime authority." >&2
  exit 2
}

if [[ $RUNTIME_ROOT != /* ]]; then RUNTIME_ROOT="$CONTROL_ROOT/$RUNTIME_ROOT"; fi
mkdir -p "$(dirname "$RUNTIME_ROOT")"
RUNTIME_ROOT="$(realpath "$(dirname "$RUNTIME_ROOT")")/$(basename "$RUNTIME_ROOT")"
case "$RUNTIME_ROOT/" in "$CONTROL_ROOT/"*) ;; *)
  echo "Runtime must live inside the RNNC worktree." >&2; exit 2;;
esac
[[ ! -e $RUNTIME_ROOT ]] || { echo "Runtime already exists: $RUNTIME_ROOT" >&2; exit 2; }
git -C "$CONTROL_ROOT" check-ignore -q "$RUNTIME_ROOT" || {
  echo "Runtime is not ignored by Git." >&2; exit 2;
}

rnnc_capacity_preflight "$CONTROL_ROOT" "$CONFIG"
LOG_ROOT="${RUNTIME_ROOT}.orchestration"
mkdir -p "$LOG_ROOT"
LOCK="${RUNTIME_ROOT}.launch_lock"
mkdir "$LOCK" 2>/dev/null || { echo "RNNC selection launch lock exists." >&2; exit 2; }
trap 'rmdir "$LOCK" 2>/dev/null || true' EXIT

export RNNC_TEST_MODULE_ROOT="$RNNC_MODULE_ROOT"
rnnc_run "${RNNC_CPUS[0]}" \
  "$CONTROL_ROOT/application/tests/test_joint_qdesn_regime_rnnc_benchmark_v1.R" \
  >"$LOG_ROOT/focused_test.log" 2>&1
rnnc_run "${RNNC_CPUS[0]}" "$DRIVER" prepare_selection "$CONTROL_ROOT" \
  "$SELECTOR_ROOT" "$RNNC_MODULE_ROOT" "$RUNTIME_ROOT" \
  >"$LOG_ROOT/prepare_selection.log" 2>&1

printf 'recorded_at_utc,cpu_list,physical_cores,reserved_physical_cores,data_free_gib,memory_available_gib,control_head\n' \
  >"$RUNTIME_ROOT/capacity_receipt.csv"
printf '%s,"%s","%s",%d,%d,%d,%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  "$CPU_LIST" "${RNNC_SELECTED_CORES[*]}" "$RNNC_RESERVED_CORES" \
  "$RNNC_DATA_FREE_GIB" "$RNNC_MEMORY_GIB" "$(git -C "$CONTROL_ROOT" rev-parse HEAD)" \
  >>"$RUNTIME_ROOT/capacity_receipt.csv"

ANCHOR_COUNT=$(($(wc -l <"$RUNTIME_ROOT/anchor_plan.csv") - 1))
rnnc_run_workers anchor "$ANCHOR_COUNT" anchor_worker
rnnc_run "${RNNC_CPUS[0]}" "$DRIVER" finalize_anchor "$CONTROL_ROOT" "$RUNTIME_ROOT" \
  >"$LOG_ROOT/finalize_anchor.log" 2>&1

STATUS=$(awk -F, 'NR==2 {gsub(/^"|"$/, "", $2); print $2}' \
  "$RUNTIME_ROOT/workflow_state.csv")
if [[ $STATUS == EXPANSION_REQUIRED ]]; then
  EXPANSION_COUNT=$(($(wc -l <"$RUNTIME_ROOT/expansion_plan.csv") - 1))
  rnnc_run_workers expansion "$EXPANSION_COUNT" expansion_worker
  rnnc_run "${RNNC_CPUS[0]}" "$DRIVER" finalize_expansion "$CONTROL_ROOT" \
    "$RUNTIME_ROOT" >"$LOG_ROOT/finalize_expansion.log" 2>&1
fi
rnnc_run "${RNNC_CPUS[0]}" "$DRIVER" status "$CONTROL_ROOT" "$RUNTIME_ROOT" \
  >"$LOG_ROOT/final_status.log" 2>&1

echo "RNNC S1 selection is frozen. The final test remains unopened."
