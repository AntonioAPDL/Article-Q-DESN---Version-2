#!/usr/bin/env bash

rnnc_capacity_preflight() {
  local control_root=$1
  local config=$2
  local expected_branch max_workers min_reserved min_data min_memory required_host pinned_r
  expected_branch=$(rnnc_config_value "$config" required_control_branch)
  max_workers=$(rnnc_config_value "$config" maximum_physical_workers)
  min_reserved=$(rnnc_config_value "$config" minimum_reserved_physical_cores)
  min_data=$(rnnc_config_value "$config" minimum_data_free_gib)
  min_memory=$(rnnc_config_value "$config" minimum_available_memory_gib)
  required_host=$(rnnc_config_value "$config" required_hostname)
  pinned_r=$(rnnc_config_value "$config" pinned_r_version)

  [[ $(hostname -f) == "$required_host" ]] || {
    echo "RNNC execution is authorized only on $required_host." >&2; return 2;
  }
  [[ -x $R_BIN ]] || { echo "Pinned R is unavailable: $R_BIN" >&2; return 2; }
  "$R_BIN" --version 2>&1 | head -1 | grep -q "version $pinned_r" || {
    echo "RNNC execution requires R $pinned_r." >&2; return 2;
  }
  [[ -n ${CPU_LIST:-} ]] || { echo "CPU_LIST is required." >&2; return 2; }
  IFS=',' read -r -a RNNC_CPUS <<< "$CPU_LIST"
  (( ${#RNNC_CPUS[@]} >= 1 && ${#RNNC_CPUS[@]} <= max_workers )) || {
    echo "CPU_LIST must contain 1-$max_workers logical CPUs." >&2; return 2;
  }

  declare -A seen_cpu=()
  declare -A seen_core=()
  RNNC_SELECTED_CORES=()
  local cpu topology siblings
  for cpu in "${RNNC_CPUS[@]}"; do
    [[ $cpu =~ ^[0-9]+$ && -z ${seen_cpu[$cpu]+x} ]] || {
      echo "Invalid or duplicate CPU: $cpu" >&2; return 2;
    }
    seen_cpu[$cpu]=1
    topology=$(lscpu -p=CPU,CORE,SOCKET,ONLINE | awk -F, -v cpu="$cpu" \
      '$1==cpu && $4=="Y" {print $2 ":" $3}')
    [[ -n $topology && -z ${seen_core[$topology]+x} ]] || {
      echo "CPU $cpu is unavailable or shares a selected physical core." >&2; return 2;
    }
    seen_core[$topology]=1
    RNNC_SELECTED_CORES+=("$topology")
    siblings=$(lscpu -p=CPU,CORE,SOCKET,ONLINE | awk -F, -v topology="$topology" \
      '$4=="Y" && ($2 ":" $3)==topology {print $1}' | paste -sd, -)
    if ps -eLo psr=,pcpu=,comm= | awk -v siblings="$siblings" '
      BEGIN {n=split(siblings, ids, ","); for (i=1; i<=n; i++) selected[ids[i]]=1}
      selected[$1] && $2+0>=20 && $3 ~ /^(R|Rscript|python|python3)$/ {found=1}
      END {exit !found}'; then
      echo "Physical core $topology is occupied." >&2; return 2;
    fi
  done

  [[ $(git -C "$control_root" branch --show-current) == "$expected_branch" ]] || {
    echo "Unexpected RNNC control branch." >&2; return 2;
  }
  [[ -z $(git -C "$control_root" status --porcelain --untracked-files=all) ]] || {
    echo "RNNC control worktree must be clean." >&2; return 2;
  }
  local upstream
  upstream=$(git -C "$control_root" rev-parse --abbrev-ref '@{upstream}' 2>/dev/null || true)
  [[ -n $upstream && $(git -C "$control_root" rev-list --left-right --count \
    "$upstream...HEAD") == $'0\t0' ]] || {
    echo "RNNC control branch must be pushed and synchronized." >&2; return 2;
  }

  RNNC_DATA_FREE_GIB=$(df -BG --output=avail /data | tail -1 | tr -dc '0-9')
  RNNC_MEMORY_GIB=$(awk '/MemAvailable/ {printf "%d", $2/1024/1024}' /proc/meminfo)
  (( RNNC_DATA_FREE_GIB >= min_data )) || { echo "Insufficient /data space." >&2; return 2; }
  (( RNNC_MEMORY_GIB >= min_memory )) || { echo "Insufficient available RAM." >&2; return 2; }
  local physical_total busy_cores occupied_or_selected
  physical_total=$(lscpu -p=CORE,SOCKET,ONLINE | awk -F, '$3=="Y" {seen[$1 ":" $2]=1} END {print length(seen)}')
  busy_cores=$(ps -eLo psr=,pcpu=,comm= | awk \
    '$2+0>=20 && $3 ~ /^(R|Rscript|python|python3)$/ {print $1}' | sort -u | \
    while read -r cpu; do lscpu -p=CPU,CORE,SOCKET,ONLINE | awk -F, -v cpu="$cpu" \
      '$1==cpu && $4=="Y" {print $2 ":" $3}'; done | sort -u)
  occupied_or_selected=$({ printf '%s\n' "$busy_cores"; printf '%s\n' \
    "${RNNC_SELECTED_CORES[@]}"; } | sed '/^$/d' | sort -u | wc -l)
  RNNC_RESERVED_CORES=$((physical_total - occupied_or_selected))
  (( RNNC_RESERVED_CORES >= min_reserved )) || {
    echo "RNNC launch would reserve only $RNNC_RESERVED_CORES physical cores; $min_reserved required." >&2
    return 2
  }
}

rnnc_config_value() {
  awk -F, -v name="$2" 'NR > 1 && $2 == name {gsub(/^"|"$/, "", $3); print $3}' "$1"
}

rnnc_run() {
  local cpu=$1
  shift
  (
    cd "$CONTROL_ROOT"
    taskset -c "$cpu" nice -n 10 env OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 \
      MKL_NUM_THREADS=1 BLIS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 \
      NUMEXPR_NUM_THREADS=1 "$R_BIN" "$@"
  )
}

rnnc_run_workers() {
  local action=$1
  local count=$2
  local log_prefix=$3
  local first slot id cpu pid failed
  for ((first=1; first<=count; first+=${#RNNC_CPUS[@]})); do
    pids=(); failed=0
    for ((slot=0; slot<${#RNNC_CPUS[@]} && first+slot<=count; slot++)); do
      id=$((first+slot)); cpu=${RNNC_CPUS[$slot]}
      rnnc_run "$cpu" "$DRIVER" "$action" "$CONTROL_ROOT" "$RUNTIME_ROOT" "$id" \
        >"$LOG_ROOT/${log_prefix}_$(printf '%05d' "$id").log" 2>&1 &
      pids+=("$!")
    done
    for pid in "${pids[@]}"; do wait "$pid" || failed=1; done
    (( failed == 0 )) || { echo "$action worker batch failed." >&2; return 1; }
  done
}
