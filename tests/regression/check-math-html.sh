#!/usr/bin/env bash
# One authored fixture, one direct HTML build and one actual LuaXake build.
set -euo pipefail
harness="$(cd "$(dirname "$0")/../.." && pwd)"
root="$(cd "${XM_TEST_CHECKOUT:-$harness}" && pwd)"
out="$(mktemp -d -t ximera-math-html.XXXXXXXX)"
echo "Historical math/HTML outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
export LUAINPUTS="$root/luaxake//:"
unset XM_SETTINGSFILE
cd "$out"
for file in ximera.cls ximera.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$file")")" = "$root/$file"
done
for file in luaxake-transform-html.lua luaxake-bake.lua; do
  test "$(realpath "$(kpsewhich -progname=luatex -format=lua "$file")")" = "$root/luaxake/$file"
done
for variant in direct baked; do
  mkdir "$variant"
  cp "$harness/tests/regression/historical-fixtures/math-html.tex" "$variant/"
done
(
  cd direct
  make4ht -l -c ximera -f html5+dvisvgm_hashes -s math-html.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > build.txt 2>&1 || { tail -n 100 build.txt; exit 1; }
)
(
  cd baked
  texlua "$root/luaxake/luaxake" bake --compile html --noclean -j 1 --configfile "$root/ximera.cfg" math-html.tex > build.txt 2>&1 || { tail -n 100 build.txt; exit 1; }
)
python3 "$harness/tests/regression/lib/inspect-math-html.py" "$out/direct" "$out/baked"
