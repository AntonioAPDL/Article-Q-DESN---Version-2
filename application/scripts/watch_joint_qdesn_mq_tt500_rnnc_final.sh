#!/usr/bin/env bash
set -euo pipefail
[[ $# == 7 ]]
selected=$(realpath "$1")
archive=$(realpath "$2")
native=$(realpath "$3")
module=$(realpath "$4")
out=$(realpath -m "$5")
cpu=$6
predecessor=$7
repo=$(git rev-parse --show-toplevel)
cd "$repo"
[[ $(hostname -f) == muscat.be.ucsc.edu && $cpu =~ ^[0-9]+(,[0-9]+)?$ ]]
[[ $out == "$repo"/local_trackers/* ]]
git check-ignore -q "$out"
[[ -z $(git status --porcelain) ]]
head=$(git rev-parse HEAD)
mkdir -p "$out"
exec 9>"$out/controller.lock"
flock -n 9
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 MKL_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1
r=/data/jaguir26/local/opt/R/4.6.0/bin/Rscript
driver=application/scripts/run_joint_qdesn_mq_tt500_rnnc_final.R
args=("$selected" "$archive" "$native" "$module" "$out")
"$r" --vanilla "$driver" preflight "${args[@]}" none
mapfile -t scenarios < <(tail -n +2 application/config/joint_qdesn_stronger_window_registry_v1.csv | cut -d, -f2)
[[ ${#scenarios[@]} == 8 ]]
capacity() {
  [[ $(df -Pk "$out" | awk 'END {print int($4/1048576)}') -ge 100 ]] || return 1
  [[ $(awk '/^MemAvailable:/ {print int($2/1048576)}' /proc/meminfo) -ge 128 ]] || return 1
  awk -F, -v active="$cpu" '
    FNR==NR && $1 !~ /^#/ && $4=="Y" { phys[$1]=$2 ":" $3; cores[phys[$1]]=1; next }
    FNR==NR {next}
    { n=split($0,p,/[[:space:]]+/); if (p[n]+0>=25 && p[n-1] in phys) busy[phys[p[n-1]]]=1 }
    END { n=split("4,8,12,17,20,21,23,24,25,27,28,29,7,9,31,10,13,5,3,11", a,",")
      for(i=1;i<=n;i++) reserved[phys[a[i]]]=1
      n=split(active,a,",")
      for(i=1;i<=n;i++) {
        k=phys[a[i]]
        if (k=="" || k in busy || k in reserved) exit 1
        reserved[k]=1
      }
      for(k in cores) if (!(k in busy) && !(k in reserved)) free++
      if (free<8) exit 1
    }' <(lscpu -p=CPU,CORE,SOCKET,ONLINE) <(ps -eLo psr=,pcpu=)
}
declare -A seen=()
count=0
while :; do
  [[ $(git rev-parse HEAD) == "$head" && -z $(git status --porcelain) ]]
  for id in "${scenarios[@]}"; do
    [[ ! ${seen[$id]+x} && -f "$selected/$id/selected/DONE" ]] || continue
    if ! capacity; then
      printf '%s waiting for reserved RNNC final capacity for %s\n' "$(date -u +%FT%TZ)" "$id"
      break
    fi
    taskset -c "$cpu" "$r" --vanilla "$driver" production "${args[@]}" "$id"
    seen[$id]=1
    count=$((count+1))
  done
  [[ $count -lt 8 ]] || break
  if ! systemctl --user is-active --quiet "$predecessor"; then
    for id in "${scenarios[@]}"; do
      [[ -f "$selected/$id/selected/DONE" ]] || {
        printf 'RNNC selection ended without a sealed receipt: %s\n' "$id" >&2; exit 1;
      }
    done
  fi
  printf '%s RNNC matched final: %s/8 verified\n' "$(date -u +%FT%TZ)" "$count"
  sleep 120
done
"$r" --vanilla "$driver" finalize "${args[@]}" none
printf 'TT500_ALL_RNNC_MATCHED_FINALS_VERIFIED\n'
