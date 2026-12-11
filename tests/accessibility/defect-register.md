# Accessibility defect and limitation register

This is an evidence-based attribution register, not an exemption list.
Keep the underlying assertions and their original failure statuses active.
A known upstream failure remains a failure; matching a known symptom does
not establish attribution for a new document, environment or toolchain.
Reproduce against the corresponding native control before assigning cause.
Do not infer full accessibility from veraPDF or the absence of new failures.

## Attribution categories

- Ximera implementation: behavior isolated to Ximera; identify whether it
  predates a change or is a demonstrated regression.
- Dependency compatibility: behavior isolated to a package/configuration
  choice, reproducible without Ximera where possible.
- Native LaTeX/tagging limitation: equivalent symptom reproduced in a
  matched native control; scope the finding to the tested package stack.
- Test fixture or inspection limitation: missing authored prerequisites,
  unsupported inspection, parser assumption or misleading diagnostic.
- Unresolved: insufficient evidence to assign cause.

Each entry should record a stable identifier, feature, attribution,
affected revisions and toolchain, reproduction, expected versus observed
behavior, evidence, correction or mitigation, and verification status.
Distinguish source-level evidence from actual execution, and structural
evidence from usability. Never silently reclassify failures as passes.

## Current register

| ID | Feature | Attribution | Status |
| --- | --- | --- | --- |
| A01 | Activity title paragraph hooks | Inherited Ximera implementation | Confirmed; temporary correction verified |
| A02 | Ordinary section/subsection heading tags | Inherited dependency compatibility (titlesec) | Correction committed and targeted regression verified |
| A03 | Minimal fixture title metadata | Test fixture | Corrected; verified |
| A04 | Indexed radical MathML | Native LaTeX/tagging limitation in tested traditional AMS configuration | Reproduced in matched controls; both Unicode mitigations verified in native and Ximera radical fixtures |
| A05 | Poppler MathML and ListNumbering warnings | Unresolved inspection/structure issue | Investigate separately |
| A06 | Boxed and decorated given-answer MathML fragmentation | Native LaTeX/tagging limitation reproduced with lua-unicode-math | Confirmed multiple-root anomaly; mitigation and usability pending |

### A01 — Unbalanced title paragraph hooks

Affected: immediate pre-#284 commit c2ee20000f5ce1ca5dea2f12505fbeb54c6cd9c1
and integration-based regression branch. Core and theorem fixtures fail
at end of document with 14/12 and 13/11 automatic begin/end paragraph hooks.
Independent activity formatting overrides replacing unpaired flushleft
with raggedright each removed one excess begin; both together compiled
and passed UA-2, including author and abstract. Six temporary substitutions
plus titleps also passed the three comprehensive fixtures. Keep title
fixtures active; titleps-only candidate still fails them. Chapter/section
role behavior and visual spacing are not yet verified.

### A02 — Missing semantic headings

Native article and article with titleps produce H1/H2/H1 in nested Sect
structures; article with titlesec and both historical/current Ximera
produce paragraph tags instead. All six pass veraPDF. The dependency-only
candidate 7729097436d766d237522f92dd286489b4ad0f2d restores native heading
semantics in the permanent 15-case suite with no other observed status
changes. Existing PDF/HTML functional suites and docstrip checks remain
pending. Authors should not rely on implicit titlesec in accessible styles.

### A03 — Missing metadata in minimal fixture

A deliberately title-free minimal Ximera test initially failed UA-2 rule
ISO 14289-2:2024:8.11.1:1 (dc:title missing). Explicit hypersetup pdftitle
corrected the fixture without a visible title; the permanent minimal case
now passes. Ordinary title/author metadata was verified in native article
and temporarily corrected comprehensive Ximera documents. This finding is
not evidence of a Ximera metadata propagation defect.

### A04 — Indexed radical structure

Observed December 10, 2026 on LuaHBTeX 1.24.0 / TeX Live 2026, veraPDF
1.30.4, qpdf 12.3.2, Poppler 26.01.0; DocumentMetadata tagging=on,
pdfstandard=ua-2, math/setup=mathml-SE. Matched article-mathml and
ximera-mathml fixtures at regression commit
feea5a0be5191f147d2dffb77a2a93effa703e02 use AMS mathematics without
explicit unicode-math or lua-unicode-math. Both compile and pass UA-2.
Both have nine Formula elements; formula 5 is the inline expression
$\sqrt[3]{x}$. Both have ten direct MathML math roots under this Formula,
instead of one root containing mroot with radicand and index. Expanded
tree inspection confirms repeated msqrt structures, separate mn index,
empty math/mstyle elements, and nested math in mtext; no mroot occurs.
The trees differ in some wrappers and marked-content references. All eight
other formulas meet the current structural checks.

