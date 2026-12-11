#!/usr/bin/env bash
set -euo pipefail

[[ $# == 3 ]]
mode=$1
root=$(realpath -m "$2")
cpus=$3
repo=$(git rev-parse --show-toplevel)
cd "$repo"
[[ $mode == smoke || $mode == production ]]
[[ $root == "$repo"/local_trackers/* ]]
git check-ignore -q "$root"
[[ $cpus =~ ^[0-9]+(,[0-9]+)*$ ]]
[[ -z $(git status --porcelain) ]]

if [[ $mode == production ]]; then
  [[ $(hostname -f) == muscat.be.ucsc.edu ]]
  [[ $(df -Pk "$(dirname "$root")" | awk 'END {print int($4/1048576)}') -ge 80 ]]
  [[ $(awk '/^MemAvailable:/ {print int($2/1048576)}' /proc/meminfo) -ge 128 ]]
  # Count occupied physical cores across both SMT siblings. CPU selection is
  # an explicit local grant; this check is not a claim of cluster reservation.
  awk -F, -v selected="$cpus" '
    FNR == NR && $1 !~ /^#/ && $4 == "Y" {
      phys[$1]=$2 ":" $3; online[phys[$1]]=1; next
    }
    FNR == NR {next}
    {
      n=split($0,p,/[[:space:]]+/)
      if (p[n]+0 >= 25 && p[n-1] in phys) busy[phys[p[n-1]]]=1
    }
    END {
      n=split(selected,a,",")
      if (n<1 || n>12) exit 1
      for (i=1;i<=n;i++) {
        core=phys[a[i]]
        if (core=="" || core in busy || core in used) exit 1
        used[core]=1
      }
      for (core in online) if (!(core in busy) && !(core in used)) free++
      if (free<8) exit 1
      printf "admission: %d selected cores, %d unoccupied physical cores reserved\n", n, free
    }' <(lscpu -p=CPU,CORE,SOCKET,ONLINE) <(ps -eLo psr=,pcpu=)
fi

mkdir -p "$root"
exec 9>"$root/controller.lock"
flock -n 9
printf 'utc=%s host=%s mode=%s head=%s cpus=%s\n' \
  "$(date -u +%FT%TZ)" "$(hostname -f)" "$mode" "$(git rev-parse HEAD)" "$cpus"
exec /data/jaguir26/local/opt/R/4.6.0/bin/Rscript --vanilla \
  application/scripts/run_joint_qdesn_mq_tt500_screen.R "$mode" "$root" "$cpus"
