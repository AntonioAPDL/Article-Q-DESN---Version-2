#!/usr/bin/env bash
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"
export GIT_NO_REPLACE_OBJECTS=1
merge=9723f958036eb734f9da65f467dc8a9bf25cc6b4
normal=52063e062f64a5fa80cacee29c46d23057fc3abf
coverage=3b6d39b5381783425da7279cd3ac781731cd5b1f
tree=458db58f106c8e98cabe4ccd3c04e24c9982e0b3
rscript=${RSCRIPT:-/data/jaguir26/local/opt/R/4.6.0/bin/Rscript}

[[ $(git show -s --format='%P %T' "$merge") == "$normal $coverage $tree" ]]
[[ $(git merge-tree --write-tree "$normal" "$coverage") == "$tree" ]]
git merge-base --is-ancestor "$merge" HEAD
git diff --check "$merge"
[[ -z $(git status --porcelain --untracked-files=all) ]] || {
  printf '%s\n' 'Review verification requires a clean committed tree.' >&2
  exit 1
}

check_paths() {
  local actual=$1
  local expected=$'A\tapplication/R/joint_qdesn_mq1300_review.R\nA\tapplication/config/joint_qdesn_mq1300_review_manifest_pins.csv\nA\tapplication/scripts/check_joint_qdesn_mq1300_review_sources.sh\nM\tapplication/scripts/run_joint_qdesn_functional_coverage_v1.R\nA\tapplication/scripts/run_joint_qdesn_mq1300_scores_review.R\nA\tapplication/tests/test_joint_qdesn_mq1300_review.R\nA\tdocs/implementation_notes/joint_qdesn_mq1300_closeout_review_20261211.md'
  [[ "$actual" == "$expected" ]]
}
actual=$(git diff --no-renames --name-status "$merge" HEAD)
check_paths "$actual" || {
  printf 'Unapproved review delta:\n%s\n' "$actual" >&2
  exit 1
}
if check_paths "$actual"$'\nA\tapplication/R/unapproved.R' ||
    check_paths "${actual/$'M\tapplication/'/$'D\tapplication/'}"; then
  printf '%s\n' 'Composition guard accepted a mutated delta.' >&2
  exit 1
fi
while IFS=$'\t' read -r _ path; do
  [[ -f "$path" && ! -L "$path" ]]
  [[ $(git hash-object --no-filters "$path") == "$(git rev-parse "HEAD:$path")" ]]
  mode=100644
  if [[ "$path" == application/scripts/run_joint_qdesn_functional_coverage_v1.R ]]; then
    mode=100755
    [[ -x "$path" ]]
  else
    [[ ! -x "$path" ]]
  fi
  [[ $(git ls-tree HEAD "$path" | cut -d' ' -f1) == "$mode" ]]
done <<< "$actual"
printf '%s\n' 'MQ1300_COMPOSITION_GUARD_PASS exact_merge=1 exact_paths=7 mutations_rejected=2'

[[ ${1:-} == --historical ]] || exit 0
temp=$(mktemp -d "${TMPDIR:-/tmp}/mq1300-history.XXXXXXXX")
cleanup() {
  # Only disposable worktrees created by this process are removed here.
  if [[ -f "$temp/audit/.git" ]]; then
    git worktree remove --force "$temp/audit"
  fi
  rmdir "$temp"
}
trap cleanup EXIT
replay() {
  local pin=$1 test=$2
  git worktree add --quiet --detach "$temp/audit" "$pin"
  printf '\nHistorical test %s at %s\n' "$test" "$pin"
  (cd "$temp/audit" && "$rscript" "application/tests/$test")
  git worktree remove --force "$temp/audit"
}
replay a097b01df88496cacb75b86027aaa0dfe9e18825 \
  test_joint_qdesn_persistent_tail_targeted_source_guard.R
replay 517f5926e2a636889f28ded2c5bb02702beb95d4 \
  test_joint_qdesn_persistent_tail_exploration_v3_source_guard.R
replay 517f5926e2a636889f28ded2c5bb02702beb95d4 \
  test_composable_scientific_source_guard.R
replay ec6ff13efe648ea435afa8bb689042c8f86c336b \
  test_joint_qdesn_recursive_predictive_mixture_source_guard.R
replay ca6d0b5384ad944f88b048fece4762cb6e0846d2 \
  test_joint_qdesn_recursive_predictive_mixture_protected_source_guard.R
replay a4ad08adfb0eb4c13dbf56fc6f61be957e2cd260 \
  test_joint_qdesn_persistent_tail_operator_aligned_source_guard.R
