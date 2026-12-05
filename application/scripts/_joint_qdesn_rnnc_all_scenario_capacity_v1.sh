#!/usr/bin/env bash

rnnc_all_config_value() {
  awk -F, -v name="$2" 'NR > 1 && $2 == name {gsub(/^"|"$/, "", $3); print $3}' "$1"
}

rnnc_all_verify_control_lane() {
  local control_root=$1 config=$2 expected_branch base_head upstream
  expected_branch=$(rnnc_all_config_value "$config" required_control_branch)
  base_head=$(rnnc_all_config_value "$config" required_control_base_head)
  [[ $(hostname -f) == "$(rnnc_all_config_value "$config" required_hostname)" ]] || {
    echo "RNNC all-scenario execution is not authorized on this host." >&2; return 2;
  }
  [[ $(git -C "$control_root" branch --show-current) == "$expected_branch" ]] || {
    echo "Unexpected RNNC all-scenario branch." >&2; return 2;
  }
  git -C "$control_root" merge-base --is-ancestor "$base_head" HEAD || {
    echo "RNNC lane no longer descends from its frozen authority." >&2; return 2;
  }
  [[ -z $(git -C "$control_root" status --porcelain --untracked-files=all) ]] || {
    echo "RNNC control worktree must be clean before execution." >&2; return 2;
  }
  upstream=$(git -C "$control_root" rev-parse --abbrev-ref '@{upstream}' 2>/dev/null || true)
  [[ -n $upstream && $(git -C "$control_root" rev-list --left-right --count \
    "$upstream...HEAD") == $'0\t0' ]] || {
    echo "RNNC control branch must be pushed and synchronized." >&2; return 2;
  }
  [[ -x $R_BIN ]] || { echo "Pinned R is unavailable: $R_BIN" >&2; return 2; }
  "$R_BIN" --version 2>&1 | head -1 | grep -q \
    "version $(rnnc_all_config_value "$config" pinned_r_version)" || {
    echo "RNNC execution found the wrong R version." >&2; return 2;
  }
}

rnnc_all_refresh_capacity() {
  local config=$1 max_workers reserve min_workers min_data min_memory
  local topology cpu key physical_total busy_count free_count allowed
  max_workers=$(rnnc_all_config_value "$config" maximum_physical_workers)
  reserve=$(rnnc_all_config_value "$config" minimum_reserved_physical_cores)
  min_workers=$(rnnc_all_config_value "$config" minimum_launch_workers)
  min_data=$(rnnc_all_config_value "$config" minimum_data_free_gib)
  min_memory=$(rnnc_all_config_value "$config" minimum_available_memory_gib)

  RNNC_DATA_FREE_GIB=$(df -BG --output=avail /data | tail -1 | tr -dc '0-9')
  RNNC_MEMORY_GIB=$(awk '/MemAvailable/ {printf "%d", $2/1024/1024}' /proc/meminfo)
  (( RNNC_DATA_FREE_GIB >= min_data && RNNC_MEMORY_GIB >= min_memory )) || return 1

  declare -A busy=()
  while read -r cpu; do
    [[ -n $cpu ]] || continue
    topology=$(lscpu -p=CPU,CORE,SOCKET,ONLINE | awk -F, -v cpu="$cpu" \
      '$1==cpu && $4=="Y" {print $2 ":" $3}')
    [[ -n $topology ]] && busy[$topology]=1
  done < <(ps -eLo psr=,pcpu=,comm= | awk \
    '$2+0>=20 && $3 ~ /^(R|Rscript|python|python3)$/ {print $1}' | sort -u)

  mapfile -t RNNC_ALL_PHYSICAL < <(lscpu -p=CPU,CORE,SOCKET,ONLINE | awk -F, '
    $1 !~ /^#/ && $4=="Y" && !seen[$2 ":" $3]++ {print $1 "," $2 ":" $3}')
  physical_total=${#RNNC_ALL_PHYSICAL[@]}
  busy_count=${#busy[@]}
  free_count=$((physical_total - busy_count))
  allowed=$((free_count - reserve))
  (( allowed > max_workers )) && allowed=$max_workers
  (( allowed >= min_workers )) || return 1

  RNNC_CPUS=()
  RNNC_SELECTED_CORES=()
  for key in "${RNNC_ALL_PHYSICAL[@]}"; do
    cpu=${key%%,*}
    topology=${key#*,}
    [[ -z ${busy[$topology]+x} ]] || continue
    RNNC_CPUS+=("$cpu")
    RNNC_SELECTED_CORES+=("$topology")
    (( ${#RNNC_CPUS[@]} == allowed )) && break
  done
  CPU_LIST=$(IFS=,; echo "${RNNC_CPUS[*]}")
  RNNC_PHYSICAL_TOTAL=$physical_total
  RNNC_BUSY_CORES=$busy_count
  RNNC_RESERVED_CORES=$((physical_total - busy_count - ${#RNNC_CPUS[@]}))
  export CPU_LIST
}

rnnc_all_wait_for_capacity() {
  local config=$1 label=$2 poll_seconds=${RNNC_CAPACITY_POLL_SECONDS:-120}
  while ! rnnc_all_refresh_capacity "$config"; do
    printf '%s waiting for at least %s RNNC cores while preserving %s physical cores\n' \
      "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
      "$(rnnc_all_config_value "$config" minimum_launch_workers)" \
      "$(rnnc_all_config_value "$config" minimum_reserved_physical_cores)" >&2
    sleep "$poll_seconds"
  done
  printf '%s stage=%s selected=%d cpu_list=%s busy=%d reserved=%d\n' \
    "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$label" "${#RNNC_CPUS[@]}" \
    "$CPU_LIST" "$RNNC_BUSY_CORES" "$RNNC_RESERVED_CORES"
}

rnnc_all_run() {
  local cpu=$1
  shift
  (
    cd "$CONTROL_ROOT"
    taskset -c "$cpu" nice -n 10 env OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 \
      MKL_NUM_THREADS=1 BLIS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 \
      NUMEXPR_NUM_THREADS=1 "$R_BIN" "$@"
  )
}

rnnc_all_run_workers() {
  local action=$1 count=$2 log_prefix=$3 first slot id cpu pid failed
  for ((first=1; first<=count; first+=${#RNNC_CPUS[@]})); do
    pids=()
    failed=0
    for ((slot=0; slot<${#RNNC_CPUS[@]} && first+slot<=count; slot++)); do
      id=$((first + slot))
      cpu=${RNNC_CPUS[$slot]}
      rnnc_all_run "$cpu" "$DRIVER" "$action" "$CONTROL_ROOT" \
        "$RUNTIME_ROOT" "$id" >"$LOG_ROOT/${log_prefix}_$(printf '%05d' "$id").log" 2>&1 &
      pids+=("$!")
    done
    for pid in "${pids[@]}"; do wait "$pid" || failed=1; done
    (( failed == 0 )) || { echo "$action worker batch failed." >&2; return 1; }
  done
}
