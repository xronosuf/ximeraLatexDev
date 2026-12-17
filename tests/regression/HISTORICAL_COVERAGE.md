# Historical regression coverage review — initial pass, 2026-12-14

Review current author-facing behavior, generated output, and compiler/server
interfaces rather than attempting to replay each obsolete implementation.
A historical bug is useful when its expected behavior still applies. Tests
of superseded private macros or removed implementation mechanisms should not
be reinstated just because a historical commit exists.

Reference: Comprehensive-Integration e49b49858fee2ce62131e99416ac557b7dfa1732.
The development branch is not equivalent; recent development history inspected
through 013d09f1a6e1ae2fcaf15fb66c2ac655f6101c39 (theorem HTML typo fix).
This is an initial targeted review, not an exhaustive commit-by-commit audit.

| Historical change or contract | Existing coverage / decision |
| --- | --- |
| Theorem CSS class typo (013d09f, 24daf31) | New assertion on existing run-smoke activity HTML: independent theorem-like and problem-environment tokens, two theorem wrappers, unique problem IDs. Avoid asserting the old or new heading implementation. |
| Generated adapters drifting from DTX | check-generated already compares extracted production files; semantic HTML assertion complements extraction. |
| Course default CSS and empty CSS artifacts (0360bcf) | check-default-files, check-course-css-bake, check-cfg-bake cover loading, disable/absence and literal preservation; audit exact empty-file behavior before adding a separate case. |
| xmalt/image labels (4afe17a, a558090) | Existing PDF image/object and HTML image-label fixtures; known failures stay visible. Do not treat printed label text as accessibility equivalence. |
| MathJax escaping / RGB (2a533ee) | RGB transform and math-response fixtures exist; escaping of literal special characters needs a specific source/HTML contract audit. |
| Doenet endpoint, embed height and head script (5906721, fb097d3, 7fcb010) | Existing styling fixture authors a Doenet embed; now assert the current iframe class, URL, width, and height on its existing HTML output. Both the tested integration revision and development use this contract. No new build; no network or runtime availability claim. Historical head script is not part of the current generated cfg contract. |
| Git mtime/key generation tooling (a812072, b4ddbdc) | Separate compiler/CLI investigation; not a class-style test. Identify non-network, disposable reproduction before adopting. |
| Deferred answer collector | Preserve optional suite and fixtures; exclude from routine profiles until MAC1140 PDF restyling resumes. |

The recent theorem typo test is designed to pass both wrapper implementations
where their public CSS contract agrees. The maintainer verified the new
assertion through run-smoke against e49b498; synthetic tests also cover the
valid and invalid HTML forms.

## Runtime priorities

The seven longest suites dominate the measured functional runtime (see
FUNCTIONAL_BASELINE.md). Prefer shared identical work or a new assertion on
existing artifacts. Do not remove independent footnote-only, mixed
interactive, no-video, or video fixtures merely because their assertions overlap.
Retain exact old tests when their public contract is still meaningful; use
separate contract variants where current branch behavior is genuinely different.

## First post-consolidation coverage addition (2026-12-15)

The existing styling fixture contains \doenet{fixture-doenet}{500}{300}.
Both e49b498 and development at 013d09f have the same generated HTML
adapter for this command. Extend the existing inspector to require exactly
one Doenet iframe with the current authored identifier and dimensions.
The expected beta.doenet.org URL is taken from the current source adapter,
not inferred from historical behavior. This asserts generated HTML, not
the availability or behavior of the remote service. Because default and
styled HTML are already compared for equality, checking the styled output
also covers the unstyled output on successful comparison.
The assertion is statically reviewed; real build verification is pending.

## Completed historical expansion — verification matrix (2026-12-17)

Reference implementation: Comprehensive-Integration
e49b49858fee2ce62131e99416ac557b7dfa1732. Last fixture implementation:
harness 2f134fa67b2bde39c3e61f0e7917c772ad8ad880. The maintainer's
toolchain ran all 33 approved logical groups in targeted batches and
33 runner unit tests. Earlier transient fixture/harness failures were
corrected and rechecked. These are bounded regression assertions, not
a claim of comprehensive runtime behavior or accessibility compliance.

**30 groups pass their asserted initial contracts; three groups retain
nonzero assertions/build failures.** A group can map to several checks,
and a suite can be nonzero while the individual group assertions pass.
The modern image-label failure is separate existing coverage, not
one of the 33 newly approved groups. Timing/evidence and earlier
corrections are preserved in HISTORICAL_IMPLEMENTATION.md.

