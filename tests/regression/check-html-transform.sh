#!/usr/bin/env bash
# No LaTeX compilation: exercise the selected LuaXake HTML module.
set -euo pipefail
harness="$(cd "$(dirname "$0")/../.." && pwd)"
root="$(cd "${XM_TEST_CHECKOUT:-$harness}" && pwd)"
out="$(mktemp -d -t ximera-html-transform.XXXXXXXX)"
echo "Historical HTML transformation outputs: $out"
export LUAINPUTS="$root/luaxake//:"
cd "$out"
for file in luaxake-transform-html.lua luaxake-domobject.lua luaxake-logging.lua; do
  test "$(realpath "$(kpsewhich -progname=luatex -format=lua "$file")")" = "$root/luaxake/$file"
done
python3 - <<'PY'
from pathlib import Path
import base64
svg = '<svg xmlns="http://www.w3.org/2000/svg" width="1" height="1"><rect width="1" height="1"/></svg>'
for name in ("image.svg", "only.svg"):
    Path(name).write_text(svg, encoding="utf-8")
Path("image.png").write_bytes(base64.b64decode(
    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+kvfQAAAAASUVORK5CYII="))
Path("tikz").mkdir()
for ext in ("svg", "png"):
    Path("tikz/export-figure1." + ext).write_bytes(Path("image." + ext).read_bytes())
PY
texlua "$harness/tests/regression/historical-fixtures/html-transform.lua"
