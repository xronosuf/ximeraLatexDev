#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d -t ximera-structural-roles.XXXXXXXX)"
echo "Structural fixture outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
for file in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$file")")" = "$root/$file"
done
for doc in structural-book structural-problems; do
  mkdir "$out/$doc"
  (
    cd "$out/$doc"
    cp "$root/tests/regression/structural-fixtures/"*.tex .
    for pass in 1 2; do
      if ! pdflatex -interaction=nonstopmode -halt-on-error -file-line-error "$doc.tex" > "pdf-$pass.txt" 2>&1; then
        tail -n 80 "pdf-$pass.txt"; exit 1
      fi
    done
    grep -q "STRUCTURAL-.*-COMPLETE" pdf-2.txt
    if [ "$doc" = structural-book ]; then
      python3 - <<'PY'
from pathlib import Path
s = Path("structural-book.toc").read_text()
# Each title is still represented in the ToC even if its formatter omitted it.
if s.count("Structural child") != 6:
    raise SystemExit("Expected six child ToC entries:\n" + s)
print("PASS: six child ToC entries retained")
PY
    fi
    mkdir html
    cp ./*.tex html/
    for aux in ./*.oc ./*.ids; do
      if [ -f "$aux" ]; then cp "$aux" html/; fi
    done
    (
      cd html
      if ! make4ht -l -c ximera -f html5+dvisvgm_hashes -s "$doc.tex" 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1; then
        tail -n 80 html.txt; exit 1
      fi
    )
    python3 - "$doc" <<'PY'
from html.parser import HTMLParser
from pathlib import Path
import sys
class Structure(HTMLParser):
    def __init__(self):
        super().__init__()
        self.cards = []
        self.parts = []
        self.problems = []
    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        classes = set(attrs.get("class", "").split())
        if tag == "a" and {"activity", "card"}.issubset(classes):
            self.cards.append((classes - {"activity", "card"}, attrs.get("href"), attrs.get("data-options")))
        if tag == "h1" and {"card", "part"}.issubset(classes):
            self.parts.append(attrs.get("id"))
        if tag == "div" and "problem-environment" in classes:
            self.problems.append((attrs.get("id"), attrs.get("numbered", "").strip()))
doc = sys.argv[1]
p = Structure()
p.feed(Path("html", doc + ".html").read_text(encoding="utf-8"))
if doc == "structural-book":
    roles = [set(), {"chapter"}, {"section"}, {"practice"}, {"section"}, set()]
    expected = [(r, "structural-child", "") for r in roles]
    if p.cards != expected or p.parts != ["part1"]:
        raise SystemExit(f"Unexpected cards or parts: {p.cards!r} {p.parts!r}")
else:
    numbers = ["1", "1.1", "1.2", "2", "2.1", "3"]
    expected = [(f"problem{i}", n) for i, n in enumerate(numbers, 1)]
    if p.problems != expected:
        raise SystemExit(f"Unexpected problem numbering or IDs: {p.problems!r}")
print("PASS: " + doc + " PDF assertions and HTML structure")
PY
  )
done
echo "Structural-role fixtures passed: $out"
