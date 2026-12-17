# Regression profile runner

## Selecting the implementation branch

Run from any directory inside the local implementation repository, or supply
--checkout explicitly. By default, the source is the committed **development**
branch, not the branch containing the harness and not necessarily the branch
currently checked out. The runner creates a temporary detached worktree at the
resolved commit, records its identity, and removes that worktree after testing
without forcing removal if it contains changes. Your active working tree is
never switched, reset or stashed. Branch selection uses local Git refs; it does
not fetch or pull. Local branches take priority over remote-tracking branches;
if no local branch exists, origin/<branch> is a fallback. Specify e.g.
--branch upstream/development to choose that remote explicitly.

Set XM_TEST_BRANCH or XM_TEST_REPO to configure defaults. Explicit command-line
options override the environment. Use --working-tree instead of --branch to test
current files, including uncommitted changes (the accessibility builders still
require a clean checkout; their failure is reported, not bypassed).

Examples:
```sh
/path/to/harness/tests/scripts/test-basic.sh --checkout /path/to/source
/path/to/harness/tests/scripts/test-pdf-styling.sh --branch feature-styling
/path/to/harness/tests/scripts/test-html-styling.sh --branch upstream/development
/path/to/harness/tests/scripts/test-styling.sh --working-tree
/path/to/harness/tests/scripts/test-custom.sh --checkout /path/to/source
/path/to/harness/tests/scripts/test-all.sh --checkout /path/to/source
python3 /path/to/harness/tests/regression/run-regression.py styling problems --dry-run
```
## Contract selection

Use `--contract master` (or XM_TEST_CONTRACT=master) for the archived master
foldable and HTML review contracts. The default is integration. This is an
explicit expected-API choice, not an inference from a mutable branch name.
The other suites retain their assertions; the master option does not declare
that every candidate suite is applicable to master. Original preserved files
under profiles/master remain unchanged; the runnable versions are under
contracts/master, using the same source checkout and archived fixture.

The historical baked comparison now uses identical fixtures from the harness
on both source checkouts, rather than requiring tests in both sources:

```sh
XM_TEST_CHECKOUT=/path/to/candidate bash tests/regression/check-baked-fixtures.sh /path/to/baseline
```

## Profiles

- basic: ordinary compilation and basic consistency checks (formerly smoke;
  the old test-smoke.sh and smoke profile are compatibility aliases).
- pdf-styling: PDF presentation, numbering, style hooks, related accessibility
  checks, and shared default-file contracts.
- html-styling: existing CSS loading/preservation, configuration bake, and
  MathJax color transformation checks. This is limited compiler/bake coverage,
  not actual visual browser CSS testing or a finished online styling suite.
- styling: union of pdf-styling and html-styling, with duplicate tests removed.

Use --dry-run to view selected tests and requested source without building or
creating a worktree; --list prints registered individual tests.

The registry is the single inventory for this new runner. Existing shell entry points
retain their historical defaults. Custom configuration is local and ignored by Git;
uncomment individual include lines. Unknown names warn, valid selections continue,
and the exit is nonzero. Multiple custom files may be added later if desired.

This first checkpoint deduplicates suite names and unions tagged PDF cases in one
build (full selection supersedes subsets). It also reuses identical standalone book-child preparation within the
option matrix. Other overlapping functional compilations are under review. Timings are per step, not per TeX invocation.
No persistent cache. Bounded parallel execution is available for audited
functional suites (see below). Existing assertions are preserved.
The full profile includes all routine registered tests, but is not a green
master-compatible gate. The optional answer collector is deferred and excluded
from all and category selections; it remains explicitly selectable by ID or
custom include. The full developer documentation `check-developer-manual`
(maintained `make all` target, H51) is also explicit-only; select its ID or
custom include. The runner reports these as deferred, not passed.
`check-luaxake-companion` (H46) is a routine build test requiring `pdf2svg`;
its separate entry allows testing the generic/PDF-companion route without
rebuilding the compiler target matrix. Browser/MathJax/axe checks are now selected by accessibility and all.
They depend on the same four static HTML test entries and consume their
retained artifacts instead of recompiling. Missing evidence or dependencies
returns nonzero, not a pass. Install Playwright/Chromium and pinned packages
as documented in accessibility/README.md; activate the Python environment and
set XM_TEST_MATHJAX and XM_TEST_AXE to the pinned npm package directories
(or pass --mathjax and --axe). For the deferred optional collector, --real-sage enables actual Sage execution
when explicitly selected.
Historical comparisons and authored-document gates remain separate. Existing entry points
remain available; see accessibility/README.md and regression/README.md.
The external-source migration and profile execution still need toolchain verification.
The 30 routine functional shell runners and historical two-checkout baked
comparison now distinguish fixture/harness and source paths. The new runner's Git and
selection self-tests can be executed with python3 tests/regression/test-regression-runner.py.
Tagged PDF and HTML accessibility runners require clean source checkouts.
A failing check or unsupported feature must be inspected, not counted as a pass.

