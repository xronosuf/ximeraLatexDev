# Historical regression implementation — maintainer-approved scope

Approved 2026-12-15: H01, H02, H03, H04, H05, H06, H07, H08, H09, H12, H13, H14, H15, H23, H24, H25, H29, H30, H33, H37, H40, H41, H42, H43, H44, H46, H47, H50, H51, H53, H54, H58, H64 (33 logical groups).
Pending clarification: none for this expansion; H44 retained as part of the remaining approved coverage.
Excluded by maintainer: H16, H17, H18, H31, H60; preserve rationale in ledger.
H45: known undesirable dependency scanning after end document; protect when
fixed. H46: article and PDF companion only, Beamer deferred. No #272/#265
deliverable requirements. Answer collector remains deferred.

## Modular architecture

| Module | Approved IDs | Initial implementation direction |
| --- | --- | --- |
| Math and HTML transformation | H01 H02 H03 H04 H05 H06 | shared math/export and JavaScript fixtures; inspect direct and baked outputs, avoid live server execution |
| Text, CSS, and collection bake | H07 H08 H09 H23 H24 H25 H29 | extend existing bake variants for independent cases; use distinct directories for basename collisions |
| Graphics and asset integrity | H12 H13 H14 H15 | common authored graphics fixture; share source-resolution and actual asset checks; use separate SVG/PNG contexts only when required |
| PDF and authoring semantics | H30 H33 H37 H58 | reuse ordinary PDF/HTML outputs; local metadata/DOM assertions; report current defects without changing production |
| LuaXake local tooling | H40 H41 H42 H43 H44 H46 H47 H50 H64 | disposable project and instrumented commands for dependency, cache and scheduler scenarios; confirm selected real outputs; no network publishing |
| Developer build | H51 | separately selectable manual build, not ordinary fast profile |
| Existing accessibility | H53 H54 | extend existing localized hints and list/bibliography fixtures without new unfinished heading contract |

The unit of coverage is an assertion, not a new build. Independent
compilation contexts stay independent. Use existing registry profiles,
source checkout isolation, retained diagnostics and bounded concurrency;
create new selectable modules only when existing contexts cannot exercise
the contract. No global production change in the harness branch.

## Batch 1 — reuse existing CSS bake builds

Implemented initial H07, H09 and H23 assertions in lib/cfg-bake.sh:
the no-video branch now exercises literal Unicode and TeX accents in PDF and
baked HTML, two separately associated minipage widths, and a noncanonical
activity path with .tex and parent-directory components. The original video
branch remains unchanged as the simple baseline. Both existing scripts still
invoke the same number of bake commands. H07 metadata coverage and H23 other
path forms remain partial; H08 has not been implemented. Existing output
expectations remain in place. No actual TeX execution in this environment;
run the two existing CSS suites on the maintainer toolchain to verify this
batch. If the stricter assertions expose a real issue, retain the evidence,
distinguish fixture defects from implementation defects, and do not silently
weaken the intended contract.

No additional provider-specific embed assertions are added. Existing Doenet
smoke assertion from 15c9ace remains pending execution.

## Batch 2 — historical mathematics and HTML transformation

One new selectable check-math-html suite covers H01–H06 with a single
authored fixture and two independent HTML builds (direct make4ht, actual
LuaXake bake). H05 tests a standard labeled align and math uses; this
protects the compiler handling of non-mathematical commands, not a claim
that arbitrary LaTeX is executable in MathJax. Historical starred-label
reproducer and runtime MathJax remain follow-up diagnostics. H02 includes
Babel and an explicit unsupported label-macro negative control, with
safe author definitions checked in both sidecar and baked output. H04/H06
check emitted scripts and references, and syntax with Node if installed;
no live service or execution of grading code. Two standard-library runner
unit tests exercise positive and deliberately corrupted inspector inputs.
The real toolchain has not been executed. Keep the new suite serial until
its isolation and runtime are verified; register it for functional and
historical selection. H24 approved but not implemented in this batch.

## Batch 3 — repeated inclusion without cover (H24)

The existing structural-role suite already includes the same child six
times in a collection with a cover and nonempty abstract. Keep that
control unchanged. Add the historical issue #255 minimal reproducer as
a single isolated two-pass PDF case: five inclusions, explicit .tex
extension, optional short title, empty abstract, no collection title
rendering, no chapterstyle and no notoc workaround. Count all five body
executions and all five title records in the auxiliary file; do not
require a .toc file when the collection has not opened it, or impose
a duplicate-anchor policy. Two additional PDF compiler passes; no extra
HTML compilation for this PDF-specific failure. Pending real toolchain
verification.

