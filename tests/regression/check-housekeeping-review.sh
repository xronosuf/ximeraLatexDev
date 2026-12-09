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
\documentclass[notoc,nonewpage,instructornotes=hide]{xourse}
\title{Collection fixture}
\author{Alice \and Alex}
\renewcommand{\xmAuthorTextStyle}{\typeout{HOUSEKEEPING-BOOK-AUTHOR-STYLE}\sffamily}
\renewcommand{\xmPracticeTitleFormat}[4]{\typeout{PRACTICE-RENDER-#1}#4}
\makeatletter
\newcommand{\assertauthor}[1]{%
  \def\fixtureExpectedAuthor{#1}%
  \ifx\@author\fixtureExpectedAuthor\else
    \PackageError{housekeeping-fixture}{Expected author #1, got \@author}{}%
  \fi}
\makeatother
\begin{document}
\assertauthor{Alice \and Alex}
\maketitle
\assertauthor{Alice \and Alex}
\chapterstyle
\activity{inherited.tex}
\sectionstyle
\activity{override.tex}
\assertauthor{Alice \and Alex}
\practice{practice.tex}
\assertauthor{Alice \and Alex}
\activity{inherited.tex}
\assertauthor{Alice \and Alex}
\ifxmShowXourseTOC\PackageError{housekeeping-fixture}{notoc failed}{}\fi
\ifxmBreakAfterActivity\PackageError{housekeeping-fixture}{nonewpage failed}{}\fi
\ifxmShowInstructorNotes\PackageError{housekeeping-fixture}{Xourse failed to forward instructor hide option}{}\fi
\typeout{HOUSEKEEPING-BOOK-COMPLETE}
\end{document}
TEX
for child in inherited override practice; do
  case "$child" in
    inherited) author="" ; expected='Alice \and Alex' ;;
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
  \typeout{HOUSEKEEPING-BACKEND-HTML}
  \ifdefined\HCode\else\PackageError{housekeeping-fixture}{HTML backend without HCode}{}\fi
  \htmlOnly{\stepcounter{diagnosticCount}}
  \assertcount{1}
  \pdfOnly{\PackageError{housekeeping-fixture}{PDF command in HTML}{}}
\else
  \typeout{HOUSEKEEPING-BACKEND-PDF}
  \ifdefined\HCode\PackageError{housekeeping-fixture}{HCode in PDF backend}{}\fi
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
  \begin{onlyHtml}
    \stepcounter{diagnosticCount}HiddenOnlyHtmlMarker
  \end{onlyHtml}
  \begin{onlineOnly}
    \stepcounter{diagnosticCount}HiddenOnlineOnlyMarker
  \end{onlineOnly}
  \assertcount{4}
  {\xmShowHtmlOnlyInPdftrue
    \begin{onlineOnly}
      \stepcounter{diagnosticCount}VisibleOnlineOnlyMarker
    \end{onlineOnly}
    \begin{onlyHtml}
      \stepcounter{diagnosticCount}VisibleOnlyHtmlMarker
    \end{onlyHtml}
  }
  \assertcount{6}
  \ifxmShowHtmlOnlyInPdf
    \PackageError{housekeeping-fixture}{Diagnostic setting leaked from group}{}
  \fi
\fi
\typeout{HOUSEKEEPING-DIAGNOSTIC-COMPLETE}
\end{document}
TEX
cat > rendering.tex <<'TEX'
\documentclass{ximera}
\title{Rendering fixture}
\author{Alice \and Bob \and Carol}
% Check that Ximera did not replace the standard command globally.
\def\fixturePlainAnd{and }
\ifx\and\fixturePlainAnd
  \PackageError{housekeeping-fixture}{Global author separator replacement}{}
\fi
% Also verify that local author rendering preserves a caller's definition.
\def\and{OutsideAuthorSeparator}
\let\fixtureOutsideAnd\and
\newcommand{\assertAndScope}{%
  \ifx\and\fixtureOutsideAnd\else
    \PackageError{housekeeping-fixture}{Author separator leaked outside rendering}{}
  \fi}
\renewcommand{\xmAuthorTextStyle}{\typeout{HOUSEKEEPING-ACTIVITY-AUTHOR-STYLE}\ttfamily}
\outcome{HousekeepingOutcomeMarker}
\renewcommand{\outcomeHeader}{HousekeepingOutcomeHeading}
\newcommand{\fixtureLink}{\link[NamedStoredLink]{https://example.org/stored}}
\begin{document}
\begin{abstract}Fixture.\end{abstract}
\maketitle
\assertAndScope
\displayOutcomes
\link{https://example.org/plain}
\link*{https://example.org/plainstar}
\fixtureLink
\link*[NamedStarLink]{https://example.org/star}
\typeout{HOUSEKEEPING-RENDERING-COMPLETE}
\end{document}
TEX
cat > legacy-prompt.tex <<'TEX'
\documentclass[handout,xake]{ximera}
\title{Retired xake option fixture}
\begin{document}
\begin{abstract}Fixture.\end{abstract}
\maketitle
\ifonline\else
  \ifxmShowPrompts\PackageError{housekeeping-fixture}{Obsolete xake changed handout prompt visibility}{}\fi
  \ifxmStylePrompts\else\PackageError{housekeeping-fixture}{Obsolete xake changed prompt style}{}\fi
\fi
\begin{prompt}
\typeout{HOUSEKEEPING-LEGACY-PROMPT-VISIBLE}
LegacyPromptMarker
\end{prompt}
\typeout{HOUSEKEEPING-LEGACY-PROMPT-COMPLETE}
\end{document}
TEX
for doc in book diagnostic rendering legacy-prompt; do
  if ! pdflatex -interaction=nonstopmode -halt-on-error -file-line-error "$doc.tex" > "$doc.pdf.txt" 2>&1; then
    tail -n 60 "$doc.pdf.txt"
    exit 1
  fi
done
grep -q HOUSEKEEPING-BOOK-COMPLETE book.pdf.txt
grep -q HOUSEKEEPING-DIAGNOSTIC-COMPLETE diagnostic.pdf.txt
python3 - <<'PY'
import shutil, subprocess
if shutil.which("pdftotext"):
    cmd = ["pdftotext", "diagnostic.pdf", "-"]
elif shutil.which("mutool"):
    cmd = ["mutool", "draw", "-F", "txt", "-o", "-", "diagnostic.pdf"]
else:
    raise SystemExit("PDF text extractor not available")
s = "".join(subprocess.check_output(cmd, text=True).split())
for marker in ("VisibleOnlineOnlyMarker", "VisibleOnlyHtmlMarker", "LocalDiagnosticEnvironmentMarker"):
    if marker not in s:
        raise SystemExit(f"Missing diagnostic PDF marker: {marker}")
for marker in ("HiddenOnlyHtmlMarker", "HiddenOnlineOnlyMarker", "HiddenAfterGroupMarker"):
    if marker in s:
        raise SystemExit(f"Unexpected diagnostic PDF marker: {marker}")
print("PASS: HTML-only environment visibility, local scope and hidden side effects")
PY
grep -q HOUSEKEEPING-BACKEND-PDF diagnostic.pdf.txt
grep -q HOUSEKEEPING-RENDERING-COMPLETE rendering.pdf.txt
test "$(grep -c '^HOUSEKEEPING-BOOK-AUTHOR-STYLEgrep -q HOUSEKEEPING-LEGACY-PROMPT-COMPLETE legacy-prompt.log
grep -q 'Obsolete xake option ignored' legacy-prompt.log
if grep -q '^HOUSEKEEPING-LEGACY-PROMPT-VISIBLE' legacy-prompt.log; then
  echo "Obsolete xake option exposed a handout prompt"; exit 1
fi
test "$(grep -c '^PRACTICE-RENDER-section' book.pdf.txt)" = 1
test "$(grep -c '^PRACTICE-RENDER-' book.pdf.txt)" = 1
test "$(grep -c '^BODY-inherited' book.pdf.txt)" = 2
grep -q '^BODY-override' book.pdf.txt
grep -q '^BODY-practice' book.pdf.txt
mkdir html
cp *.tex html/
for aux in *.oc *.ids; do
  if [ -f "$aux" ]; then cp "$aux" html/; fi
done
cd html
for doc in book diagnostic rendering legacy-prompt; do
  if ! make4ht -l -c ximera -f html5+dvisvgm_hashes -s "$doc.tex" 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > "$doc.html.txt" 2>&1; then
    tail -n 60 "$doc.html.txt"
    exit 1
  fi
done
# make4ht may suppress TeX typeout messages on stdout; inspect the actual TeX log.
grep -q HOUSEKEEPING-BOOK-COMPLETE book.log
grep -q HOUSEKEEPING-DIAGNOSTIC-COMPLETE diagnostic.log
grep -q HOUSEKEEPING-BACKEND-HTML diagnostic.log
grep -q HOUSEKEEPING-RENDERING-COMPLETE rendering.log
if grep -Eq '^HOUSEKEEPING-(BOOK|ACTIVITY)-AUTHOR-STYLE
grep -q HOUSEKEEPING-LEGACY-PROMPT-COMPLETE legacy-prompt.log
grep -q '^HOUSEKEEPING-LEGACY-PROMPT-VISIBLE' legacy-prompt.log
if grep -Eq '^BODY-(inherited|override|practice)' book.log; then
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
for card, role in zip(p.cards, ["chapter", "section", "practice", "section"]):
    if role not in card.get("class", "").split():
        raise SystemExit(f"Missing {role} card role: {card!r}")
print("PASS: ordered HTML activity/practice cards and roles without child body inclusion")
class AuthorMeta(HTMLParser):
    def __init__(self):
        super().__init__()
        self.authors = []
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == "meta" and a.get("name") == "author":
            self.authors.append(" ".join(a.get("content", "").split()))
for doc, expected in (("book", "Alice and Alex"), ("rendering", "Alice and Bob and Carol"), ("diagnostic", "")):
    meta = AuthorMeta()
    meta.feed(Path(doc+".html").read_text(encoding="utf-8"))
    assert meta.authors == [expected], (doc, meta.authors)
print("PASS: plain HTML author metadata, including multiple authors and empty default")
class Rendering(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links = {}
        self.outcome_classes = []
        self.data = []
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == "a" and a.get("href", "").startswith("https://example.org/"):
            self.links[a["href"]] = a.get("target")
        if tag == "div":
            self.outcome_classes.extend(c for c in a.get("class", "").split() if c in {"outcomeHead", "outcomeContent"})
    def handle_data(self, data):
        self.data.append(data)
r = Rendering()
r.feed(Path("rendering.html").read_text(encoding="utf-8"))
expected_links = {
    "https://example.org/plain": "_blank",
    "https://example.org/plainstar": None,
    "https://example.org/stored": "_blank",
    "https://example.org/star": None,
}
if r.links != expected_links:
    raise SystemExit(f"Unexpected HTML links: {r.links!r}")
if r.outcome_classes != ["outcomeHead", "outcomeContent"]:
    raise SystemExit(f"Unexpected outcome containers: {r.outcome_classes!r}")
data = "".join("".join(r.data).split())
for marker in ("HousekeepingOutcomeMarker", "HousekeepingOutcomeHeading", "NamedStoredLink", "NamedStarLink"):
    if marker not in data:
        raise SystemExit(f"Missing HTML rendering marker: {marker}")
print("PASS: link signatures, targets, and outcome rendering")
PY
echo "Housekeeping fixture passed: $out"
 book.pdf.txt)" = 1
test "$(grep -c '^HOUSEKEEPING-ACTIVITY-AUTHOR-STYLEgrep -q HOUSEKEEPING-LEGACY-PROMPT-COMPLETE legacy-prompt.log
grep -q 'Obsolete xake option ignored' legacy-prompt.log
if grep -q '^HOUSEKEEPING-LEGACY-PROMPT-VISIBLE' legacy-prompt.log; then
  echo "Obsolete xake option exposed a handout prompt"; exit 1
fi
test "$(grep -c '^PRACTICE-RENDER-section' book.pdf.txt)" = 1
test "$(grep -c '^PRACTICE-RENDER-' book.pdf.txt)" = 1
test "$(grep -c '^BODY-inherited' book.pdf.txt)" = 2
grep -q '^BODY-override' book.pdf.txt
grep -q '^BODY-practice' book.pdf.txt
mkdir html
cp *.tex html/
for aux in *.oc *.ids; do
  if [ -f "$aux" ]; then cp "$aux" html/; fi
done
cd html
for doc in book diagnostic rendering legacy-prompt; do
  if ! make4ht -l -c ximera -f html5+dvisvgm_hashes -s "$doc.tex" 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > "$doc.html.txt" 2>&1; then
    tail -n 60 "$doc.html.txt"
    exit 1
  fi
done
# make4ht may suppress TeX typeout messages on stdout; inspect the actual TeX log.
grep -q HOUSEKEEPING-BOOK-COMPLETE book.log
grep -q HOUSEKEEPING-DIAGNOSTIC-COMPLETE diagnostic.log
grep -q HOUSEKEEPING-BACKEND-HTML diagnostic.log
grep -q HOUSEKEEPING-RENDERING-COMPLETE rendering.log
grep -q HOUSEKEEPING-LEGACY-PROMPT-COMPLETE legacy-prompt.log
grep -q '^HOUSEKEEPING-LEGACY-PROMPT-VISIBLE' legacy-prompt.log
if grep -Eq '^BODY-(inherited|override|practice)' book.log; then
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
for card, role in zip(p.cards, ["chapter", "section", "practice", "section"]):
    if role not in card.get("class", "").split():
        raise SystemExit(f"Missing {role} card role: {card!r}")
print("PASS: ordered HTML activity/practice cards and roles without child body inclusion")
class Rendering(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links = {}
        self.outcome_classes = []
        self.data = []
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == "a" and a.get("href", "").startswith("https://example.org/"):
            self.links[a["href"]] = a.get("target")
        if tag == "div":
            self.outcome_classes.extend(c for c in a.get("class", "").split() if c in {"outcomeHead", "outcomeContent"})
    def handle_data(self, data):
        self.data.append(data)
r = Rendering()
r.feed(Path("rendering.html").read_text(encoding="utf-8"))
expected_links = {
    "https://example.org/plain": "_blank",
    "https://example.org/plainstar": None,
    "https://example.org/stored": "_blank",
    "https://example.org/star": None,
}
if r.links != expected_links:
    raise SystemExit(f"Unexpected HTML links: {r.links!r}")
if r.outcome_classes != ["outcomeHead", "outcomeContent"]:
    raise SystemExit(f"Unexpected outcome containers: {r.outcome_classes!r}")
data = "".join("".join(r.data).split())
for marker in ("HousekeepingOutcomeMarker", "HousekeepingOutcomeHeading", "NamedStoredLink", "NamedStarLink"):
    if marker not in data:
        raise SystemExit(f"Missing HTML rendering marker: {marker}")
print("PASS: link signatures, targets, and outcome rendering")
PY
echo "Housekeeping fixture passed: $out"
 rendering.pdf.txt)" = 1
python3 - <<'PY'
import shutil, subprocess
for doc, expected in (("book", "AliceandAlex"), ("rendering", "AliceandBobandCarol")):
    cmd = ["pdftotext", doc+".pdf", "-"] if shutil.which("pdftotext") else ["mutool", "draw", "-F", "txt", "-o", "-", doc+".pdf"]
    actual = "".join(subprocess.check_output(cmd, text=True).split())
    assert expected in actual, (doc, actual)
    assert "OutsideAuthorSeparator" not in actual, doc
print("PASS: scoped PDF author separators and author-style hooks")
PY
grep -q HOUSEKEEPING-LEGACY-PROMPT-COMPLETE legacy-prompt.log
grep -q 'Obsolete xake option ignored' legacy-prompt.log
if grep -q '^HOUSEKEEPING-LEGACY-PROMPT-VISIBLE' legacy-prompt.log; then
  echo "Obsolete xake option exposed a handout prompt"; exit 1
fi
test "$(grep -c '^PRACTICE-RENDER-section' book.pdf.txt)" = 1
test "$(grep -c '^PRACTICE-RENDER-' book.pdf.txt)" = 1
test "$(grep -c '^BODY-inherited' book.pdf.txt)" = 2
grep -q '^BODY-override' book.pdf.txt
grep -q '^BODY-practice' book.pdf.txt
mkdir html
cp *.tex html/
for aux in *.oc *.ids; do
  if [ -f "$aux" ]; then cp "$aux" html/; fi
done
cd html
for doc in book diagnostic rendering legacy-prompt; do
  if ! make4ht -l -c ximera -f html5+dvisvgm_hashes -s "$doc.tex" 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > "$doc.html.txt" 2>&1; then
    tail -n 60 "$doc.html.txt"
    exit 1
  fi
done
# make4ht may suppress TeX typeout messages on stdout; inspect the actual TeX log.
grep -q HOUSEKEEPING-BOOK-COMPLETE book.log
grep -q HOUSEKEEPING-DIAGNOSTIC-COMPLETE diagnostic.log
grep -q HOUSEKEEPING-BACKEND-HTML diagnostic.log
grep -q HOUSEKEEPING-RENDERING-COMPLETE rendering.log
grep -q HOUSEKEEPING-LEGACY-PROMPT-COMPLETE legacy-prompt.log
grep -q '^HOUSEKEEPING-LEGACY-PROMPT-VISIBLE' legacy-prompt.log
if grep -Eq '^BODY-(inherited|override|practice)' book.log; then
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
for card, role in zip(p.cards, ["chapter", "section", "practice", "section"]):
    if role not in card.get("class", "").split():
        raise SystemExit(f"Missing {role} card role: {card!r}")
print("PASS: ordered HTML activity/practice cards and roles without child body inclusion")
class Rendering(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links = {}
        self.outcome_classes = []
        self.data = []
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == "a" and a.get("href", "").startswith("https://example.org/"):
            self.links[a["href"]] = a.get("target")
        if tag == "div":
            self.outcome_classes.extend(c for c in a.get("class", "").split() if c in {"outcomeHead", "outcomeContent"})
    def handle_data(self, data):
        self.data.append(data)
r = Rendering()
r.feed(Path("rendering.html").read_text(encoding="utf-8"))
expected_links = {
    "https://example.org/plain": "_blank",
    "https://example.org/plainstar": None,
    "https://example.org/stored": "_blank",
    "https://example.org/star": None,
}
if r.links != expected_links:
    raise SystemExit(f"Unexpected HTML links: {r.links!r}")
if r.outcome_classes != ["outcomeHead", "outcomeContent"]:
    raise SystemExit(f"Unexpected outcome containers: {r.outcome_classes!r}")
data = "".join("".join(r.data).split())
for marker in ("HousekeepingOutcomeMarker", "HousekeepingOutcomeHeading", "NamedStoredLink", "NamedStarLink"):
    if marker not in data:
        raise SystemExit(f"Missing HTML rendering marker: {marker}")
print("PASS: link signatures, targets, and outcome rendering")
PY
echo "Housekeeping fixture passed: $out"
 book.log rendering.log; then
  echo "PDF author styling ran during HTML metadata emission"; exit 1
fi
grep -q HOUSEKEEPING-LEGACY-PROMPT-COMPLETE legacy-prompt.log
grep -q '^HOUSEKEEPING-LEGACY-PROMPT-VISIBLE' legacy-prompt.log
if grep -Eq '^BODY-(inherited|override|practice)' book.log; then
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
for card, role in zip(p.cards, ["chapter", "section", "practice", "section"]):
    if role not in card.get("class", "").split():
        raise SystemExit(f"Missing {role} card role: {card!r}")
print("PASS: ordered HTML activity/practice cards and roles without child body inclusion")
class Rendering(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links = {}
        self.outcome_classes = []
        self.data = []
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == "a" and a.get("href", "").startswith("https://example.org/"):
            self.links[a["href"]] = a.get("target")
        if tag == "div":
            self.outcome_classes.extend(c for c in a.get("class", "").split() if c in {"outcomeHead", "outcomeContent"})
    def handle_data(self, data):
        self.data.append(data)
r = Rendering()
r.feed(Path("rendering.html").read_text(encoding="utf-8"))
expected_links = {
    "https://example.org/plain": "_blank",
    "https://example.org/plainstar": None,
    "https://example.org/stored": "_blank",
    "https://example.org/star": None,
}
if r.links != expected_links:
    raise SystemExit(f"Unexpected HTML links: {r.links!r}")
if r.outcome_classes != ["outcomeHead", "outcomeContent"]:
    raise SystemExit(f"Unexpected outcome containers: {r.outcome_classes!r}")
data = "".join("".join(r.data).split())
for marker in ("HousekeepingOutcomeMarker", "HousekeepingOutcomeHeading", "NamedStoredLink", "NamedStarLink"):
    if marker not in data:
        raise SystemExit(f"Missing HTML rendering marker: {marker}")
print("PASS: link signatures, targets, and outcome rendering")
PY
echo "Housekeeping fixture passed: $out"
 book.pdf.txt)" = 1
test "$(grep -c '^HOUSEKEEPING-ACTIVITY-AUTHOR-STYLEgrep -q HOUSEKEEPING-LEGACY-PROMPT-COMPLETE legacy-prompt.log
grep -q 'Obsolete xake option ignored' legacy-prompt.log
if grep -q '^HOUSEKEEPING-LEGACY-PROMPT-VISIBLE' legacy-prompt.log; then
  echo "Obsolete xake option exposed a handout prompt"; exit 1
fi
test "$(grep -c '^PRACTICE-RENDER-section' book.pdf.txt)" = 1
test "$(grep -c '^PRACTICE-RENDER-' book.pdf.txt)" = 1
test "$(grep -c '^BODY-inherited' book.pdf.txt)" = 2
grep -q '^BODY-override' book.pdf.txt
grep -q '^BODY-practice' book.pdf.txt
mkdir html
cp *.tex html/
for aux in *.oc *.ids; do
  if [ -f "$aux" ]; then cp "$aux" html/; fi
done
cd html
for doc in book diagnostic rendering legacy-prompt; do
  if ! make4ht -l -c ximera -f html5+dvisvgm_hashes -s "$doc.tex" 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > "$doc.html.txt" 2>&1; then
    tail -n 60 "$doc.html.txt"
    exit 1
  fi
done
# make4ht may suppress TeX typeout messages on stdout; inspect the actual TeX log.
grep -q HOUSEKEEPING-BOOK-COMPLETE book.log
grep -q HOUSEKEEPING-DIAGNOSTIC-COMPLETE diagnostic.log
grep -q HOUSEKEEPING-BACKEND-HTML diagnostic.log
grep -q HOUSEKEEPING-RENDERING-COMPLETE rendering.log
grep -q HOUSEKEEPING-LEGACY-PROMPT-COMPLETE legacy-prompt.log
grep -q '^HOUSEKEEPING-LEGACY-PROMPT-VISIBLE' legacy-prompt.log
if grep -Eq '^BODY-(inherited|override|practice)' book.log; then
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
for card, role in zip(p.cards, ["chapter", "section", "practice", "section"]):
    if role not in card.get("class", "").split():
        raise SystemExit(f"Missing {role} card role: {card!r}")
print("PASS: ordered HTML activity/practice cards and roles without child body inclusion")
class Rendering(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links = {}
        self.outcome_classes = []
        self.data = []
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == "a" and a.get("href", "").startswith("https://example.org/"):
            self.links[a["href"]] = a.get("target")
        if tag == "div":
            self.outcome_classes.extend(c for c in a.get("class", "").split() if c in {"outcomeHead", "outcomeContent"})
    def handle_data(self, data):
        self.data.append(data)
r = Rendering()
r.feed(Path("rendering.html").read_text(encoding="utf-8"))
expected_links = {
    "https://example.org/plain": "_blank",
    "https://example.org/plainstar": None,
    "https://example.org/stored": "_blank",
    "https://example.org/star": None,
}
if r.links != expected_links:
    raise SystemExit(f"Unexpected HTML links: {r.links!r}")
if r.outcome_classes != ["outcomeHead", "outcomeContent"]:
    raise SystemExit(f"Unexpected outcome containers: {r.outcome_classes!r}")
data = "".join("".join(r.data).split())
for marker in ("HousekeepingOutcomeMarker", "HousekeepingOutcomeHeading", "NamedStoredLink", "NamedStarLink"):
    if marker not in data:
        raise SystemExit(f"Missing HTML rendering marker: {marker}")
print("PASS: link signatures, targets, and outcome rendering")
PY
echo "Housekeeping fixture passed: $out"
 rendering.pdf.txt)" = 1
python3 - <<'PY'
import shutil, subprocess
for doc, expected in (("book", "AliceandAlex"), ("rendering", "AliceandBobandCarol")):
    cmd = ["pdftotext", doc+".pdf", "-"] if shutil.which("pdftotext") else ["mutool", "draw", "-F", "txt", "-o", "-", doc+".pdf"]
    actual = "".join(subprocess.check_output(cmd, text=True).split())
    assert expected in actual, (doc, actual)
    assert "OutsideAuthorSeparator" not in actual, doc
print("PASS: scoped PDF author separators and author-style hooks")
PY
grep -q HOUSEKEEPING-LEGACY-PROMPT-COMPLETE legacy-prompt.log
grep -q 'Obsolete xake option ignored' legacy-prompt.log
if grep -q '^HOUSEKEEPING-LEGACY-PROMPT-VISIBLE' legacy-prompt.log; then
  echo "Obsolete xake option exposed a handout prompt"; exit 1
fi
test "$(grep -c '^PRACTICE-RENDER-section' book.pdf.txt)" = 1
test "$(grep -c '^PRACTICE-RENDER-' book.pdf.txt)" = 1
test "$(grep -c '^BODY-inherited' book.pdf.txt)" = 2
grep -q '^BODY-override' book.pdf.txt
grep -q '^BODY-practice' book.pdf.txt
mkdir html
cp *.tex html/
for aux in *.oc *.ids; do
  if [ -f "$aux" ]; then cp "$aux" html/; fi
done
cd html
for doc in book diagnostic rendering legacy-prompt; do
  if ! make4ht -l -c ximera -f html5+dvisvgm_hashes -s "$doc.tex" 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > "$doc.html.txt" 2>&1; then
    tail -n 60 "$doc.html.txt"
    exit 1
  fi
done
# make4ht may suppress TeX typeout messages on stdout; inspect the actual TeX log.
grep -q HOUSEKEEPING-BOOK-COMPLETE book.log
grep -q HOUSEKEEPING-DIAGNOSTIC-COMPLETE diagnostic.log
grep -q HOUSEKEEPING-BACKEND-HTML diagnostic.log
grep -q HOUSEKEEPING-RENDERING-COMPLETE rendering.log
grep -q HOUSEKEEPING-LEGACY-PROMPT-COMPLETE legacy-prompt.log
grep -q '^HOUSEKEEPING-LEGACY-PROMPT-VISIBLE' legacy-prompt.log
if grep -Eq '^BODY-(inherited|override|practice)' book.log; then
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
for card, role in zip(p.cards, ["chapter", "section", "practice", "section"]):
    if role not in card.get("class", "").split():
        raise SystemExit(f"Missing {role} card role: {card!r}")
print("PASS: ordered HTML activity/practice cards and roles without child body inclusion")
class Rendering(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links = {}
        self.outcome_classes = []
        self.data = []
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == "a" and a.get("href", "").startswith("https://example.org/"):
            self.links[a["href"]] = a.get("target")
        if tag == "div":
            self.outcome_classes.extend(c for c in a.get("class", "").split() if c in {"outcomeHead", "outcomeContent"})
    def handle_data(self, data):
        self.data.append(data)
r = Rendering()
r.feed(Path("rendering.html").read_text(encoding="utf-8"))
expected_links = {
    "https://example.org/plain": "_blank",
    "https://example.org/plainstar": None,
    "https://example.org/stored": "_blank",
    "https://example.org/star": None,
}
if r.links != expected_links:
    raise SystemExit(f"Unexpected HTML links: {r.links!r}")
if r.outcome_classes != ["outcomeHead", "outcomeContent"]:
    raise SystemExit(f"Unexpected outcome containers: {r.outcome_classes!r}")
data = "".join("".join(r.data).split())
for marker in ("HousekeepingOutcomeMarker", "HousekeepingOutcomeHeading", "NamedStoredLink", "NamedStarLink"):
    if marker not in data:
        raise SystemExit(f"Missing HTML rendering marker: {marker}")
print("PASS: link signatures, targets, and outcome rendering")
PY
echo "Housekeeping fixture passed: $out"
