#!/usr/bin/env bash
# H12/H13/H14: real nested activity builds with independently identifiable images.
set -euo pipefail
harness="$(cd "$(dirname "$0")/../.." && pwd)"
root="$(cd "${XM_TEST_CHECKOUT:-$harness}" && pwd)"
out="$(mktemp -d -t ximera-graphics-assets.XXXXXXXX)"
echo "Historical graphics outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
export LUAINPUTS="$root/luaxake//:"
unset XM_SETTINGSFILE
for file in ximera.cls ximera.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$file")")" = "$root/$file"
done
for file in luaxake-transform-html.lua luaxake-bake.lua; do
  test "$(realpath "$(kpsewhich -progname=luatex -format=lua "$file")")" = "$root/luaxake/$file"
done
cd "$out"
python3 "$harness/tests/regression/lib/inspect-graphics-assets.py" prepare "$out"
for activity in north south; do
  cp "$harness/tests/regression/historical-fixtures/graphics.tex" "$activity/unit/probe.tex"
done
if ! texlua "$root/luaxake/luaxake" bake --compile pdf,html --img_format svg --noclean -j 1 --configfile "$root/ximera.cfg" north/unit/probe.tex south/unit/probe.tex > bake.txt 2>&1; then
  tail -n 100 bake.txt
  exit 1
fi
python3 "$harness/tests/regression/lib/inspect-graphics-assets.py" inspect "$out"