## Matrix preparation reuse

The four book option-matrix cases use identical standalone child sources and
one-pass preparation commands. By default (`XM_MATRIX_REUSE_BOOK_CHILDREN=1`) we
prepare those four children once, then copy their generated inputs and logs
into each isolated book case before applying the book's own class options.
The seed is only for this invocation, and a failed seed is propagated as a
failed PDF and skipped HTML for each dependent case. No cache survives a run.

Independent preparation remains available (`XM_MATRIX_REUSE_BOOK_CHILDREN=0`)
for diagnosis and future parity checks. The reduction for a complete matrix
is 16 to 4 child preparation invocations (12 fewer pdfLaTeX invocations);
main book builds and all assertions remain unchanged. On 2026-12-14, the
maintainer's real toolchain comparison against Comprehensive-Integration
6fe102b48d36f3a63808d0fdb9548ff737273472 verified all four cases and measured
35.52 s independently versus 27.19 s shared (8.33 s, 23.45% less wall time).
This single sequential comparison is not a full-suite benchmark or a claim
of identical output on every possible branch/toolchain.

Run both modes against the same clean implementation and harness; keep the
fixture sources, toolchain and all other environment variables unchanged:

```sh
export XM_TEST_CHECKOUT=/path/to/source
export XM_MATRIX_CASES="book-default book-notoc book-nonewpage book-handout"
export XM_MATRIX_KEEP_GOING=1
/usr/bin/time -p env XM_MATRIX_REUSE_BOOK_CHILDREN=0 bash tests/regression/run-option-matrix.sh /tmp/xm-independent
/usr/bin/time -p env XM_MATRIX_REUSE_BOOK_CHILDREN=1 bash tests/regression/run-option-matrix.sh /tmp/xm-shared
python3 tests/regression/compare-matrix.py /tmp/xm-independent /tmp/xm-shared
```

Use fresh output directories. Compare manifests, PDF raster/text, generated
HTML and sidecars and inspect any path-sensitive differences. If a future
branch or toolchain changes preparation behavior, use independent mode to
isolate the issue and reconsider reuse. This optimization does not combine the separate smoke and matrix runs.

## Verification checkpoint (2026-12-14)

- At commit 95f812d, the central runner, checkout helper, test module,
  registry and custom template were copied into an isolated Linux audit
  directory and checked against their Git blob hashes. All eight Python
  unit tests passed (0.162 s). A synthetic Git source checkout also
  verified default development branch resolution, successful execution of
  a valid selected test despite an unknown name, overall exit 2, source
  provenance, and removal of the detached worktree.
- At 8775939, the option matrix script was checked against blob
  b0bb97ac1d0bd21c3f3e56909fc99f1baeac3464 and passed bash -n. A synthetic
  compiler harness verified that the four book cases call child preparation
  16 times independently or four times with reuse, with eight main book
  PDF passes and four HTML invocations in either mode. The success manifests
  were identical. A forced child failure on activity returned nonzero,
  propagated PDF FAIL / HTML SKIP to all four book cases, and did not
  attempt HTML. These checks establish control flow, not TeX output parity.
- The source environment checks in foldable (both contracts), grouped
  validator, default files and localization now resolve the five primary
  generated class/adapter/configuration files from an empty build directory
  and fail on an unexpected source. Full external-source compilation and
  actual browser tests are still unverified.
