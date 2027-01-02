#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
cd "$here"
sha256sum -c inputs.sha256
out=$(mktemp -d)
echo "Output: $out"
cp supplement.tex "$out"
cd "$out"
python3.11 -I "$here/report.py"
sha256sum -c "$here/tables.sha256"
pdflatex -halt-on-error -no-shell-escape -interaction=batchmode supplement.tex
grep -F 'Output written on supplement.pdf (5 pages,' supplement.log
if grep -E 'Overfull|LaTeX Warning' supplement.log; then exit 1; fi