### First combined implementation verification

From the existing maintainer working directory, after updating harness:

    python3 harness/tests/regression/test-regression-runner.py
    python3 harness/tests/regression/run-regression.py \
      check-course-css-bake check-cfg-bake check-math-html \
      check-structural-roles check-styling-hooks \
      --checkout "$PWD/source" --branch Comprehensive-Integration

The last suite also verifies the previously staged Doenet smoke assertion.
New assertions may reveal existing implementation defects. The reporter
does not claim successful compilation or passing baselines until observed.
Remaining modules and incomplete subcases are tracked in the table above
and earlier batch notes. No production changes.

## First combined verification (2026-12-15)

Harness 91ad12c16a3a61b51e136a70238aeac03b874785; source
e49b49858fee2ce62131e99416ac557b7dfa1732. Retained runner evidence
/tmp/ximera-regression-i3rxuc9u; wall 67.08 s, exit 1.

- 18 of 19 runner unit tests passed; test_page_rejects_lost_content_or_corrupted_script
  failed because the dynamically created module was not executed before
  calling its inspector. Add the missing exec_module call.
- check-math-html PASS (12.79 s); initial static H01–H06 assertions
  passed on real direct and baked HTML. This does not verify browser rendering.
- check-styling-hooks PASS (12.09 s); existing Doenet assertion verified.
- check-cfg-bake PASS (24.62 s); unchanged video control.
- check-structural-roles NONZERO (17.46 s); inspection of the committed
  script found malformed quoting in the added H24 log assertions.
  Replace with exact fixed-string full-line grep checks. The retained
  log is still necessary to establish whether the compiler reached H24
  and whether the intended reproducer compiled. No production fix made.
- check-course-css-bake NONZERO (24.18 s); obtain the retained suite log
  to identify which assertion or build failed before changing the test.
  H07/H09/H23 are not yet verified.

The two harness corrections require verification. Do not rerun the entire
suite; retrieve failure details first, then verify targeted corrections
together with subsequent additions.

## Retained evidence follow-up (2026-12-16)

All 19 runner unit tests now pass (0.141 s) at harness 91934fb.
Original structural log confirmed all previous structural assertions
passed, followed by the shell syntax error before the H24 case. H24
remains unexecuted; corrected quoting is committed.

The no-video bake completed and book.html passed all original and H23
assertions (normalized child path and accented title in collection).
The child inspector reported minipage identifiers
['minipage0', None, 'minipage1', None]. Current css.dtx emits ID-bearing
div.minipage wrappers, so only those wrappers are relevant to width-to-ID
association. Ignore additional unnumbered TeX4ht markup, preserving
the exact two-ID, uniqueness and respective-width checks. This is an
inspector correction, not a production change. Extract the same inspector
into lib/inspect-cfg-bake.py so retained output can be rechecked without
rebuilding. Add a synthetic nested-markup unit check (20 tests expected).
The width associations and child accent assertions remain unverified
until retained output is re-inspected. H24 requires a targeted build.

## Retained H07 and H09 results (2026-12-16)

Harness 29dbb1b: 20 unit tests passed (0.144 s). Reinspection of
/tmp/ximera-cfg-bake.pMr6211I passed the book (including H23) and both
minipage width associations and trailing marker (H09). The H07 child
PDF text check failed specifically for naive-with-diaeresis: Poppler
returned U+0131 U+0308 in place of U+00EF. The recorded extraction also
contains Café and Résumé. NFC does not equate the two i representations.
This is a PDF text-mapping observation, not evidence of lost visual
accent or successful accessible text extraction. Keep strict NFC HTML
expectations for all three words. The functional PDF assertion accepts
only the exact word or the observed dotless-i-plus-diaeresis construction,
prints an explicit REVIEW diagnostic for the latter, and still fails
dropped/wrong accents. Do not globally replace dotless i. Preserve this
as a potential accessibility/text-extraction follow-up (font/engine
mapping needs investigation). Add a unit test of exact, composite and
invalid outputs. No recompilation is needed to recheck this adjustment.

