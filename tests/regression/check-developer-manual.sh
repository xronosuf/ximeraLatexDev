#!/usr/bin/env bash
# H51: run the maintained make target outside the source checkout.
set -euo pipefail
harness="$(cd "$(dirname "$0")/../.." && pwd)"
root="$(cd "${XM_TEST_CHECKOUT:-$harness}" && pwd)"
out="$(mktemp -d -t ximera-developer-manual.XXXXXXXX)"
echo "Historical developer documentation outputs: $out"
# Copy only the complete documented source inputs; do not import built outputs
# or rely on their mtimes. Includes localization and interactive DTX files.
cp "$root/Makefile" "$root/ximera.dtx" "$root/ximera.ins" "$out/"
cp -r "$root/src" "$out/"
cd "$out"
export TEXINPUTS="$out:$out/src/localization//:"
unset MAKEFLAGS MFLAGS XM_SETTINGSFILE
command -v pdftotext >/dev/null || { echo "H51 requires pdftotext"; exit 1; }
if ! make -j1 all > make.txt 2>&1; then
  tail -n 80 make.txt
  if [ -f ximera.log ]; then
    echo "====== Final TeX log ======"
    tail -n 80 ximera.log
  fi
  exit 1
fi
status=0
for name in ximera.cls xourse.cls ximera.cfg ximera.4ht xourse.4ht; do
  if test -s "$name" && cmp -s "$root/$name" "$name"; then
    echo "PASS: H51 regenerated $name matches selected source"
  else
    echo "FAIL: H51 generated $name missing or differs"
    status=1
  fi
done
test -s README
test -s ximera.pdf
pdftotext ximera.pdf manual-extracted.txt
python3 - <<'PY'
from pathlib import Path
text = "".join(Path("manual-extracted.txt").read_text(encoding="utf-8").split())
for marker in ("Simultaneouslywriteprintandonlineinteractivematerials", "ximera.cls",
               "xourse.cls", "Answerables", "Interactives"):
    assert marker in text, ("H51 missing manual content", marker)
assert "open-source" in Path("README").read_text(encoding="utf-8"), "generated README content missing"
assert Path("ximera.pdf").read_bytes().startswith(b"%PDF-"), "not a PDF"
print("PASS: H51 built readable developer PDF and generated README")
PY
exit "$status"
