# Accessibility regression development

This directory is an **opt-in, independent** regression project. It makes no
changes to Ximera's production classes or existing functional regression
suites. PDF/UA-2 validation is valuable but is not a complete accessibility
certification or an assistive-technology usability assessment.

## Starting revisions

The development branch `work/accessibility-regression` was created from
`1b3da4c87b536873d834086e483ebb484121a09f` in
`XronosUF/ximeraLatexDev`. Its Git tree matched the upstream
Comprehensive-Integration merge `6fe102b48d36f3a63808d0fdb9548ff737273472`
(tree SHA `cf4376dc39488a4362b41743707d5158e18418db`).

| Comparison point | Exact SHA |
| --- | --- |
| Before styling PR #284 | `52cf7ceef6093c9d442d0084f8f2e29da7796db9` |
| After styling PR #284 | `0456d986d5563f53964eed89c9c2a70838075521` |
| Tested comprehensive integration | `1b3da4c87b536873d834086e483ebb484121a09f` |
| Accepted upstream comprehensive integration | `6fe102b48d36f3a63808d0fdb9548ff737273472` |

Use the **same fixture sources from this branch** against historical
checkouts. Record upstream master at its exact SHA when testing.

## Requirements and rationale

Python 3.10+ (standard library), LuaLaTeX and a sufficiently current LaTeX
tagging implementation, a complete Ximera TeX installation, and the veraPDF
CLI with PDF/UA-2 (`ua2`) support. TeX Live 2026 is preferred. The runner
does not install them or make them mandatory for existing functional tests.

The LaTeX Project currently documents
`\\DocumentMetadata{lang=en,pdfstandard=ua-2,tagging=on,tagging-setup={math/setup=mathml-SE}}`
placed before `\\documentclass`. This uses LuaLaTeX math tagging. Do not
replace it with obsolete `testphase` defaults; inspect kernel-specific
compatibility empirically.

- LaTeX tagging guidance: https://tagging-project.latex-project.org/documentation/usage-instructions
- veraPDF validation: https://docs.verapdf.org/cli/validation/
- veraPDF help: https://docs.verapdf.org/cli/help/

Check prerequisites with:

    lualatex --version
    verapdf --version
    verapdf -l

## First run

From the accessibility branch:

    python3 tests/accessibility/run-pdf.py --checkout . --output /tmp/xm-a11y-now

The output directory must not contain existing files. It retains the
exact fixture, styling override (if present), compilation logs, PDF,
recorder (.fls), veraPDF XML and stderr, and `summary.json`.

Initial cases:
- `article-control`: standard LaTeX control including headings, lists,
  math, links, and a footnote, to isolate tagging-toolchain failures.
- `article-amsthm`: standard `amsthm` theorem/definition/proof control,
  isolating native package tagging from Ximera-specific wrappers.
- `ximera-core`: Ximera problems, nested questions, sections, lists,
  math and footnotes.
- `ximera-theorem`: native theorem/definition/example/proof and problem
  semantics, addressing the amsthm-wrapper concern.
- `ximera-theorem-styled`: identical source input with representative
  PDF-only presentation overrides.

Compile without veraPDF for diagnostics only:

    python3 tests/accessibility/run-pdf.py --checkout . \
      --output /tmp/xm-a11y-compile --compile-only

All compile-only results are marked `not_validated`, never `pass`.
Missing tools cause explicit `dependency_missing` and a nonzero exit.
The validator's compliance status comes from its actual XML report, not
merely its process exit code. No PDF postprocessing or raw-byte equality
is used to infer accessibility.

## Historical comparisons

From a clone with the upstream commits fetched:

    git remote add upstream https://github.com/XimeraProject/ximeraLatex.git
    git fetch upstream
    git worktree add --detach /tmp/xm-a11y-before 52cf7ceef6093c9d442d0084f8f2e29da7796db9
    git worktree add --detach /tmp/xm-a11y-after 0456d986d5563f53964eed89c9c2a70838075521

(If `upstream` already exists, skip the add.) Use the *same testing
branch* to invoke the runner on each source tree:

    python3 tests/accessibility/run-pdf.py \
      --checkout /tmp/xm-a11y-before --output /tmp/xm-a11y-before-results
    python3 tests/accessibility/run-pdf.py \
      --checkout /tmp/xm-a11y-after --output /tmp/xm-a11y-after-results
    python3 tests/accessibility/compare-pdf.py \
      /tmp/xm-a11y-before-results/summary.json \
      /tmp/xm-a11y-after-results/summary.json \
      --output /tmp/xm-a11y-diff.json

Comparison exit codes: 0 = identical observed failing rules, 1 = observed
differences, 2 = incomplete/incomparable results. A runner exit code of
1 is not grounds to skip the comparison if validation XML exists:
nonconformance itself is a substantive baseline result. The comparator
classifies inherited/introduced/resolved failures and count changes
without suppressing old defects. It rejects fixture or toolchain version
differences as incomparable.

**Important:** failures may change because of package revisions,
font selection, the LuaLaTeX kernel or input differences; compare
using the same installed toolchain. Matching a validator rule is not
proof that the semantic problem has identical context; inspect the
retained rule descriptions and affected contexts and PDF structure
before assigning responsibility.

## Current status and next phases

The runner and initial corpus constitute **infrastructure, not validated
baseline results**. Runs on historical checkouts and a veraPDF-enabled
TeX Live 2026 environment are still required. Do not claim an
accessibility regression or improvement before observing and comparing
such runs.

The next PDF increment should inspect structure trees, math/MathML
associations, heading and reading order, alt text, footnotes, links,
tables and Xourse hierarchy; then add manual review checklists for
semantics that machines cannot reliably judge. For the amsthm
wrappers, isolate a pure article/amsthm control from Ximera's native
implementations and compare the pre- and post-PR #284 outputs, holding
style differences separate. Investigate `titlesec`, title processing,
image capture, list formatting and author attribution similarly.

Then add HTML tests using direct TeX4ht and LuaXake-baked output,
Playwright/axe-core, keyboard/focus/zoom checks, details/summary
foldables, default inline footnotes and opt-in popover footnotes.
Production server JavaScript/CSS changes must be tested separately.
The optional answer collector and deferred online styling hooks
are deliberately out of scope.

Document every independently reproduced defect with an affected
source revision, minimal fixture, compiler/validator versions, exact
diagnostics, and a proposed implementation-layer fix. Do not alter
production code merely to make this new suite green.