## Batch 4 — zero-compilation HTML postprocessor checks

Add check-html-transform using the actual selected-source LuaXake
post_process_html and update_html_fileinfo entry points (not copies of
the implementation). H08 exercises independently generated absent,
empty and populated CSS sidecars, course CSS retention and body text.
H15 exercises association of actual small local SVG/PNG assets, optional
alternate formats, empty logo metadata and missing/zero-byte references.
The latter negative controls intentionally produce error log messages;
assert that the module returns the expected diagnostics. No network,
TeX compile or production checkout mutation. This is a local module
contract, not a substitute for real graphics export H12–H14. New suite
registered for functional/historical selection. Real module invocation
still needs verification on the maintainer toolchain.

## Batch 2 verification and corrections (2026-12-16)

Harness 493b606; source e49b49858fee2ce62131e99416ac557b7dfa1732.
All 21 runner unit tests passed (0.139 s). Retained CSS bake inspection
passed, including H07 functional accents, H09 widths and H23 normalized
path/collection title; the exact PDF dotless-i text mapping remains a
REVIEW observation. No new compilation needed for those results.

Combined runner /tmp/ximera-regression-opsmek4f: 19.17 s, exit 1.
- Structural roles 18.71 s: all pre-existing assertions passed.
  H24 completed two successful PDF passes, each with five child markers
  and a collection completion marker; retained repeated-book.aux has
  an absolute page count of ten and no TOC entries. The final aux
  assertion was a harness assumption, not the historic compilation
  error. Source activity.dtx leaves the book title processor in place
  until cover processing restores it; without the collection cover,
  child title behavior is distinct. Preserve the original five-child
  compile contract, require nonempty PDF, and leave TOC count to the
  existing six-child with-cover fixture. This is not a claim that
  no-cover title presentation is ideal or that every title is rendered
  as an ordinary activity title.
- HTML transform 0.34 s: failed before any assertion on require pl.path.
  The actual luaxake CLI starts with kpse.set_program_name "luatex"
  followed by require "penlight". Match that setup in the module
  fixture, using pl.path via Penlight, without adding dependencies or
  changing production code. H08/H15 remain execution-unverified.

The existing structural compilation evidence establishes the intended
H24 historical reproducer ran successfully; no immediate recompile
needed. Verify the corrected full suite in the next combined real
compilation batch. Re-run only check-html-transform now because it
requires no LaTeX build.

## HTML transformation follow-up (2026-12-16)

Harness 6bffe79, source e49b49858fee2ce62131e99416ac557b7dfa1732,
evidence /tmp/ximera-regression-5locw214. The Kpathsea initialization
resolved the require error. In 0.45 s the real postprocessor passed H08
absent and empty CSS cases, and the populated case passed CSS count,
course CSS and body assertions before failing the lifecycle comparison.
The inspector compared path.exists directly to boolean true; Penlight
can return a path string when a file exists. Normalize to boolean using
not not before comparing. Still require actual sidecar contents and
injected CSS to match; H15 has not been reached yet. The correction
requires verification, not a production change.

At the maintainer's request, the runner now prints the last 40 lines of
each nonzero step log (long lines bounded), grouped after all steps
finish. Successful logs remain quiet; full logs remain available.
Missing logs are reported without altering original statuses. Two
standard-library tests cover truncation, successful steps, missing,
empty and non-UTF-8 logs. Expect 23 runner unit tests. No new TeX
compilation is required to verify this change.

## First four batches verified (2026-12-17)

Harness 9ac32f110abde3279334395c1cfe6d4c0e5ad234; all executions below
use source e49b49858fee2ce62131e99416ac557b7dfa1732 (integration).
All 23 runner unit tests passed (0.152 s).
check-html-transform PASS (0.49 s), evidence
/tmp/ximera-regression-wblakyet: H08 sidecar lifecycle and H15 asset
association now verified on the actual module.
The final combined rerun (/tmp/ximera-regression-wh7w4mcw,
results/historical-batch-verification.log) exited 0 in 43.78 s:
check-structural-roles 18.98 s, check-course-css-bake 24.22 s,
check-cfg-bake 24.69 s. This verifies the corrected H24 fixture and
initial H07/H09/H23 assertions, including the retained explicit H07
PDF extraction REVIEW diagnostic. The already-passing math and styling
suites were not recompiled. No browser runtime verification claimed.

