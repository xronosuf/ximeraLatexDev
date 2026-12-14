#!/usr/bin/env bash
# Targeted HTML review regressions; compile locally without publishing.
set -euo pipefail
harness="$(cd "$(dirname "$0")/../.." && pwd)"
root="$(cd "${XM_TEST_CHECKOUT:-$harness}" && pwd)"
out="$(mktemp -d -t ximera-html-review.XXXXXXXX)"
echo "HTML review outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
export LUAINPUTS="$root/luaxake//:"
unset XM_SETTINGSFILE
for file in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$file")")" = "$root/$file"
done
for file in luaxake-transform-html.lua luaxake-bake.lua; do
  test "$(realpath "$(kpsewhich -progname=luatex -format=lua "$file")")" = "$root/luaxake/$file"
done
source "$harness/tests/regression/lib/review-build.sh"
cd "$out"
cat > body.tex <<'TEX'
\title{HTML review fixture}
\begin{document}
\begin{abstract}Review fixture abstract.\end{abstract}
\maketitle
\mbox{BeforeReviewMarker}.
{\begin{hallmosEnv}[ignored]\mbox{HallmosFirstMarker}.\end{hallmosEnv}}
\hallmos{\mbox{HallmosSecondMarker}.}
\begin{hallmosEnv}\mbox{HallmosThirdMarker}.\end{hallmosEnv}
\begin{validator}\mbox{ValidatorFirstMarker}. $1=\answer{1}$.\end{validator}
\begin{validator}[\PackageError{fixture}{GroupCodeMustNotExecute}{}]
\mbox{ValidatorSecondMarker}. $2=\answer[validator=fixtureCheck]{2}$.
\end{validator}
First note\footnote{\mbox{FootnoteFirstMarker} with $x^2$ and \href{https://example.com}{\mbox{LinkMarker}}.}.
{\xmUsePopoverFootnotesfalse
Second note\footnote{\mbox{FootnoteSecondMarker}.}.}
Third note\footnote{\mbox{FootnoteThirdMarker}.}.
\mbox{AfterReviewMarker}.
\end{document}
TEX
cat > none.tex <<'TEX'
\documentclass{ximera}
\title{No review features}
\begin{document}
NoReviewFeaturesMarker.
\end{document}
TEX
for mode in inline popover none; do
  mkdir "$mode"
  if [ "$mode" = none ]; then
    cp none.tex "$mode/probe.tex"
  else
    {
      printf '%s\n' '\documentclass{ximera}'
      if [ "$mode" = popover ]; then
        printf '%s\n' '\xmUsePopoverFootnotestrue'
      fi
      cat body.tex
    } > "$mode/probe.tex"
  fi
  xm_build_review_case "$mode"
done
python3 "$harness/tests/regression/lib/inspect-review.py" mixed
echo "HTML review regression outputs: $out"
