#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 RNNC_MODULE_ROOT CAMPAIGN_ROOT" >&2
  exit 2
fi

RNNC_MODULE_ROOT=$(realpath "$1")
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
CONTROL_ROOT=$(git -C "$SCRIPT_DIR/../.." rev-parse --show-toplevel)
CAMPAIGN_ROOT=$2
R_BIN=${R_BIN:-/data/jaguir26/local/opt/R/4.6.0/bin/Rscript}
CONFIG="$CONTROL_ROOT/application/config/joint_qdesn_rnnc_all_scenario_fixed_seed_v1.csv"
REGISTRY="$CONTROL_ROOT/application/config/joint_qdesn_rnnc_all_scenario_fixed_seed_v1_registry.csv"
DRIVER="$CONTROL_ROOT/application/scripts/run_joint_qdesn_rnnc_all_scenario_fixed_seed_v1.R"
source "$CONTROL_ROOT/application/scripts/_joint_qdesn_rnnc_all_scenario_capacity_v1.sh"

if [[ $CAMPAIGN_ROOT != /* ]]; then CAMPAIGN_ROOT="$CONTROL_ROOT/$CAMPAIGN_ROOT"; fi
mkdir -p "$(dirname "$CAMPAIGN_ROOT")"
CAMPAIGN_ROOT="$(realpath "$(dirname "$CAMPAIGN_ROOT")")/$(basename "$CAMPAIGN_ROOT")"
case "$CAMPAIGN_ROOT/" in "$CONTROL_ROOT/"*) ;; *)
  echo "RNNC runtime must live inside the dedicated worktree." >&2; exit 2;;
esac
git -C "$CONTROL_ROOT" check-ignore -q "$CAMPAIGN_ROOT" || {
  echo "RNNC campaign root is not ignored by Git." >&2; exit 2;
}
rnnc_all_verify_control_lane "$CONTROL_ROOT" "$CONFIG"

mkdir -p "$CAMPAIGN_ROOT"
LOG_ROOT="$CAMPAIGN_ROOT/.orchestration"
mkdir -p "$LOG_ROOT"
exec 9>"$CAMPAIGN_ROOT/.controller.lock"
flock -n 9 || { echo "Another RNNC all-scenario controller is active." >&2; exit 2; }
printf '%s\n' "$$" >"$LOG_ROOT/controller.pid"
rm -f "$LOG_ROOT/CONTROLLER_FAILED" "$LOG_ROOT/COMPLETE"
trap 'status=$?; if (( status != 0 )); then printf "%s\n" "controller exit $status" >"$LOG_ROOT/CONTROLLER_FAILED"; fi' EXIT

export RNNC_TEST_MODULE_ROOT="$RNNC_MODULE_ROOT"
rnnc_all_wait_for_capacity "$CONFIG" focused_test >>"$LOG_ROOT/capacity.log" 2>&1
rnnc_all_run "${RNNC_CPUS[0]}" \
  "$CONTROL_ROOT/application/tests/test_joint_qdesn_rnnc_all_scenario_fixed_seed_v1.R" \
  >"$LOG_ROOT/focused_test.log" 2>&1

printf 'recorded_at_utc,scenario_id,stage,cpu_list,physical_cores,busy_cores,reserved_cores,data_free_gib,memory_available_gib,control_head\n' \
  >"$CAMPAIGN_ROOT/capacity_receipt.csv"

record_capacity() {
  local scenario=$1 stage=$2
  printf '%s,%s,%s,"%s",%d,%d,%d,%d,%d,%s\n' \
    "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$scenario" "$stage" "$CPU_LIST" \
    "$RNNC_PHYSICAL_TOTAL" "$RNNC_BUSY_CORES" "$RNNC_RESERVED_CORES" \
    "$RNNC_DATA_FREE_GIB" "$RNNC_MEMORY_GIB" \
    "$(git -C "$CONTROL_ROOT" rev-parse HEAD)" >>"$CAMPAIGN_ROOT/capacity_receipt.csv"
}

refresh_for_stage() {
  local scenario=$1 stage=$2
  rnnc_all_wait_for_capacity "$CONFIG" "${scenario}:${stage}" \
    >>"$LOG_ROOT/capacity.log" 2>&1
  record_capacity "$scenario" "$stage"
}

workflow_state() {
  awk -F, 'NR==2 {gsub(/^"|"$/, "", $2); print $2}' "$RUNTIME_ROOT/workflow_state.csv"
}

run_stage() {
  local scenario=$1 stage=$2 finalize=$3 count
  refresh_for_stage "$scenario" "$stage"
  count=$(($(wc -l <"$RUNTIME_ROOT/${stage}_plan.csv") - 1))
  rnnc_all_run_workers "$stage" "$count" "${scenario}_${stage}_worker"
  rnnc_all_run "${RNNC_CPUS[0]}" "$DRIVER" "$finalize" "$CONTROL_ROOT" \
    "$RUNTIME_ROOT" >"$LOG_ROOT/${scenario}_${finalize}.log" 2>&1
}

mapfile -t SCENARIOS < <(awk -F, 'NR>1 && tolower($1)=="true" {print $2}' "$REGISTRY")
for scenario in "${SCENARIOS[@]}"; do
  RUNTIME_ROOT="$CAMPAIGN_ROOT/$scenario"
  if [[ ! -d $RUNTIME_ROOT ]]; then
    refresh_for_stage "$scenario" prepare
    rnnc_all_run "${RNNC_CPUS[0]}" "$DRIVER" prepare "$CONTROL_ROOT" \
      "$RNNC_MODULE_ROOT" "$RUNTIME_ROOT" "$scenario" \
      >"$LOG_ROOT/${scenario}_prepare.log" 2>&1
  fi

  while :; do
    state=$(workflow_state)
    case "$state" in
      BROAD_READY)
        run_stage "$scenario" broad finalize_broad
        ;;
      EXPANSION_READY)
        run_stage "$scenario" expansion finalize_expansion
        ;;
      ARCHITECTURE_READY)
        run_stage "$scenario" architecture finalize_architecture
        ;;
      CALIBRATION_READY)
        run_stage "$scenario" calibration finalize_calibration
        ;;
      QUALIFICATION_READY)
        run_stage "$scenario" qualification finalize_qualification
        ;;
      SELECTION_FROZEN)
        refresh_for_stage "$scenario" prepare_final
        rnnc_all_run "${RNNC_CPUS[0]}" "$DRIVER" prepare_final "$CONTROL_ROOT" \
          "$RUNTIME_ROOT" >"$LOG_ROOT/${scenario}_prepare_final.log" 2>&1
        ;;
      FINAL_READY)
        run_stage "$scenario" final finalize_final
        ;;
      FINAL_COMPLETE_UQ_READY)
        refresh_for_stage "$scenario" prepare_uq
        rnnc_all_run "${RNNC_CPUS[0]}" "$DRIVER" prepare_uq "$CONTROL_ROOT" \
          "$RUNTIME_ROOT" >"$LOG_ROOT/${scenario}_prepare_uq.log" 2>&1
        ;;
      UQ_READY)
        run_stage "$scenario" uq finalize_uq
        ;;
      COMPLETE_REVIEW_ONLY)
        rnnc_all_run "${RNNC_CPUS[0]}" "$DRIVER" status "$CONTROL_ROOT" \
          "$RUNTIME_ROOT" >"$LOG_ROOT/${scenario}_final_status.log" 2>&1
        break
        ;;
      *)
        echo "Unexpected RNNC workflow state for $scenario: $state" >&2
        exit 1
        ;;
    esac
  done
done

refresh_for_stage campaign finalize_campaign
rnnc_all_run "${RNNC_CPUS[0]}" "$DRIVER" finalize_campaign "$CONTROL_ROOT" \
  "$CAMPAIGN_ROOT" >"$LOG_ROOT/finalize_campaign.log" 2>&1
touch "$LOG_ROOT/COMPLETE"
echo "Seven fixed-seed RNNC scenario benchmarks are complete for review only."