- The real four-case comparison has now passed (see next section). The two
  CSS bake tests have nearly identical
  contracts, but the broader case additionally authors a YouTube embed.
  The no-video fixture may expose independent behavior; keep both for now.
  Similarly, footnote-only and mixed-interactive fixtures should not be
  treated as identical. These are future consolidation candidates, not
  removed tests.

## Maintainer verification: 2026-12-14

Harness commit 7f9914e397b3193b88128e4a6f2d60eebaf79990; separate
implementation checkout 6fe102b48d36f3a63808d0fdb9548ff737273472
(Comprehensive-Integration). Results reported by Jason from his Linux
workstation, not rerun by the connector:

- All eight runner unit tests passed (0.131 s).
- Styling dry-run selected the combined profile and one shared tagged PDF
  case group; no compilation was attempted by this command.
- Both independent and shared four-book runs: 4/4 PDF PASS, 4/4 HTML PASS,
  identical case manifests, exit 0.
- Strict compare-matrix.py: 4/4 MATCH, 0 require review, exit 0.
- Independent timing: real 35.52 s, user 32.64 s, sys 2.67 s.
  Shared timing: real 27.19 s, user 25.05 s, sys 2.12 s.
- This establishes real-toolchain parity for the tested cases and justifies
  enabling the shared default. Other profiles, including central-runner
  compilation in a temporary worktree, still need verification.

## Functional external-source baseline

The 30 non-optional functional suites passed against an implementation tree
with no tests/ directory. See [the timing and verification record](FUNCTIONAL_BASELINE.md).
The optional collector, alternate master contracts and centralized accessibility
execution are still separate verification tasks.

The representative activity's existing HTML build now also checks the theorem
wrapper CSS tokens and unique IDs; this adds no TeX compilation. See
[historical coverage review](HISTORICAL_COVERAGE.md).

## Shared review control

The mixed HTML review and standalone online footnote tests have distinct
substantive fixtures. Their authored no-feature control, however, is exactly
identical, as are its direct PDF/HTML and LuaXake bake commands. Both now use
a small common build helper. By default, when running both through the
central runner under the integration contract, the helper copies the
completed control build once into the other suite's isolated work directory.
The helper compares the authored input before reuse; each original assertion
still executes against its own retained artifacts. No reuse occurs across
runs, with a mismatching fixture, or when running just one suite. Set
XM_TEST_REUSE_REVIEW_CONTROL=0 for independent compilation and diagnosis.
The shared default was adopted after the real-toolchain parity check below.

## Suite-level parallelism

The functional baseline took 709.68 s; the seven longest suites accounted
for roughly 66% of that wall time. These suites and the two CSS bake suites
build in separate disposable directories. They are an explicit allowlist in
parallel_suites.py, ordered longest-first for scheduling. The central runner
can run them in parallel after serial checks complete, without changing
their inputs or assertions:

```sh
tests/scripts/test-all.sh --checkout /path/to/source --jobs 2
```

Default is up to two jobs for a committed integration snapshot (one on a
single-CPU system). Working-tree and master-contract runs default to one.
Use --jobs 1 for serial execution or troubleshooting. Values above two are
opt-in and have not been verified on the maintainer's toolchain. Only the
integration contract and committed source snapshots are eligible. Other suites (including accessibility builds,
browser inspectors, optional collector and historical master variants) stay
serial. The paired HTML review suites run sequentially inside one batch when
control reuse is enabled, so there is no race for the control cache.
Each suite retains separate logs and results; every exit code is collected.
Compiler subprocesses may still share system TeX caches; additional
real-toolchain verification is required before increasing concurrency.
Parallel execution reduces wall time if the machine has spare CPU capacity,
but does not itself eliminate compiler invocations.

The scheduler has synthetic unit tests for selection, grouping and retention
of failed results. Compare identical selected suites at --jobs 1 and --jobs 2
against the same committed source, with reuse settings fixed; inspect results
and worktree cleanup. Record wall time separately from per-suite durations,
which may increase under load.

Both HTML review tests now use one output inspector, with mixed-fixture-only
validator/HaLLMos assertions guarded explicitly. The two substantive authored
fixtures remain separate; the common inspector retains every original assertion.
The archived master variant is unchanged.