## Batch 5 — graphics and asset integrity (H12–H15)

Add check-graphics-assets: two same-basename nested activities using
the same fixture, with distinct local PNGs, a shared root xmPictures
PNG and a same-name decoy there. Generate valid RGB raster fixtures
with the Python standard library. Use one real LuaXake bake invocation
for the two activities (ordinary PDF and modern HTML for each).
Inspect embedded PDF raster dimensions using Poppler; inspect actual
HTML image references for nonempty local files and the correct raster
bytes, nonempty parseable SVG graphical content, and ordered display
equations before/after the TikZ picture with a trailing text marker.
No dependency on obsolete externalizer or old driver. Covers H12,
H13, ordinary TeX4ht H14; no assertion about visual equivalence or
alternate-format generation by a removed renderer.

Extend the already-verified zero-compilation check-html-transform to
exercise H14's retained legacy generated-name mapping in SVG and PNG
configurations against actual local assets, unchanged ordinary SVG,
and a missing-selected-PNG control with an available SVG. This verifies
the selection/association behavior of the real module, not historical
externalization itself. The H15 assertions remain in that suite.
The additional inspector unit test rejects swapped/cross-activity and
decoy references, missing SVG and lost/reordered math and empty SVG.
The four new real compiler outputs and extended Lua module check
require the maintainer toolchain to verify; no production changes.

Local harness verification: all 24 Python runner unit tests pass; shell
syntax, Python compilation and Lua chunk loading pass. This environment
lacks make4ht and the complete Ximera/TeX dependencies, so the new real
compilation and Lua postprocessor assertions are not execution-verified.

## Batch 5 verification (2026-12-17)

Harness 8a2262c3363b4bfebc780c9c77ff6b0dbdbb4941, source
e49b49858fee2ce62131e99416ac557b7dfa1732, retained evidence
/tmp/ximera-regression-6c9zs_vu, results/historical-graphics.log.
24 runner units pass (0.145 s); check-html-transform PASS (0.46 s);
check-graphics-assets PASS (24.92 s); total 25.49 s, exit 0.
H12–H15 initial contracts verified with the previously stated bounds.
Restore executable mode on test-regression-runner.py (inadvertently
changed in the graphics commit); no change to execution semantics.

## Batch 6 — collection abstracts and outcome sidecars (H25/H29)

Extend only the no-video check-course-css-bake fixture, retaining the
earlier H07/H09/H23 and course-CSS assertions and the unchanged video
control. Add genuinely absent and explicitly blank abstracts immediately
after the populated child, each with a distinct title and body marker.
One existing bake invocation, two extra activities (PDF/HTML).
Inspect exact per-card title/abstract headings and normalized links,
no body leakage or inheritance, source activity abstract containers,
and one occurrence of the populated abstract in the collection PDF.

For H29, two child activities share basename probe but have distinct
ordered authored outcome lists and seeded local .oc files. The root
probe.oc is a valid but deliberately incorrect basename fallback. The
collection PDF must display each list once within its own marked body
region, in order, without fallback or cross-activity contamination.
Each baked activity must contain its own ordered outcomeContent region.
This checks preference for an existing local sidecar, not prohibition
of the documented fallback when local data is missing. A separate
missing/stale local sidecar diagnostic remains follow-up; do not
classify fallback alone as a defect. Two runner units exercise positive
and deliberately corrupted checks. Run check-course-css-bake only;
the video control and graphics cases need no recompilation.

Local harness verification: 26 Python runner unit tests pass (0.206 s);
Bash syntax and Python compilation pass. Real toolchain verification
of the enlarged no-video fixture remains pending.

## Batch 6 verification and outcome declaration timing (2026-12-17)

Harness f76cc0904a99ddda9b8c25732491bb298ac09124; source
e49b49858fee2ce62131e99416ac557b7dfa1732. 26 runner unit tests pass
(0.150 s). check-course-css-bake NONZERO (47.75 s); total 47.87 s,
evidence /tmp/ximera-regression-_55y4oaa and retained compiler outputs
/tmp/ximera-cfg-bake.45qxbKng. H25 exact card headings and normalized
hrefs, H07 functional accents (same REVIEW diagnostic), H09 minipage
associations, and H23 path test passed. The inspector stopped at the
primary HTML outcome list, which had its introduction and closing
but no list entries. It did not reach the remaining inspected output
assertions.

