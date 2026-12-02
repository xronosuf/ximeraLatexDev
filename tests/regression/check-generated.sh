#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d "${TMPDIR:-/tmp}/ximera-docstrip.XXXXXXXX")"
echo "Docstrip work directory: $out"
cp -r "$root/src" "$out/"
cp "$root/ximera.dtx" "$root/ximera.ins" "$out/"
cd "$out"
tex -interaction=nonstopmode -halt-on-error ximera.ins > generation.txt 2>&1 || { cat generation.txt; exit 1; }
status=0
for file in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
  if diff -u "$root/$file" "$out/$file"; then
    echo "MATCH $file"
  else
    echo "DIFF $file"
    status=1
  fi
done
echo "Docstrip check exit status $status"
exit "$status"