## Review reuse and parallel validation checkpoint

The scheduler at 371f958 (parallel_suites.py blob
8fdf08e6176aaa69216941291583d69a1f9b6339) was reconstructed locally, hash
verified and exercised with synthetic jobs. Independent jobs overlapped,
the review pair ran in order, unknown suites were rejected, and failed
exit codes were retained. The shared review-build.sh helper (blob
7f4f6d0378b598913cdbfd0197d6bd7de75a083e) passed bash -n and synthetic
compiler checks: identical control reused, mismatched input rebuilt, other
modes compiled independently, failed build did not create a reusable cache.
These are control-flow checks, not real TeX output verification.

For real-toolchain validation, run both review suites with reuse disabled,
then with reuse enabled against the same clean committed source snapshot.
Use compare-review.py with the two retained runner evidence directories:

```sh
python3 tests/regression/compare-review.py /tmp/ximera-regression-independent /tmp/ximera-regression-shared
```

The comparison requires matching source commits and passing suites, then
checks six cases: authored probe, PDF raster/text, direct and baked HTML
tokens, retained backend PDFs if present, and generated sidecars/assets.
PDF binary metadata is not compared. No differences are silently waived.
The combined verification can also select run-smoke and use --jobs 2
on the second run to exercise parallel scheduling. Compare wall time;
this combined measurement does not isolate the individual speedups.

## Maintainer verification: shared review and two-job trial (2026-12-14)

Maintainer-reported run on the same Linux workstation and source commit
e49b49858fee2ce62131e99416ac557b7dfa1732 as FUNCTIONAL_BASELINE.md.
Harness 339fa3851733734f2657ceaa7654877de28968e6; integration contract;
--jobs 2; XM_TEST_REUSE_REVIEW_CONTROL=1.

- All 12 runner unit tests passed (0.125 s).
- run-smoke PASS (71.79 s), including the new theorem wrapper assertion.
- check-html-review PASS (52.34 s).
- check-online-footnotes PASS (35.47 s).
- compare-review.py: 6/6 MATCH, zero require review, exit 0.
  Both fixtures' inline, popover and none cases were compared with retained
  independent baseline artifacts.
- Runner exit 0; real 87.94 s, user 112.10 s, sys 9.82 s.
  Baseline sum for these three serial suites: 177.19 s
  (72.74 + 52.36 + 52.09). The combined trial saved approximately 89.25 s
  (50.37%); this is a comparison with summed suite durations from the
  previous full run, not a separate matched three-suite wall-time benchmark.
  The trial combines reuse and parallel execution, so it cannot attribute
  the entire improvement to either mechanism alone.
- The console reports reuse enabled by the requested environment and the
  suite timings; the cache-hit message is in the retained suite log, not
  the supplied console output. The output comparison passed regardless.
- Evidence: /tmp/ximera-regression-zs5e0gem and baseline
  /tmp/ximera-regression-5hgzam_z on the maintainer's system.
- Enable review-control reuse by default for eligible paired runs, retaining
  the independent mode. The two-job schedule was subsequently validated for
  all nine eligible suites (see below).
- No new production-code changes; optional collector still deferred.

## Maintainer verification: complete optimized functional suite (2026-12-14)

Harness d93eab43e38fa06c4a9f51c32acab61c8b70a30b; implementation
e49b49858fee2ce62131e99416ac557b7dfa1732; integration contract; --jobs 2.
The maintainer reported all 30 non-optional functional suites PASS and
runner exit 0, including all nine parallel-eligible suites. Real 449.30 s,
user 576.28 s, sys 47.92 s. The original serial baseline (harness a5705ee,
same implementation) was 709.68 s wall time. Difference 260.38 s (36.69%).
Both measurements already include shared book-child preparation. The
new measurement combines the review-control reuse and parallel schedule;
it does not separately quantify each. Retained evidence on the maintainer's
machine: /tmp/ximera-regression-x7axpd9a.
This establishes suite-level pass parity for the complete functional run,
not a fresh byte-for-byte output comparison of every fixture or a benchmark
of the accessibility suite. Enable the verified two-job schedule by default
for eligible snapshots while retaining --jobs 1.

