# Real-course compatibility checks

Use the existing v2.7.2-full course Codespace. Work in disposable clones, not the active checkout. Test branches: MAC1140 and MAC2233 test/ximera-baseline-reconciliation-20261202. Current package target a3b4796fa53732f48cbba31ad6fdac28bc44acfa. All 106 package blobs and modes verified identical in both trials.

## Representative activity and bake
MAC1140: UniversalObjectsandProperties/mathematicalModeling/whatIsMathematicalReasoning.tex (explicit author, outcomes, video, footnote, definitions and course interjections); UniversalObjectsandProperties/mathematicalModeling/goals.tex (long outcomes list, no author). MAC2233: Limits/introduction/starsAtNight.tex and Limits/introduction/geometricView.tex (check course-specific preamble, graph, lecture and default author).
Run from each clone's root using explicit local package files. The regular xmlatex wrapper installs a symlink in the container's TEXMF tree; use a dedicated/disposable container if using that wrapper. Do not switch the global symlink in a shared active environment merely to test. For direct luaxake in the existing container, set TEXINPUTS and LUAINPUTS for the clone's package and verify kpsewhich results before running. Example:
```sh
export TEXINPUTS="$PWD/.ximera_local//:"
export LUAINPUTS="$PWD/.ximera_local/luaxake//:"
kpsewhich ximera.cls
kpsewhich -format=lua luaxake-transform-html.lua
texlua .ximera_local/luaxake/luaxake bake --compile pdf,html --noclean -j 1 PATH_TO_ACTIVITY.tex
```
The module resolution check is important; if it does not select the clone's Lua module, stop and use the normal xmlatex workflow in a separate disposable container. Do not frost, serve, name, or push. For the larger check use normal PDF workflow for MAC1140 fullText.tex and MAC2233 limitsSection.tex; randomized Sage tiles may need a separate SageTeX pass and are not expected to produce valid static answers without it. Record errors separately from missing Sage output, and inspect actual PDF pagination/ToC and baked HTML. Check the video element data-youtube and actual progress tracking on a staging server separately; markup alone does not verify credit persistence.
