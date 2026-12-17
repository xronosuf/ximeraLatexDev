undefined
## Batch 6 re-verification (2026-12-17)

Harness 07afeae6c786db0ce9f732198a5e0eefbb10e15c, source
e49b49858fee2ce62131e99416ac557b7dfa1732; evidence
/tmp/ximera-regression-h7mnxiwt, results/historical-collection-v2.log.
check-course-css-bake PASS (47.73 s), total 47.85 s, exit 0.
H25 and H29 initial assertions verified, including PDF abstract
isolation, correct local outcome lookup, and the actual HTML outcome
lists with documented preamble declarations. Existing H07/H09/H23
remain passing. The separate body-declaration and missing/stale
sidecar diagnostics remain documented limitations/follow-up.

## Batch 7 — PDF and authoring semantics (H30/H33/H37/H58)

One shared authored fixture, check-authoring-semantics. Use ordinary
pdflatex and one real LuaXake PDF/HTML bake to check H30 in direct and
baked ordinary PDFs using qpdf JSON v2 (reuse the existing low-level
object resolver). The explicit named internal destination must exist,
resolve to a real page distinct from the referring page, and the
link annotation must name it; the external URI annotation must match
the authored URL. No server download or tagging assertion. This
functional suite explicitly requires qpdf and Poppler pdftotext.

H37 checks nested example/idea and outer problem/inner question
ownership, globally distinct problem IDs, math answerable retention,
ordered PDF content and following text outside the relevant HTML
wrappers. H58 verifies proof, native verbatim and listing, fancyvrb
code and free-response blocks; literal less-than/greater-than and
ampersand characters must survive in supported preformatted/code
containers, with trailing prose outside. This is a bounded static
HTML fixture check, not full HTML validity or server unlock behavior.

H33 tests a given/id/tolerance/validator answer immediately followed
by an unqualified answer in the same math group and an explicit
reset control. Use real PDF renderers with logging instrumentation,
actual extracted PDF answer visibility and the .ids file, and check
the HTML answer option tokens without running live grading. The
existing implementation appears to retain per-call key state, so the
strict intended isolation check may expose a pre-existing failure.
Do not silently accept that as expected behavior. Independent
assertions are evaluated and reported even when another fails; no
production change in this batch. Three synthetic runner tests
exercise correct and corrupted annotation, block and answer outputs.
Local shell syntax, Python compilation and all 29 runner unit tests
passed. Full TeX/LuaXake toolchain verification remains pending.