The new functional profile selects exactly the 30 non-optional functional
suites used in this benchmark, excluding the deferred collector, runner
self-tests and accessibility checks. Its selection comes from the registry
rather than a second maintained list. Example:

```sh
tests/scripts/test-functional.sh --checkout /path/to/source --branch development
tests/scripts/test-functional.sh --checkout /path/to/source --branch development --jobs 1
```

This is distinct from test-all.sh, which still selects all routine functional,
runner-unit and accessibility tests.

## CSS bake implementation consolidation

check-cfg-bake.sh and check-course-css-bake.sh now delegate to the same
lib/cfg-bake.sh implementation, selecting video and no-video respectively.
The authored documents (including their names), build commands and applicable
assertions remain unchanged. Both isolated builds are retained: the video
case verifies the YouTube contract in a CSS-bearing course, while the
no-video case continues to exercise the CSS-only course. No runtime saving
is claimed for this change; it eliminates duplicated test implementation.
Static comparison confirms the original assertion lines are retained.
The maintainer subsequently verified both variants on the real toolchain
(see below).

## Maintainer verification: CSS bake consolidation (2026-12-14)

Harness 57bbac579e19e7eefe3fc95d93616ba1c8335407; implementation
e49b49858fee2ce62131e99416ac557b7dfa1732; integration contract.
All 14 runner unit tests passed (0.131 s). Without an explicit --jobs
argument, the runner selected two jobs, and both CSS bake variants passed
(check-course-css-bake 24.19 s; check-cfg-bake 24.65 s).
Evidence /tmp/ximera-regression-wjalvxhi on the maintainer's machine.
No new total wall-time measurement or strict output comparison was reported.
This verifies the common helper and the new default job selection.

## Remaining functional consolidation audit

- run-smoke and run-option-matrix share some authored source filenames,
  but not build context. The former prepares a populated workspace with
  two-pass standalone child builds and a series of HTML compilations;
  the latter isolates each option configuration and prepares one-pass
  child inputs for book builds. Reuse across these suites would erase an
  independent build-order/context check. Retain both. Book-only preparation
  reuse within the matrix remains verified and enabled.
- check-styling-hooks and check-pdf-styling-core use different fixtures and
  printstyle definitions. The first exercises counters, images, choices,
  resources, listings and hook begin/end balance; the second directly
  probes problem, hint, theorem, proof, free response and instructor-note
  hooks in a compact document. Keep the independent fixtures.
  Both compare default and styled HTML/sidecars. Avoid introducing a
  generic build/inspection abstraction just to remove a few repeated lines.
- check-block-visibility tests distinct class option precedence, nested
  and backend-specific content. Do not remove cases just because some
  visible markers match. Default-file cases likewise exercise different
  lookup and disable mechanisms.
- The PDF styling core negative check formerly used ! grep under set -e,
  which is exempt from errexit and may let a failed assertion be followed
  by a successful command. It now explicitly exits on the style-load
  sentinel or leaked markers and checks the actual TeX log. The broader
  styling suite checks the actual TeX log as well. This preserves and
  strengthens the existing intent, not a new authored fixture.
  Both strengthened styling checks subsequently passed (see below).

With the 30 functional suites passing in 449.30 s (36.69% below the
serial baseline) and the common CSS/review helpers verified, no further
large functional build consolidation is currently justified by this
audit. Revisit if later profiling identifies identical build contexts.
The central accessibility run, alternate contracts, and any additional
historical regression coverage remain distinct work.

## Maintainer verification: targeted static accessibility (2026-12-14)

Harness 09820e12229c65bdf1bae3154f551ca4af3ae43a; source
e49b49858fee2ce62131e99416ac557b7dfa1732. Evidence on maintainer machine:
 /tmp/ximera-regression-qwk1f77u. Real 128.68 s; overall exit 1.

- Both strengthened functional styling suites PASS (12.03 s, 12.36 s).
- Both HTML fixture builds PASS. Image-label inspection nonzero,
  math-response inspection PASS.
- The theorem/problem profiles selected one union of 15 PDF configurations.
  Build/validation, semantics and MathML steps all returned nonzero.
