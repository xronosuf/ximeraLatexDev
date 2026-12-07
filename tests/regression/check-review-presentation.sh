#!/usr/bin/env bash
# Targeted review tests: inherited layout, math styles, metadata, and counters.
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d /tmp/ximera-review-presentation.XXXXXXXX)"
echo "Review presentation outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:${TEXINPUTS:-}"
cd "$out"
test "$(realpath "$(kpsewhich ximera.cls)")" = "$root/ximera.cls"
cat > layout-reference.tex <<'TEX'
\documentclass{article}
\typeout{REVIEW-LAYOUT:para=\the\parindent,\the\parskip}
\typeout{REVIEW-LAYOUT:margin=\the\oddsidemargin,\the\evensidemargin}
\typeout{REVIEW-LAYOUT:width=\the\textwidth,head=\the\headheight}
\begin{document}Reference.\end{document}
TEX
cat > review.tex <<'TEX'
\documentclass{ximera}
\title{Review presentation fixture}
\typeout{REVIEW-LAYOUT:para=\the\parindent,\the\parskip}
\typeout{REVIEW-LAYOUT:margin=\the\oddsidemargin,\the\evensidemargin}
\typeout{REVIEW-LAYOUT:width=\the\textwidth,head=\the\headheight}
\newenvironment{MetadataProbe}{}{}
\let\SavedMetadataProbe\MetadataProbe
\license{CC0-1.0}
\acknowledgement{MetadataProbe}
\xmTag{MetadataProbe}
\ifx\SavedMetadataProbe\MetadataProbe\else
  \PackageError{review-fixture}{Metadata changed an existing environment}{}
\fi
\MakeCounter{reviewCounter}
\setcounter{reviewCounter}{12}
\MakeCounter{reviewCounter}
\ifnum\value{reviewCounter}=0\relax\else
  \PackageError{review-fixture}{Counter did not reset}{}
\fi
\begin{document}
\begin{abstract}Review fixture.\end{abstract}
\maketitle
\pdfOnly{%
  \setbox0=\hbox{$\frac{1}{2}$}%
  \setbox2=\hbox{$\displaystyle\frac{1}{2}$}%
  \ifdim\ht0=\ht2\else
    \PackageError{review-fixture}{Inline math not display style}{}%
  \fi
  {\renewcommand{\xmInlineMathStyle}{\textstyle}%
    \setbox0=\hbox{$\frac{1}{2}$}%
    \setbox2=\hbox{$\displaystyle\frac{1}{2}$}%
    \ifdim\ht0<\ht2\else
      \PackageError{review-fixture}{Inline style override failed}{}%
    \fi
  }%
  \setbox0=\hbox{$\textstyle\lim_{x\to0}$}%
  \setbox2=\hbox{$\displaystyle\lim_{x\to0}$}%
  \ifdim\dp0<\dp2\else
    \PackageError{review-fixture}{Limit overrides explicit textstyle}{}%
  \fi
}
Inline \(\frac{1}{2}\), \(\lim_{x\to0}f(x)\), and
\(\frac{\lim_{x\to0}f(x)}{2}\).
\[
  \sum_{n=1}^{10}\frac1n
\]
\begin{equation}
  1+1=2\tag{ReviewEquationTag}\label{review-equation}
\end{equation}
\link[ReviewLinkMarker]{https://example.org/review}.
\begin{MetadataProbe}MetadataProbeMarker.\end{MetadataProbe}
\typeout{REVIEW-PRESENTATION-COMPLETE}
\end{document}
TEX
for doc in layout-reference review; do
  if ! pdflatex -interaction=nonstopmode -halt-on-error -file-line-error "$doc.tex" > "$doc.txt" 2>&1; then
    tail -n 60 "$doc.txt"
    exit 1
  fi
done
grep -q REVIEW-PRESENTATION-COMPLETE review.log
# Separate short diagnostic lines avoid TeX log line wrapping.
grep '^REVIEW-LAYOUT:' layout-reference.log > reference-layout.txt
grep '^REVIEW-LAYOUT:' review.log > review-layout.txt
if ! cmp -s reference-layout.txt review-layout.txt; then
  echo "Inherited layout differs from article; inspect actual lengths:"
  cat reference-layout.txt review-layout.txt
  exit 1
fi
if grep -Eiq 'headheight.*too small' review.log; then
  echo "Header requires a layout adjustment; inspect review.log"
  exit 1
fi
mkdir html
cp review.tex html/
for aux in review.oc review.ids; do
  if [ -f "$aux" ]; then cp "$aux" html/; fi
done
cd html
if ! make4ht -l -c ximera -f html5+dvisvgm_hashes -s review.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1; then
  tail -n 60 html.txt
  exit 1
fi
grep -q REVIEW-PRESENTATION-COMPLETE review.log
grep -q MetadataProbeMarker review.html
grep -q ReviewLinkMarker review.html
grep -q ReviewEquationTag review.html
echo "PASS: review presentation fixture ($out)"
