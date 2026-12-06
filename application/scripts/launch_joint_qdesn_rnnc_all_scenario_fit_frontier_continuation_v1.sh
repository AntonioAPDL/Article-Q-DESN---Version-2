#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 3 ]]; then
  echo "Usage: $0 RNNC_MODULE_ROOT SOURCE_CAMPAIGN_ROOT DESTINATION_CAMPAIGN_ROOT" >&2
  exit 2
fi

RNNC_MODULE_ROOT=$(realpath "$1")
SOURCE_CAMPAIGN_ROOT=$(realpath "$2")
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
CONTROL_ROOT=$(git -C "$SCRIPT_DIR/../.." rev-parse --show-toplevel)
CAMPAIGN_ROOT=$3
R_BIN=${R_BIN:-/data/jaguir26/local/opt/R/4.6.0/bin/Rscript}
BASE_CONFIG="$CONTROL_ROOT/application/config/joint_qdesn_rnnc_all_scenario_fixed_seed_v1.csv"
CONT_CONFIG="$CONTROL_ROOT/application/config/joint_qdesn_rnnc_all_scenario_fit_frontier_continuation_v1.csv"
REGISTRY="$CONTROL_ROOT/application/config/joint_qdesn_rnnc_all_scenario_fixed_seed_v1_registry.csv"
BASE_DRIVER="$CONTROL_ROOT/application/scripts/run_joint_qdesn_rnnc_all_scenario_fixed_seed_v1.R"
CONT_DRIVER="$CONTROL_ROOT/application/scripts/run_joint_qdesn_rnnc_all_scenario_fit_frontier_continuation_v1.R"
# The inherited worker-pool helper dispatches through this global name.
DRIVER="$BASE_DRIVER"
source "$CONTROL_ROOT/application/scripts/_joint_qdesn_rnnc_all_scenario_capacity_v1.sh"

continuation_value() {
  awk -F, -v name="$2" 'NR > 1 && $2 == name {gsub(/^"|"$/, "", $3); print $3}' "$1"
}

verify_control_lane() {
  local expected_branch parent upstream
  expected_branch=$(continuation_value "$CONT_CONFIG" required_control_branch)
  parent=$(continuation_value "$CONT_CONFIG" required_parent_head)
  [[ $(hostname -f) == "$(continuation_value "$CONT_CONFIG" required_hostname)" ]] || {
    echo "RNNC fit-frontier continuation is not authorized on this host." >&2; return 2;
  }
  [[ $(git -C "$CONTROL_ROOT" branch --show-current) == "$expected_branch" ]] || {
    echo "Unexpected RNNC fit-frontier continuation branch." >&2; return 2;
  }
  git -C "$CONTROL_ROOT" merge-base --is-ancestor "$parent" HEAD || {
    echo "RNNC fit-frontier continuation no longer descends from its frozen parent." >&2
    return 2
  }
  [[ -z $(git -C "$CONTROL_ROOT" status --porcelain --untracked-files=all) ]] || {
    echo "RNNC fit-frontier control worktree must be clean." >&2; return 2;
  }
  upstream=$(git -C "$CONTROL_ROOT" rev-parse --abbrev-ref '@{upstream}' 2>/dev/null || true)
  [[ -n $upstream && $(git -C "$CONTROL_ROOT" rev-list --left-right --count \
    "$upstream...HEAD") == $'0\t0' ]] || {
    echo "RNNC fit-frontier continuation branch must be pushed and synchronized." >&2
    return 2
  }
  "$R_BIN" --version 2>&1 | head -1 | grep -q \
    "version $(continuation_value "$CONT_CONFIG" pinned_r_version)" || {
    echo "RNNC fit-frontier continuation found the wrong R version." >&2; return 2;
  }
}