| ID(s) | Executed suite | Status / scope |
| --- | --- | --- |
| H01–H06 | check-math-html | PASS direct/baked static math, export macros, scripts and feedback. No live grader or browser claim; H05 starred-label diagnostic not asserted. |
| H07 | check-course-css-bake | PASS bounded functional accents and baked HTML metadata; REVIEW PDF exact text mapping (naive-with-diaeresis extracted with dotless i and combining diaeresis; not Unicode-equivalent). Direct HTML and broader metadata mapping remain outside this fixture. |
| H08 | check-html-transform | PASS selected-source postprocessor absent/empty/nonempty activity CSS. |
| H09 | check-course-css-bake | PASS two distinct widths/IDs and following content. |
| H12–H13 | check-graphics-assets | PASS real PDF/HTML graphics, display math and nested source resolution. |
| H14 | check-graphics-assets, check-html-transform | PASS modern real TeX4ht SVG plus legacy generated-name SVG/PNG association with local fixture assets; not reconstruction of removed externalizer. |
| H15 | check-html-transform | PASS association and negative asset controls on the real module. |
| H23 | check-course-css-bake | PASS covered normalized activity paths and title/abstract association. |
| H24 | check-structural-roles | PASS five repeated no-cover child executions and nonempty PDF; control verifies existing six-child TOC. |
| H25 | check-course-css-bake | PASS populated, absent, empty activity abstracts and collection isolation. |
| H29 | check-course-css-bake | PASS documented preamble outcomes and preference for actual activity-local sidecars; REVIEW body-declaration HTML disparity and missing/stale sidecar fallback remain separate diagnostics. |
| H30 | check-authoring-semantics | PASS direct and baked PDF internal destination and external URI. |
| H33 | check-authoring-semantics | FAIL direct/baked PDF given/id state leaks; HTML metadata PASS. Strict expected isolation retained. |
| H37 | check-authoring-semantics | PASS nested content, wrappers and answerable grouping. |
| H40–H41 | check-luaxake-planning | PASS real CLI classification and dependency discovery/order. |
| H42 | check-luaxake-scheduling | PASS actual concurrent worker scheduling, retry and failed prerequisite skipping. |
| H43 | check-luaxake-planning, check-luaxake-targets | PASS controlled timestamp dependency planning and actual unchanged/rebuilt PDF/download. |
| H44 | check-luaxake-planning | PASS explicit single-file nodependencies behavior. |
| H46 | check-luaxake-companion | PASS actual generic article, PDF companion and SVG; Beamer deferred. The initial unavailable pdf2svg prerequisite was resolved. |
| H47 | check-luaxake-scheduling | FAIL explicit missing source exits zero despite logging error; actual failed compiler, independent completion and per-variant cleanup PASS. Strict exit assertion retained. |
| H50 | check-luaxake-scheduling | PASS job bounds, measured concurrency peak 1/2, invalid-config fallback. |
| H51 | check-developer-manual | FAIL maintained make target aborted during documentation TeX pass; precise first error/root cause pending. Explicit-only; output parity/content assertions not reached. |
| H53 | a11y-html-online-semantics | PASS direct/baked localized existing hidden hint headings, pairings and IDs. |
| H54 | a11y-html-online-semantics | PASS direct/baked nested ordered/unordered lists and semantic bibliography pairing. |
| H58 | check-authoring-semantics | PASS tested HTML proof/code/free-response boundaries. |
| H64 | check-luaxake-targets | PASS real PDF/handout/HTML individual and combined targets, answer visibility, download and absence of unrequested variants. |

### Outstanding source issues and review observations

- H33: unqualified answer inherits prior given/id flags in PDF, visibly
  revealing a response and duplicating an ID. Confirmed by both
  renderer logs and PDF extraction.
- H47: missing explicitly requested source logs an error but returns
  zero. Confirmed in the actual CLI, independent of worker stubs.
- H51: source documentation build failed during make; locate first
  TeX error before claiming a particular DTX correction.
- Existing modern image-label accessibility: unresolved labelledby
  target for xmalt. Observed on both direct and baked HTML in final
  batch; new H53/H54 checks themselves pass.
- H07 exact PDF extraction and H29 outcome declaration timing are
  retained REVIEW diagnostics; do not equate functional visual/text
  acceptance with accessible text extraction or claim body-outcome
  parity. Missing/stale local outcome sidecar diagnostic remains open.
- H45 already-known dependency scanning after end document remains
  a future targeted test when corrected. H16–H18, H31 and H60 remain
  excluded; H46 Beamer deferred; no new #272/#265 obligations.
  Answer collector remains separate/optional.

The full routine profile is not expected to be all-green on this
unchanged source. Keep the failed assertions visible and address source
defects on separate production work, then rerun the relevant suites.
H51 stays explicitly selectable rather than slowing routine runs.
Do not mistake the 30 passing logical groups for 30 passing suites.