Retained evidence establishes both local PDF sidecars had the expected
ordered outcomes, the root fallback was the decoy, and book.pdf plus
both standalone PDFs displayed the correct lists in the correct body
regions. The book log actually inputs ./route/../child/probe.oc and
./absent/probe.oc. Both .online.oc files were empty, and both HTML
logs input their activity-local probe.online.oc. The HTML body
contains the intended outcome text in learning-outcome spans, but
not in the displayed outcomeContent list.

The historical author example in XimeraProject/ximeraExamples,
dtxTests/outcomes/outcomes.tex, explicitly places declarations in
the preamble; styling.tex does so as well. The original fixture
instead placed them after maketitle. The maintainer's targeted real
HTML bake (6.1 s), at the same source commit, retained at
/tmp/ximera-outcome-probe.0EVmvhh4/activity, confirms the timing
distinction: probe.online.oc contains both preamble outcomes in order,
and the HTML outcomeContent contains both list items. The body
outcome is a learning-outcome span, not a displayed list item. This
matches the class write path and the cfg's later outcome replacement.
It explains why the maintainer's ordinary publishing can display
outcome lists correctly; no claim about an independently inspected
published course. Preserve this exact reproduction in
historical-fixtures/outcome-declaration-timing.tex (diagnostic only).

Correct the main H29 fixture to declare outcomes in the preamble.
Do not relax any of the actual PDF/HTML outcome-list assertions.
The observed body-versus-preamble difference remains a separate
review item: clarify whether body declarations should contribute to
the displayed list, and assess PDF/HTML parity before proposing any
production change. The missing/stale sidecar diagnostic also remains
separate. No production edits. Re-run only check-course-css-bake
to verify the corrected full fixture, including H25 PDF isolation.

Local verification: unchanged 26 runner units pass (0.158 s), shell
syntax passes, and executing the primary fixture-generation Python
snippet confirms both authored activities have two preamble
outcome declarations and a single body display call.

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

## Batch 7 verification — confirmed H33 defect (2026-12-17)

Harness 82ce199d0528749caf2248ce71eda9b68c0609dc, source
e49b49858fee2ce62131e99416ac557b7dfa1732; evidence
/tmp/ximera-regression-nodfmw2n, fixture /tmp/ximera-authoring-semantics.gB8nU4xN,
results/historical-authoring.log. All 29 runner units passed. Suite exit 1
(14.08 s, wall time 14.20 s). H30 direct and baked PDF internal and external
links PASS (internal target page 2); H37 PDF content and HTML nesting PASS;
H58 authored block boundaries PASS; H33 HTML answer options PASS.

H33 direct and baked PDF FAIL identically: renderers expected GIVEN-713,
BLANK-829, BLANK-941, observed GIVEN-713, GIVEN-829, BLANK-941. The .ids
file repeats `var historicalAnswer;` twice instead of once. PDF extraction
contains 713 and 829 but not 941. This is actual per-call given/id leakage,
not a fixture failure. Leave the assertion strict; the production fix
requires separate review and is outside this harness-only branch. The
original implementation notes were inadvertently overwritten in 82ce199;
restored verbatim from 07afeae here, with subsequent notes appended.

## Batch 8a — LuaXake discovery and planning (H40/H41/H43/H44)

check-luaxake-planning drives the selected checkout's actual `luaxake info`
CLI in a disposable project, checking its compile plan, involved-file
manifest and class/title classification (including options/newlines,
comment/verbatim decoys and ordinary article). It verifies literal activity,
input and two-argument exerciseCollection dependencies, ignores macro
placeholders, and checks ordering of prerequisite documents. The explicit
`--nodependencies` run must select only the requested document. H43 has
controlled file timestamps and synthetic fresh HTML outputs to test no-op,
missing output, direct source change and transitive leaf invalidation without
multiple compilations. This is a planner test, not a claim that real output
files were regenerated correctly: a later bake fixture covers actual output
and scheduling. No production edits, no network, no third-party compiler
invocation in this suite. All seven CLI transcripts retained. Shell syntax, Python compilation and all 30 runner unit tests passed.
Actual CLI verification remains pending.

## Batch 8a verification (2026-12-17)

