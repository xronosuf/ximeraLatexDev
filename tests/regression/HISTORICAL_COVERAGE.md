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