- The central runner continued through the inspectors. Five zero-exit
  steps, four nonzero. This confirms orchestration, but individual PDF
  failure causes, unsupported cases and HTML check details cannot be
  established from the console summary alone. Do not classify these as
  implementation defects until retained case reports have been reviewed.

The runner now summarizes native case statuses from retained static
accessibility reports, including expected defects, unsupported cases,
failures and unavailable evidence. It does not change inspector exit
codes or claim conformance. A zero-exit accessibility step is labeled
EXIT 0 rather than PASS because an expected defect can return zero.
Browser/runtime reports are not included in this static summary.
The standalone reporter can also read evidence from older runner versions:

```sh
python3 tests/regression/report_accessibility.py /tmp/ximera-regression-qwk1f77u
```

It never recompiles. The original reporter and its 16-test runner suite
were subsequently verified by the maintainer.

## Maintainer verification: static accessibility case report

On 2026-12-14 the maintainer ran the standalone reporter at harness
5172dcbdc4ea01984f1c33787c4c1b5c7ba193b1 over the retained targeted
evidence from 09820e1 / e49b498. All 16 unit tests passed in 0.130 s.

- HTML image-label inspector: both direct and baked fail only the
  modern_image_label assertion. The fixture puts xmalt inside image,
  alongside a separate legacy alt control. This is a specific failed
  compiler-label contract, not a complete accessibility assessment.
- HTML math-response inspection: both backends pass.
- PDF build/validation: 11 pass, one expected nonconformant control,
  three first-pass LuaLaTeX compilation errors (ximera-core,
  ximera-theorem, ximera-theorem-styled).
- PDF semantic inspection: 11 pass, three unavailable due to those
  compilation errors.
- MathML: 11 passing observations, three failing observations (two
  traditional nested-problem cases and their pair comparison), four
  unavailable observations (the three failed builds and one pair).
  Pair failures are derived observations, not extra failed documents.
  Root cause is not established by these counts.
- The original report did not print nested per-formula errors or pair
  comparison details. The reporter now includes a bounded subset of
  those and any recorded paragraph-hook imbalance; the maintainer has now
  verified the 17-test runner suite.

Keep the implementation unchanged during harness consolidation.
Inspect retained first-pass logs and native MathML diagnostics before
assigning causes. No rerun is necessary to retrieve these details.

## Maintainer verification: detailed retained diagnostics (2026-12-15)

Harness ed40112e3aa2134c1fc5dd4083f6220719264af0; retained source
e49b49858fee2ce62131e99416ac557b7dfa1732; all 17 runner unit tests
passed (0.142 s). The retained reporter output and first-pass LuaLaTeX
logs establish the following specific findings:

- ximera-core: fatal tagpdf paragraph-hook imbalance at end document,
  14 automatic begins vs 12 ends.
- ximera-theorem and ximera-theorem-styled: fatal tagpdf paragraph-hook
  imbalance at end document, 13 begins vs 11 ends in both. The styled
  fixture logged successful custom printstyle loading. Custom styling is
  therefore not necessary to reproduce the failure. The underlying
  source of the imbalance is not established.
- Both traditional nested-problem math fixtures fail on formula 4:
  expected one direct MathML math root, got 10. The pair has equal
  style-ignored topology; the failing mathematical structure is present
  even without the answer wrapper. Both cases compiled and passed UA-2
  validation. This is a separate fixture-specific structural finding.
- Both HTML image-label backends still fail modern_image_label;
  both math-response backends pass.
- The reporter reproduces the observed diagnostics without recompilation.
  No production code changes or expected-failure exemptions were made.
  Investigate the findings separately from harness consolidation.

## Failure log excerpts

After all selected steps finish, the runner prints the last 40 lines
of every nonzero step's retained log, along with its test ID, exit code
and full log path. Long individual lines are bounded to their last
2000 characters (with a truncation marker). This avoids interleaving
parallel diagnostics and keeps successful step logs quiet. Complete
logs and results.json remain unchanged; unavailable steps without a
log retain their existing diagnostic. Excerpts are only a convenience:
inspect the full retained log when the cause is earlier in the output.
