#!/usr/bin/env bash
# Actual LuaXake PDF/handout/HTML target selection and PDF companions.
set -euo pipefail
harness="$(cd "$(dirname "$0")/../.." && pwd)"
root="$(cd "${XM_TEST_CHECKOUT:-$harness}" && pwd)"
out="$(mktemp -d -t ximera-luaxake-targets.XXXXXXXX)"
echo "Historical LuaXake target outputs: $out"
export LUAINPUTS="$root/luaxake//:"
export TEXINPUTS="$root:$root/src/localization//:"
unset XM_SETTINGSFILE XM_TO_PROCESS XM_COMPILE_SEQUENCE XM_CONFIGFILE
unset XM_NODEPENDENCIES XM_FORCE XM_ONLY_CHECK XM_NOCLEAN XM_JOBS
cd "$out"
for file in ximera.cls ximera.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$file")")" = "$root/$file"
done
for file in luaxake-bake.lua luaxake-files.lua luaxake-transform-html.lua; do
  test "$(realpath "$(kpsewhich -progname=luatex -format=lua "$file")")" = "$root/luaxake/$file"
done
python3 "$harness/tests/regression/lib/check-luaxake-targets.py" "$root" "$out" "$@"