if [[ $CAMPAIGN_ROOT != /* ]]; then CAMPAIGN_ROOT="$CONTROL_ROOT/$CAMPAIGN_ROOT"; fi
mkdir -p "$(dirname "$CAMPAIGN_ROOT")"
CAMPAIGN_ROOT="$(realpath "$(dirname "$CAMPAIGN_ROOT")")/$(basename "$CAMPAIGN_ROOT")"
case "$CAMPAIGN_ROOT/" in "$CONTROL_ROOT/"*) ;; *)
  echo "RNNC continuation runtime must live inside the dedicated worktree." >&2; exit 2;;
esac
git -C "$CONTROL_ROOT" check-ignore -q "$CAMPAIGN_ROOT" || {
  echo "RNNC continuation campaign root is not ignored by Git." >&2; exit 2;
}

verify_control_lane
mkdir -p "$CAMPAIGN_ROOT"
LOG_ROOT="$CAMPAIGN_ROOT/.orchestration"
mkdir -p "$LOG_ROOT"
exec 9>"$CAMPAIGN_ROOT/.controller.lock"
flock -n 9 || { echo "Another RNNC fit-frontier controller is active." >&2; exit 2; }
printf '%s\n' "$$" >"$LOG_ROOT/controller.pid"
rm -f "$LOG_ROOT/CONTROLLER_FAILED" "$LOG_ROOT/COMPLETE"
trap 'status=$?; if (( status != 0 )); then printf "%s\n" "controller exit $status" >"$LOG_ROOT/CONTROLLER_FAILED"; fi' EXIT

export RNNC_TEST_MODULE_ROOT="$RNNC_MODULE_ROOT"
export RNNC_FRONTIER_SOURCE_CAMPAIGN="$SOURCE_CAMPAIGN_ROOT"
rnnc_all_wait_for_capacity "$BASE_CONFIG" focused_tests >>"$LOG_ROOT/capacity.log" 2>&1
rnnc_all_run "${RNNC_CPUS[0]}" \
  "$CONTROL_ROOT/application/tests/test_joint_qdesn_rnnc_all_scenario_fixed_seed_v1.R" \
  >"$LOG_ROOT/base_focused_test.log" 2>&1
rnnc_all_run "${RNNC_CPUS[0]}" \
  "$CONTROL_ROOT/application/tests/test_joint_qdesn_rnnc_fit_frontier_continuation_v1.R" \
  >"$LOG_ROOT/continuation_focused_test.log" 2>&1
rnnc_all_run "${RNNC_CPUS[0]}" \
  "$CONTROL_ROOT/application/tests/test_joint_qdesn_rnnc_fit_frontier_continuation_v1_source_guard.R" \
  >"$LOG_ROOT/continuation_source_guard.log" 2>&1

if [[ ! -d $CAMPAIGN_ROOT/persistent_heavy_tail ]]; then
  rnnc_all_run "${RNNC_CPUS[0]}" "$CONT_DRIVER" verify_source "$CONTROL_ROOT" \
    "$SOURCE_CAMPAIGN_ROOT" >"$LOG_ROOT/source_verification.log" 2>&1
  cp -a --reflink=auto "$SOURCE_CAMPAIGN_ROOT/persistent_heavy_tail" "$CAMPAIGN_ROOT/"
  rnnc_all_run "${RNNC_CPUS[0]}" "$CONT_DRIVER" adopt_import "$CONTROL_ROOT" \
    "$SOURCE_CAMPAIGN_ROOT" "$CAMPAIGN_ROOT" >"$LOG_ROOT/import_adoption.log" 2>&1
fi

IMPORT_RECEIPT="$CAMPAIGN_ROOT/import_receipts/import_verification.csv"
[[ -f $IMPORT_RECEIPT ]] || {
  echo "RNNC continuation import exists without a verification receipt." >&2
  exit 2
}
awk -F, 'NR == 2 {
  gsub(/^"|"$/, "", $1)
  if ($1 != "PASS" || $5 != 0 || $6 != 0) exit 1
  found = 1
} END { if (!found) exit 1 }' "$IMPORT_RECEIPT" || {
  echo "RNNC continuation import verification did not pass." >&2
  exit 2
}

if [[ ! -f $CAMPAIGN_ROOT/capacity_receipt.csv ]]; then
  printf 'recorded_at_utc,scenario_id,stage,cpu_list,physical_cores,busy_cores,reserved_cores,data_free_gib,memory_available_gib,control_head\n' \
    >"$CAMPAIGN_ROOT/capacity_receipt.csv"
fi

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
  rnnc_all_wait_for_capacity "$BASE_CONFIG" "${scenario}:${stage}" \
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
  rnnc_all_run "${RNNC_CPUS[0]}" "$BASE_DRIVER" "$finalize" "$CONTROL_ROOT" \
    "$RUNTIME_ROOT" >"$LOG_ROOT/${scenario}_${finalize}.log" 2>&1
}

run_expansion_frontier() {
  local scenario=$1 count
  refresh_for_stage "$scenario" expansion
  count=$(($(wc -l <"$RUNTIME_ROOT/expansion_plan.csv") - 1))
  rnnc_all_run_workers expansion "$count" "${scenario}_expansion_worker"
  rnnc_all_run "${RNNC_CPUS[0]}" "$CONT_DRIVER" finalize_expansion \
    "$CONTROL_ROOT" "$RUNTIME_ROOT" \
    >"$LOG_ROOT/${scenario}_finalize_expansion_frontier.log" 2>&1
}

mapfile -t SCENARIOS < <(awk -F, 'NR>1 && tolower($1)=="true" {print $2}' "$REGISTRY")
for scenario in "${SCENARIOS[@]}"; do
  RUNTIME_ROOT="$CAMPAIGN_ROOT/$scenario"
  if [[ ! -d $RUNTIME_ROOT ]]; then
    refresh_for_stage "$scenario" prepare
    rnnc_all_run "${RNNC_CPUS[0]}" "$BASE_DRIVER" prepare "$CONTROL_ROOT" \
      "$RNNC_MODULE_ROOT" "$RUNTIME_ROOT" "$scenario" \
      >"$LOG_ROOT/${scenario}_prepare.log" 2>&1
  fi
  while :; do
    state=$(workflow_state)
    case "$state" in
      BROAD_READY) run_stage "$scenario" broad finalize_broad ;;
      EXPANSION_READY) run_expansion_frontier "$scenario" ;;
      ARCHITECTURE_READY) run_stage "$scenario" architecture finalize_architecture ;;
      CALIBRATION_READY) run_stage "$scenario" calibration finalize_calibration ;;
      QUALIFICATION_READY) run_stage "$scenario" qualification finalize_qualification ;;
      SELECTION_FROZEN)
        refresh_for_stage "$scenario" prepare_final
        rnnc_all_run "${RNNC_CPUS[0]}" "$BASE_DRIVER" prepare_final "$CONTROL_ROOT" \
          "$RUNTIME_ROOT" >"$LOG_ROOT/${scenario}_prepare_final.log" 2>&1
        ;;
      FINAL_READY) run_stage "$scenario" final finalize_final ;;
      FINAL_COMPLETE_UQ_READY)
        refresh_for_stage "$scenario" prepare_uq
        rnnc_all_run "${RNNC_CPUS[0]}" "$BASE_DRIVER" prepare_uq "$CONTROL_ROOT" \
          "$RUNTIME_ROOT" >"$LOG_ROOT/${scenario}_prepare_uq.log" 2>&1
        ;;
      UQ_READY) run_stage "$scenario" uq finalize_uq ;;
      COMPLETE_REVIEW_ONLY)
        rnnc_all_run "${RNNC_CPUS[0]}" "$BASE_DRIVER" status "$CONTROL_ROOT" \
          "$RUNTIME_ROOT" >"$LOG_ROOT/${scenario}_final_status.log" 2>&1
        break
        ;;
      *) echo "Unexpected RNNC workflow state for $scenario: $state" >&2; exit 1 ;;
    esac
  done
done

refresh_for_stage campaign finalize_campaign
rnnc_all_run "${RNNC_CPUS[0]}" "$BASE_DRIVER" finalize_campaign "$CONTROL_ROOT" \
  "$CAMPAIGN_ROOT" >"$LOG_ROOT/finalize_campaign.log" 2>&1
touch "$LOG_ROOT/COMPLETE"
echo "Seven fixed-seed RNNC scenario benchmarks are complete for review only."
