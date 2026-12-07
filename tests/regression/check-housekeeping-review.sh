#!/usr/bin/env bash
# Focused tests for review-stage author inheritance, backend detection and xourse cards.
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d "${TMPDIR:-/tmp}/ximera-housekeeping.XXXXXXXX")"
echo "Housekeeping test outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:${TEXINPUTS:-}"
for file in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$file")")" = "$root/$file"
done
cd "$out"
cat > book.tex <<'TEX'
\documentclass[notoc,nonewpage]{xourse}
\title{Collection fixture}
\author{Alice}
\makeatletter
\newcommand{\assertauthor}[1]{%
  \edef\fixtureExpectedAuthor{#1}%
  \ifx\@author\fixtureExpectedAuthor\else
    \PackageError{housekeeping-fixture}{Expected author #1, got \@author}{}%
  \fi}
\makeatother
\begin{document}
\assertauthor{Alice}
\maketitle
\assertauthor{Alice}
\activity{inherited.tex}
\activity{override.tex}
\assertauthor{Alice}
\practice{practice.tex}
\assertauthor{Alice}
\activity{inherited.tex}
\assertauthor{Alice}
\ifxmShowXourseTOC\PackageError{housekeeping-fixture}{notoc failed}{}\fi
\ifxmBreakAfterActivity\PackageError{housekeeping-fixture}{nonewpage failed}{}\fi
\typeout{HOUSEKEEPING-BOOK-COMPLETE}
\end{document}
TEX
for child in inherited override practice; do
  case "$child" in
    inherited) author="" ; expected=Alice ;;
    override) author='\author{Bob}' ; expected=Bob ;;
    practice) author='\author{Carol}' ; expected=Carol ;;
  esac
  cat > "$child.tex" <<TEX
\\documentclass{ximera}
\\title{Fixture $child}
$author
\\begin{document}
\\begin{abstract}Fixture.\\end{abstract}
\\maketitle
\\assertauthor{$expected}
\\typeout{BODY-$child}
Body-$child.
\\end{document}
TEX
done
cat > diagnostic.tex <<'TEX'
\documentclass{ximera}
\title{Diagnostic fixture}
\begin{document}
\begin{abstract}Fixture.\end{abstract}
\maketitle
\newcounter{diagnosticCount}
\newcommand{\assertcount}[1]{\ifnum\value{diagnosticCount}=#1\relax\else
  \PackageError{housekeeping-fixture}{Unexpected diagnostic count}{}\fi}
\ifonline
  \htmlOnly{\stepcounter{diagnosticCount}}
  \assertcount{1}
  \pdfOnly{\PackageError{housekeeping-fixture}{PDF command in HTML}{}}
\else
  \htmlOnly{\stepcounter{diagnosticCount}}
  \assertcount{0}
  {\xmShowHtmlOnlyInPdftrue
    \ifonline\PackageError{housekeeping-fixture}{Diagnostic changed backend}{}\fi
    \htmlOnly{\stepcounter{diagnosticCount}LocalDiagnosticMarker}
    \begin{onlyHtml}LocalDiagnosticEnvironmentMarker\end{onlyHtml}}
  \assertcount{1}
  \htmlOnly{\stepcounter{diagnosticCount}HiddenAfterGroupMarker}
  \assertcount{1}
  \xmShowHtmlOnlyInPdftrue
  \htmlOnly{\stepcounter{diagnosticCount}GlobalDiagnosticMarker}
  \assertcount{2}
  \xmShowHtmlOnlyInPdffalse
\fi
\typeout{HOUSEKEEPING-DIAGNOSTIC-COMPLETE}
\end{document}
TEX
for doc in book diagnostic; do
  if ! pdflatex -interaction=nonstopmode -halt-on-error -file-line-error "$doc.tex" > "$doc.pdf.txt" 2>&1; then
    tail -n 60 "$doc.pdf.txt"
    exit 1
  fi
done
grep -q HOUSEKEEPING-BOOK-COMPLETE book.pdf.txt
grep -q HOUSEKEEPING-DIAGNOSTIC-COMPLETE diagnostic.pdf.txt
test "$(grep -c '^BODY-inherited' book.pdf.txt)" = 2
grep -q '^BODY-override' book.pdf.txt
grep -q '^BODY-practice' book.pdf.txt
mkdir html
cp *.tex html/
for aux in *.oc *.ids; do
  if [ -f "$aux" ]; then cp "$aux" html/; fi
done
cd html
for doc in book diagnostic; do
  if ! make4ht -l -c ximera -f html5+dvisvgm_hashes -s "$doc.tex" 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > "$doc.html.txt" 2>&1; then
    tail -n 60 "$doc.html.txt"
    exit 1
  fi
done
grep -q HOUSEKEEPING-BOOK-COMPLETE book.html.txt
grep -q HOUSEKEEPING-DIAGNOSTIC-COMPLETE diagnostic.html.txt
if grep -Eq '^BODY-(inherited|override|practice)' book.html.txt; then
  echo "Unexpected child body inclusion during HTML compilation"
  exit 1
fi
python3 - <<'PY'
from html.parser import HTMLParser
from pathlib import Path
class Cards(HTMLParser):
    def __init__(self):
        super().__init__()
        self.cards = []
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == "a" and {"activity", "card"} <= set(a.get("class", "").split()):
            self.cards.append(a)
p = Cards()
p.feed(Path("book.html").read_text(encoding="utf-8"))
expected = ["inherited.tex", "override.tex", "practice.tex", "inherited.tex"]
if [a.get("href") for a in p.cards] != expected:
    raise SystemExit(f"Unexpected cards: {p.cards!r}")
if "practice" not in p.cards[2].get("class", "").split():
    raise SystemExit("Missing practice card role")
print("PASS: ordered HTML activity/practice cards without child body inclusion")
PY
echo "Housekeeping fixture passed: $out"