Harness 30f62bed5f5ff083130bd196f7e32d880fe8e541, source
e49b49858fee2ce62131e99416ac557b7dfa1732; evidence
/tmp/ximera-regression-1izfm692, results/historical-luaxake-planning.log.
All 30 runner units passed. check-luaxake-planning PASS (1.17 s,
wall time 1.30 s, exit 0). H40/H41/H43 planner and H44 verified;
no actual TeX regeneration claimed.

## Batch 8b — LuaXake scheduling and failure handling (H42/H47/H50)

check-luaxake-scheduling invokes real LuaXake bake with a configurable
local instrumented compiler command, retaining the actual production HTML
postprocessor. The first retry document deliberately emits titleless HTML;
its second attempt emits the title. Parent worker requires the final
published prerequisite; independent jobs overlap. Process start/end events
check exact attempts, peak concurrent workers and prerequisite order. A
second run uses one worker with a failing child whose partial output must
be renamed .failed, checks dependent skipped, independent output preserved,
nonzero exit and per-infix automatic cleaning. An invalid configured jobs
value must fall back to two actual concurrent workers; explicit CLI bounds
1/1000 and rejection of 0/1001 checked without spawning 1000 jobs.
Dry-run clean must preserve files; live HTML clean must remove only that
infix's temporary, preserving authored and other-variant outputs. Explicit
missing source must report the problem and propagate nonzero to scripts.
The current top-level CLI may log missing source but return zero; preserve
strict failure detection. Real TeX/compiler selection/companion graphics
covered separately in the following batch. All Python fixture and CLI logs
retained. No production edits or network publishing.

Local shell syntax, Python compilation, instrumented worker smoke and
all 31 runner unit tests passed. Full LuaXake integration remains pending.

## Batch 8b verification — confirmed missing-source defect (2026-12-17)

Harness df1fca9bc5b55f0cb52ad5db1078ba25b8e908e7, source
e49b49858fee2ce62131e99416ac557b7dfa1732; evidence
/tmp/ximera-regression-w9ue_c_x, fixture /tmp/ximera-luaxake-scheduling.htEFCYzL,
results/historical-luaxake-scheduling.log. All 31 runner units passed;
suite exit 1 (18.80 s, wall time 18.91 s). H42 actual parallel retry,
prerequisite ordering and failure skip PASS; H50 actual concurrency peak
2 and peak 1, invalid configuration fallback and CLI bounds PASS;
H47 automatic infix-specific cleanup, dry-run/manual cleanup, failed
compiler output handling PASS. H47 explicit missing source FAIL:
`get_files nonexistent.tex: no such file or directory`, then `No files
need compiling`, `Nothing to be baked`, exit 0. Confirmed production
failure propagation bug, not a fixture defect; keep strict assertion.
No production changes; separate fix required.

## Batch 8c — actual compiler targets and PDF companions (H46/H64; H43 follow-up)

check-luaxake-targets uses the unmodified LuaXake CLI for four disposable
copies of one simple Ximera activity: pdf, handout.pdf, html, and all three
together. Check actual requested output, absence of unrequested primary and
download variants, byte-identical PDF downloads, visible ordinary answer
in ordinary PDF and hidden in handout, exact interactive answer in HTML.
A real PDF no-op rerun must retain timestamps and bytes; changing its input
fragment must regenerate the PDF and download with changed content. This
complements the transitive/unrelated planner checks in Batch 8a.
H46 selects an ordinary article explicitly and its literal dependsonpdf
companion (local no-op macro expresses the scanner convention); verify the
generic xhtml route, PDF-only compiler skip, real companion PDF and SVG
with drawing elements. Allow only the empty HTML cache sentinel documented
by the actual compiler code, never meaningful HTML or an online intermediate
for the PDF-only companion. Requires pdf2svg and Poppler pdftotext; no
Beamer or network publishing. This tests companion selection and generation,
not inclusion of the SVG into the parent article. All calls retain logs.

Local shell syntax, Python compilation and all 32 runner unit tests
passed. Actual TeX/LuaXake verification remains pending.

## Batch 8c verification (2026-12-17)

