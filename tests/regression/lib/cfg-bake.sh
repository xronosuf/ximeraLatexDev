#!/usr/bin/env bash
# Exercise the actual LuaXake course CSS/metadata path, without frost or serve.
set -euo pipefail
harness="$(cd "$(dirname "$0")/../../.." && pwd)"
mode="${1:-}"
case "$mode" in
  video|no-video) ;;
  *) echo "Usage: cfg-bake.sh video|no-video" >&2; exit 2 ;;
esac
root="$(cd "${XM_TEST_CHECKOUT:-$harness}" && pwd)"
out="$(mktemp -d -t ximera-cfg-bake.XXXXXXXX)"
echo "CFG bake outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
export LUAINPUTS="$root/luaxake//:"
unset XM_SETTINGSFILE
for file in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$file")")" = "$root/$file"
done
for file in luaxake-transform-html.lua luaxake-bake.lua; do
  test "$(realpath "$(kpsewhich -progname=luatex -format=lua "$file")")" = "$root/luaxake/$file"
done
cd "$out"
mkdir child
cat > xmCSS.css <<'CSS'
/* CFG-BAKE-CSS */
#probe > span { width: 50%; content: "< & > \\ % # é"; }
@media (min-width: 30em) { .probe { color: red; } }
CSS
cat > child/probe.tex <<'TEX'
\documentclass{ximera}
\title{CFG bake title}
\begin{document}
\begin{abstract}CFG bake abstract.\end{abstract}
\maketitle
CFG bake body.
\youtube{zt9ZJPXPZ0Q}
\begin{minipage}{0.5\textwidth}
Minipage marker.
\end{minipage}
\end{document}
TEX
if [ "$mode" = no-video ]; then
  sed -i '/^\\youtube{zt9ZJPXPZ0Q}$/d' child/probe.tex
  python3 - <<'PY'
from pathlib import Path
p = Path("child/probe.tex")
s = p.read_text(encoding="utf-8")
# Declare outcomes in the preamble, as in the existing author examples.
# TeX4ht's body-time \outcome adapter emits spans rather than sidecar entries.
s = s.replace(r"\title{CFG bake title}", r"""\title{CFG bake title Café}
\outcome{Primary outcome alpha.}
\outcome{Primary outcome beta.}""")
s = s.replace("CFG bake body.", r"""CFG bake body. Café naïve. R\'esum\'e.

Primary outcome list begins.
\displayOutcomes
Primary outcome list ends.
""")
s = s.replace(r"\end{document}", r"""
\begin{minipage}{0.25\textwidth}
Second minipage marker.
\end{minipage}
AfterMinipageMarker.
\end{document}""")
p.write_text(s, encoding="utf-8")
PY
fi
cat > book.tex <<'TEX'
\documentclass{xourse}
\title{CFG bake collection}
\begin{document}
\maketitle
\part{CFG bake part}
\activity{child/probe}
\end{document}
TEX
targets=(book.tex child/probe.tex)
if [ "$mode" = no-video ]; then
  mkdir route absent empty
  sed -i 's|\\activity{child/probe}|\\activity{./route/../child/probe.tex}|' book.tex
  # H25: the two extra cards exercise genuinely absent and explicitly
  # empty abstracts immediately after the existing populated abstract.
  cat > absent/probe.tex <<'TEX'
\documentclass{ximera}
\title{Absent abstract activity}
\outcome{Secondary outcome gamma.}
\outcome{Secondary outcome delta.}
\begin{document}
\maketitle
Absent abstract body marker.
Secondary outcome list begins.
\displayOutcomes
Secondary outcome list ends.
\end{document}
TEX
  cat > empty/blank.tex <<'TEX'
\documentclass{ximera}
\title{Empty abstract activity}
\begin{document}
\begin{abstract}
\end{abstract}
\maketitle
Empty abstract body marker.
\end{document}
TEX
  python3 - <<'PY'
from pathlib import Path
p = Path("book.tex")
s = p.read_text(encoding="utf-8")
s = s.replace(r"\end{document}", r"""\activity{absent/probe}
\activity{empty/blank}
\end{document}""")
p.write_text(s, encoding="utf-8")
PY
  # H29: seed the local sidecars before any book PDF compile; the two
  # standalone PDFs regenerate their respective authored lists as well.
  # The basename fallback is deliberately valid, but must not override
  # either existing activity-local sidecar.
  cat > child/probe.oc <<'TEX'
\item Primary outcome alpha.
\item Primary outcome beta.
TEX
  cat > absent/probe.oc <<'TEX'
\item Secondary outcome gamma.
\item Secondary outcome delta.
TEX
  cat > probe.oc <<'TEX'
\item Fallback decoy outcome.
TEX
  targets+=(absent/probe.tex empty/blank.tex)
fi
if ! texlua "$root/luaxake/luaxake" bake --compile pdf,html --noclean -j 1 --configfile "$root/ximera.cfg" "${targets[@]}" > bake.txt 2>&1; then
  tail -n 100 bake.txt
  exit 1
fi
python3 "$harness/tests/regression/lib/inspect-cfg-bake.py" "$mode" "$out"
echo "PASS: real LuaXake cfg bake contract"
