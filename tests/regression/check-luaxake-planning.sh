#!/usr/bin/env bash
# Exercise real LuaXake discovery and planning without compiling test PDFs.
set -euo pipefail
harness="$(cd "$(dirname "$0")/../.." && pwd)"
root="$(cd "${XM_TEST_CHECKOUT:-$harness}" && pwd)"
out="$(mktemp -d -t ximera-luaxake-planning.XXXXXXXX)"
echo "Historical LuaXake planning outputs: $out"
export LUAINPUTS="$root/luaxake//:"
export TEXINPUTS="$root:$root/src/localization//:"
unset XM_SETTINGSFILE XM_TO_PROCESS XM_COMPILE_SEQUENCE XM_CONFIGFILE
unset XM_NODEPENDENCIES XM_FORCE XM_ONLY_CHECK XM_NOCLEAN XM_JOBS
cd "$out"
for file in luaxake-files.lua luaxake-graph.lua luaxake-logging.lua; do
  test "$(realpath "$(kpsewhich -progname=luatex -format=lua "$file")")" = "$root/luaxake/$file"
done
python3 "$harness/tests/regression/lib/check-luaxake-planning.py" "$root" "$out"
