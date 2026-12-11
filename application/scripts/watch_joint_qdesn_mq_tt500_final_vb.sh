#!/usr/bin/env bash
set -euo pipefail
[[ $# == 5 ]]
qualifier=$(realpath "$1")
archive=$(realpath "$2")
root=$(realpath -m "$3")
cpu=$4
bench=$(realpath "$5")
repo=$(git rev-parse --show-toplevel)
cd "$repo"
[[ $(hostname -f) == muscat.be.ucsc.edu && $cpu =~ ^[0-9]+$ ]]
[[ $root == "$repo"/local_trackers/* ]]
git check-ignore -q "$root"
[[ -z $(git status --porcelain) ]]
head=$(git rev-parse HEAD)
benchmark_head=4a6e7276da98640324422f622011c1a5ece1917c
benchmark_84_head=4ab425df8b9e62d7d5b5985af9bfa0a4e4faf766
[[ $head == "$benchmark_84_head" ]]
git diff --quiet "$benchmark_head" "$head" -- application/R application/config application/scripts/_joint_qdesn_mq_tt500_final_packets_bootstrap.R application/scripts/benchmark_joint_qdesn_mq_tt500_final_packets.R
# These generated runs straddled a shell-only change. Refuse a mismatched
# benchmark at startup so the watcher cannot sit idle behind an invalid gate.
[[ $(<"$bench/width_42/COMPLETE") == "$benchmark_head" &&
   $(<"$bench/width_84/COMPLETE") == "$benchmark_84_head" ]]
mkdir -p "$root"
exec 9>"$root/controller.lock"
flock -n 9
r=/data/jaguir26/local/opt/R/4.6.0/bin/Rscript
mapfile -t scenarios < <(tail -n +2 application/config/joint_qdesn_stronger_window_registry_v1.csv | cut -d, -f2)
[[ ${#scenarios[@]} == 8 ]]
capacity() {
  [[ $(df -Pk "$root" | awk 'END {print int($4/1048576)}') -ge 80 ]] || return 1
  [[ $(awk '/^MemAvailable:/ {print int($2/1048576)}' /proc/meminfo) -ge 128 ]] || return 1
  awk -F, -v cpu="$cpu" '
    FNR==NR && $1 !~ /^#/ && $4=="Y" { phys[$1]=$2 ":" $3; cores[phys[$1]]=1; next }
    FNR==NR {next}
    { n=split($0,p,/[[:space:]]+/); if (p[n]+0>=25 && p[n-1] in phys) busy[phys[p[n-1]]]=1 }
    END { n=split("4,8,12,17,20,21,23,24,25,27,28,29,7,9,31,10,13,3,11", a,",")
      for(i=1;i<=n;i++) reserved[phys[a[i]]]=1
      key=phys[cpu]
      if (key=="" || key in busy || key in reserved) exit 1
      for(k in cores) if (!(k in busy) && !(k in reserved) && k!=key) free++
      if (free<8) exit 1
    }' <(lscpu -p=CPU,CORE,SOCKET,ONLINE) <(ps -eLo psr=,pcpu=)
}
declare -A seen=()
count=0
while :; do
  [[ $(git rev-parse HEAD) == "$head" ]]
  for id in "${scenarios[@]}"; do
    [[ ! ${seen[$id]+x} && -f "$qualifier/$id/qualified/DONE" ]] || continue
    if [[ ! -f "$root/$id/vb/DONE" ]] && ! capacity; then continue; fi
    taskset -c "$cpu" "$r" --vanilla application/scripts/run_joint_qdesn_mq_tt500_final_packets.R vb "$qualifier" "$archive" "$root" "$id" 0
    seen[$id]=1
    count=$((count+1))
  done
  [[ $count -lt 8 ]] || break
  if ! systemctl --user is-active --quiet mq-tt500-qualification-20261211; then
    for id in "${scenarios[@]}"; do
      [[ -f "$qualifier/$id/qualified/DONE" ]] || {
        printf 'Qualification ended without a sealed receipt: %s\n' "$id" >&2; exit 1;
      }
    done
  fi
  printf '%s VB watcher: %s/8 verified; no MCMC or scoring authorized here\n' "$(date -u +%FT%TZ)" "$count"
  sleep 120
done
printf 'TT500_ALL_FIT_ONLY_VB_VERIFIED\n'
