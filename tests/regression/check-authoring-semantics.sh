#!/usr/bin/env bash
# Ordinary PDF annotations and shared authored PDF/HTML cases.
set -euo pipefail
harness="$(cd "$(dirname "$0")/../.." && pwd)"
root="$(cd "${XM_TEST_CHECKOUT:-$harness}" && pwd)"
out="$(mktemp -d -t ximera-authoring-semantics.XXXXXXXX)"
echo "Historical authoring outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
export LUAINPUTS="$root/luaxake//:"
unset XM_SETTINGSFILE
for file in ximera.cls ximera.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$file")")" = "$root/$file"
done
for file in luaxake-transform-html.lua luaxake-bake.lua; do
  test "$(realpath "$(kpsewhich -progname=luatex -format=lua "$file")")" = "$root/luaxake/$file"
done
command -v qpdf >/dev/null || { echo "qpdf is required for H30 PDF link annotations"; exit 1; }
command -v pdftotext >/dev/null || { echo "pdftotext is required for PDF content checks"; exit 1; }
cd "$out"
for mode in direct baked; do
  mkdir "$mode"
  cp "$harness/tests/regression/historical-fixtures/authoring-semantics.tex" "$mode/probe.tex"
done
(
  cd direct
  for pass in 1 2; do
    if ! pdflatex -interaction=nonstopmode -halt-on-error -file-line-error probe.tex > "pdf-$pass.txt" 2>&1; then
      tail -n 100 "pdf-$pass.txt"; exit 1
    fi
  done
)
(
  cd baked
  if ! texlua "$root/luaxake/luaxake" bake --compile pdf,html --noclean -j 1 --configfile "$root/ximera.cfg" probe.tex > bake.txt 2>&1; then
    tail -n 100 bake.txt; exit 1
  fi
)
python3 "$harness/tests/regression/lib/inspect-authoring-semantics.py" "$out"