Reproduction:
    python3 tests/accessibility/run-pdf.py --checkout . --output /tmp/a04-repro --case article-mathml --case ximera-mathml
    python3 tests/accessibility/check-pdf-mathml.py /tmp/a04-repro/summary.json --output /tmp/a04-repro/mathml.json

User evidence retained locally in /tmp/xm-a11y-mathml.Mv8XkXnV.
Native article independently reproduces the structural problem; this
does not establish identical output or exclude additional Ximera-specific
issues. Intermediate traditional radical typesetting is a plausible cause,
not a verified implementation-level diagnosis. Screen-reader effects
have not been evaluated. Do not relax the root/operation assertions.

Follow-up native probes in /tmp/xm-a11y-radicals.LMllFw7h:
traditional AMS, AMS + unicode-math, AMS + lua-unicode-math; each contains
ordinary square root, cube root and variable-index root. All three
compiled and passed UA-2. Subsequent qpdf inspection verified three
Formula elements per document. The traditional configuration produced
one math root with msqrt for the square root and ten direct math roots,
five msqrt and zero mroot for each indexed radical. Both Unicode
configurations produced one math root for every expression, with
msqrt(mi) for the ordinary root, mroot(mi,mn) for the cube root, and
mroot(mrow(mi,mo,mn),mi) for the variable-index root. This verifies
structural mitigation in native article on the tested toolchain, not
glyph fidelity or screen-reader behavior. Six permanent radical fixtures
now cover traditional and both Unicode configurations in article and
Ximera. Keep the traditional failure visible. The user ran all six permanent radical fixtures at 73aa6f7efd778ba244ec0e206af69bd9be74283e:
all compiled and passed UA-2, both traditional cases failed the two
indexed radical checks identically, and all four Unicode cases passed.
Within each Unicode package pair the article and Ximera topologies
matched after removing mstyle wrappers (raw topology differed).
Author-level opt-in to either package is therefore a verified mitigation
for the tested Ximera radical fixtures. Do not load both packages together.
Evidence: /tmp/xm-a11y-radical-matrix.VjM3NI1u. Full math/font, HTML,
answer and Sage compatibility and assistive-technology usability remain
unverified; do not change the class default on this evidence alone.

### A05 — Inspection warnings

Poppler reports StructElem wrong type for MathML tags and ListNumbering
wrong type warnings in several PDFs passing UA-2. qpdf inspection
confirms real namespaced MathML structures and marked-content references
in tested article and theorem fixtures, including all seven formulas
in default and styled Ximera theorem isolation. The raw ordered tag
topology matches for that style pair on baseline and titleps candidate.
This is not a glyph-content, attribute, ParentTree or screen-reader
verification. Determine cause and significance of each warning separately.

### Additional verified scope for A04

At 02cd83548184d941a61c39429396e6ca1c9cc96f, all six nested problem
mathematics cases compiled and passed UA-2 and the title/body marker
checks. Both traditional cases failed only formula 4 (ten direct MathML
roots). All four Unicode cases passed the mathematical structure and
formula depth checks; direct and default visible answer rendering had
identical raw tag topology within each Unicode package. This verifies
ordinary visible answers and the tested nested problems, not all answer
renderers, attributes, glyph content or screen-reader behavior.
Evidence: /tmp/xm-a11y-problem-math.XwIRli4M.


### A06 — Boxed and decorated mathematical structure fragmentation

User execution at 6dc740d85fac4cd3252cc74a4da4c809c2e87e65, TeX Live 2026,
LuaHBTeX 1.24.0, veraPDF 1.30.4, qpdf 12.3.2. Six matched native/Ximera
visible renderer fixtures use lua-unicode-math to remove A04 as a confounder.
The native equivalent is \ensuremath{#1} for plain,
\fbox{\ensuremath{#1}} for boxed, and
\underset{\scriptstyle\mathrm{given}}{\fbox{\ensuremath{#1}}} for given.
All six compiled and passed UA-2 and tagged title/body marker assertions.
Plain passed all three MathML checks. Every boxed formula (superscript,
fraction, indexed radical) had two direct math roots; every decorated
given formula had six. Native and Ximera pairs had identical ordered
topology after removing mstyle wrappers, though raw topology differed.
This reproduces the anomaly without Ximera, but does not establish its
precise upstream implementation cause, historical Ximera scope, glyph
fidelity, or actual assistive-technology effect. Keep assertions active.
Inspect raw root structures and test alternative renderers separately.
Evidence: /tmp/xm-a11y-answer-renderers.pZmrkPRy.
No production fix or workaround for A06 has been verified.
