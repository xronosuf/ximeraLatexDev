#!/usr/bin/env bash
# Shared direct/baked HTML review build. Called from a case directory.
# Only the identical no-feature control is eligible for per-run reuse.
xm_build_review_case() (
  cd "$1"
  local mode="$1"
  local cache="${XM_TEST_SHARED_REVIEW_CONTROL:-}"
  if [ "$mode" = none ] && [ -n "$cache" ] && [ -f "$cache/.complete" ]; then
    if cmp -s probe.tex "$cache/probe.tex"; then
      cp -a "$cache/." .
      rm -f .complete
      echo "Reused identical review control from $cache"
      exit 0
    fi
    echo "WARNING: review control differs; building independently" >&2
  fi
  pdflatex -interaction=nonstopmode -halt-on-error -file-line-error probe.tex > pdf.txt 2>&1 || { tail -n 80 pdf.txt; exit 1; }
  mkdir direct
  cp probe.tex direct/
  for file in probe.ids probe.oc; do
    if [ -f "$file" ]; then cp "$file" direct/; fi
  done
  (
    cd direct
    make4ht -l -c ximera -f html5+dvisvgm_hashes -s probe.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1 || { tail -n 80 html.txt; exit 1; }
  )
  mkdir baked
  cp probe.tex baked/
  (
    cd baked
    texlua "$root/luaxake/luaxake" bake --compile pdf,html --noclean -j 1 --configfile "$root/ximera.cfg" probe.tex > bake.txt 2>&1 || { tail -n 100 bake.txt; exit 1; }
  )
  if [ "$mode" = none ] && [ -n "$cache" ] && [ ! -e "$cache" ]; then
    mkdir "$cache"
    cp -a . "$cache/"
    touch "$cache/.complete"
    echo "Saved identical review control to $cache"
  fi
)
