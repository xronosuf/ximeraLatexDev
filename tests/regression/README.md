# Initial baseline reconciliation fixtures
These are initial targeted/structural regression cases, not the finished omnibus suite. They are intentionally on the isolated baseline-reconciliation branch. No production publishing is needed.

Run from the repository root in the normal Ximera Codespace or a compatible TeX installation:
```sh
bash tests/regression/run-smoke.sh
```
The runner uses a new temporary working directory, explicitly selects the checked-out classes via TEXINPUTS, records the engine and paths, runs two PDF passes per fixture and then direct HTML compilation using make4ht. It leaves logs, PDFs, HTML and auxiliary outputs for inspection. It does not install packages, change course content, serve, frost, or publish. This is a direct compile smoke test, not a substitute for xmlatex bake or server-side video credit checks. The current course container tag is v2.7.2-full; record the actual image digest for definitive baseline snapshots.

Expected:
- video.tex: HTML includes the authored .youtube-player and data-youtube attribute. Confirm actual initialization, persistent viewing fraction and credit on a staging Xronos server.
- outcomes.tex: PDF and HTML compile without an orphaned item; two declared outcomes visible in the intended list. Test with an existing .oc from the PDF pass. Compare actual metadata separately; the obsolete preamble replay has been disabled.
- author-none.tex and author-present.tex: verify authorless title and explicitly supplied author; check whether there is an unwanted footnote or numbering change. Noauthor variant included.
- activity.tex, practice.tex, segment.tex, book.tex: sample title modes, chapter/section inclusion, nested problems, checkmarks, answer/given values, hint, feedback, solution, theorem, ordinary footnote, PDF/HTML conditionals, image, references and practice paths. Check default and handout, nooutcomes, numbers, nonewpage and onlineProblemNumbers variants before refactoring.

Expand coverage to other public environments, recovered HaLLMos/SagePlot and opt-in breakable frames, seeded Sage, xake/tikzexport, validators, option precedence, actual bake, and normalized PDF/HTML comparisons per the refactor branch regression plan. No baseline PDFs are committed yet; capture them only after the baseline is accepted.