Harness 0536f926826f6081fe78855a6dbfa6f96c2b66d8, source
e49b49858fee2ce62131e99416ac557b7dfa1732; evidence
/tmp/ximera-regression-hzwakw8u, fixture /tmp/ximera-luaxake-targets.kRuyYetd,
results/historical-luaxake-targets.log. All 32 runner units passed.
H64 all four real target variants PASS; H43 actual cache hit and changed
fragment regeneration PASS. H46 blocked before compilation because pdf2svg
was not installed. Suite exit 1 (41.21 s, wall time 41.33 s). This is an
environment prerequisite, not a source-code regression. Register
check-luaxake-companion separately (same implementation, targeted case) for
independent rerun; check-luaxake-targets continues to cover H64 and H43.

## Batch 9 — developer build and existing accessibility (H51/H53/H54)

H51 check-developer-manual invokes actual `make -j1 all` in a clean copy of
Makefile, root DTX/INS, and src tree, without importing prebuilt outputs.
Verify generated five class/adapter/config files against selected source
snapshots, generated README, readable manual PDF and representative manual
content. Explicit-only registry entry to avoid slowing routine profiles;
never install or publish and never modify source. Retain make and TeX logs.

H53 and H54 extend the existing `online-semantics` direct and baked HTML
fixture and static inspector, not new builds or a new #272 contract. Use
existing expandable hint markup in English and French; check localized
hidden heading text, corresponding body in its own accordion wrapper,
unique content ID and visually-hidden CSS without aria-hidden/display:none.
H54 checks native ordered and unordered list items including nested lists
in their correct parent items, and the adopted bibliography section role
with two correctly paired definition-list labels and entries. Existing
functional foldable/footnote and runtime accessibility assertions unchanged.
Report the added checks with per-backend data; no claim of runtime/screen
reader accessibility or complete HTML validation. No production edits.

Local syntax and Python compilation passed, and all 33 runner unit tests
passed (including negative semantic controls). Actual TeX/LuaXake and full
manual verification pending.

## Batch 9 and H46 verification (2026-12-17)

Harness 2f134fa67b2bde39c3e61f0e7917c772ad8ad880; source
e49b49858fee2ce62131e99416ac557b7dfa1732; runner evidence
/tmp/ximera-regression-h6913zw6, results/historical-final-batch.log.
All 33 runner unit tests passed (0.171 s). Final batch wall 28.49 s,
exit 1, two zero-exit and two nonzero steps.

- check-luaxake-companion PASS (7.87 s). H46 verified after obtaining
  pdf2svg; generic article HTML route, explicit PDF companion discovery,
  PDF/SVG creation and no meaningful companion HTML.
- check-developer-manual NONZERO (0.63 s). H51 actual make invocation
  attempted the full documentation PDF build, but TeX aborted while
  reading/after src/interactives/video.dtx, reporting Emergency stop,
  no legal end found, no output PDF. The generated-file parity and
  manual-content checks after make were not reached. Full manual
  build failure, not a demonstrated mismatch of generated classes.
  Preserve strict assertion. The first TeX error is needed to isolate
  cause. Source inspection finds unescaped COURSE_CHECKS in the prose
  documentation of video.dtx (not the macrocode block); this is a
  plausible TeX documentation error, not yet confirmed as root cause.
  Retain the entire make.txt and ximera.log; investigate separately.
- a11y-html-online-semantics-build EXIT 0 (19.82 s) and inspect
  NONZERO (0.06 s). Both direct and baked HTML passed every new H53
  and H54 assertion. The two hint headings are Hint/Indice, paired
  with their own English/French markers and distinct IDs
  accordion-item3 and accordion-item5. Both nested list variants,
  ordinary unordered lists and ordered bibliography dt/dd pairs pass.
  The sole failing pre-existing check in each backend is
  modern_image_label: the modern wrapper refers to image-alt-2,
  which does not resolve. The selected source's image.dtx creates
  aria-labelledby=image-alt-N in the image environment, but its xmalt
  adapter only creates details/summary and description text without
  the corresponding ID; the legacy alt adapter emits that ID and
  passes. This is the already-known independent image-label defect,
  not a new H53/H54 failure. No accessibility gate was weakened.

All 33 approved logical groups now have executed assertions against
this fixed source commit. 30 meet their bounded initial asserted
contracts (with the documented H07/H29 diagnostics and other scope
limits); H33 and H47 have confirmed functional source defects, and H51
has a real manual build failure with root cause pending. The separate
existing modern_image_label check failed as described above. No
production changes were made during historical coverage expansion.
See HISTORICAL_COVERAGE.md for the consolidated final matrix rather than
interpreting intermediate implementation notes as current status.
