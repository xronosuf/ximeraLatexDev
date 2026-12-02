# Styling reference — initial module inventory
Existing mechanisms and proposed direction; not an implemented hook API. Each module gets deeper review with signatures, scope, defaults, backend, generated targets and regression tests. No decorative hooks required for internal computation.

| Modules under src/ | Initial review |
|---|---|
| options, optionsxourse | Presets, load order; features.dtx proposed |
| packages, pagesetup | Standard geometry/font/page-style/list integration; titlesec, titletoc, enumitem |
| title, sectioning, activity, abstract | Separate role selection and structural processing from rendering; ToC, header marks, counters, references, inclusion |
| problem, makeCounter | Shared createProblemEnv, problemEnvironmentStart/End, problemNumber; separate increment/retrieval, preserve nested numbering |
| theorems | amsthm; preserve environment identity, optional title, numbering and HTML |
| answer, choice | Existing answer formats; marker/choice layout, visibility, collection, given semantics |
| hints, feedback, solution, freeresponse | Visibility and paired begin/end presentation; optional args, verbatim |
| outcomes | preOutcomeLine, postOutcomeLine, preOutcomeBlock, postOutcomeBlock, outcomeHeader; verify .oc lifecycle in nested documents |
| image | Width, alignment, default size, alt text and graph layout |
| only, suppress, clearEnv, hideEnv | Backend conditionals, prompt and suppression; distinguish executing from skipping |
| link, labels, hyperref, footnotes | Links, footnotes, reference anchors; preserve expandable footnotes |
| interactives/video, desmos, geogebra, google, graph, include, doenet | PDF fallback/resource renderer separate from embed semantics; include recovered HaLLMos support |
| interactives/javascript, sagemath, verbatim, jax | Computational vs displayed code, inert SagePlot HTML, validators, MathJax export |
| dialogue, foldable, accordion, xkcd | Presentation and disclosure/embed behavior |
| instructornotes, graded, ungraded, leash | Visibility and grading structure |
| enumerate, proof, macros, textcolor, css if present | Standard LaTeX integration, spacing, numbering, math style, colors |
| metadata, localization, logo, banner | Metadata/translation vs presentation |
| preamble, tikzexport, html, ending, utilitymacros | Loading/export boundaries and helpers |
| validators/* | Registration/extraction, online correctness; several entries historically inactive |

Existing answerFormatDots, answerFormatLine, answerFormatFlexibleLine, answerFormatFlexibleBox, answerFormatPlain, answerFormatBlue, answerFormatBoxed, answerFormatBoxedGiven, handoutAnswerFormat, defaultAnswerFormat, givenAnswerFormat, answerFormatLength provide a good starting point.
xmDefaultPreamble, xmDefaultPrintstyle, xmDefaultGraphicsPath have timing constraints. Automatic printstyle loads inside ximera before xourse finishes. pdfOnly skips argument execution in HTML, while onlyPdf groups in PDF and executes in a discarded box in HTML. Use explicit PDF-only style load after class for fullText.
Proposed title hooks: xmPrintBookTitle, xmPrintPartTitle, xmPrintChapterTitle, xmPrintActivityTitle, xmPrintPracticeTitle, xmActivityTitleFont, xmBeforeActivityTitle, xmAfterActivityTitle, xmAbstractFormat. Signatures TBD; role selection must not blindly redefine headings.

## MAC1140 acceptance
Physical A4 portrait color perfect-bound paperback; mirrored margins (30 mm inside, 20 outside/top, 22 bottom provisional); balance readability and price. Print-only printStyle.sty from fullText.tex, with online accessibility intact. Treat prior book as replacement/revision in spirit; separate ISBN if required. Old preamble style and manual are historical inspiration. Use QR codes with compact captions More practice / Watch lecture / Interactive graph, front-matter explanation and stable public URLs; scan-test. Instantiate randomized exercises via separate SageTeX run and cached .sout, plus QR for unlimited practice. Suppress inline answers/marks/automated feedback but preserve given answers and intentional worked examples. Optional generated answer appendix, section/practice/problem/subanswer IDs; start four columns, compare three/five; preserve math on one line where feasible, wrap/span exceptions. Hybrid sectionReference(label, online fallback) with automatic PDF references and standalone fallback. Standardize underlying heading semantics when helpful in both modes. Cover separately. Use public API only; add general hooks for genuine gaps.

## Candidate author attribution hook
The baseline reconciliation branch introduces `\xmAuthorAttributionFormat{author data}` for ordinary activity PDF title attribution; its default prints `Author(s):` followed by the data in the bottom insertion area, independent of footnote marks. Not yet promoted to development; full candidate PDF/HTML regression pending. Book cover and chapter/section title presentation remain unchanged until title refactor.

First implemented choice style hook: `\xmCorrectChoiceMark` (zero arguments; default `\checkmark`), called only for a correct visible PDF mark. Override with `\renewcommand{\xmCorrectChoiceMark}{...}`; keep math/text compatibility. The visibility switch `\xmShowCorrectChoiceMarksfalse` is independent of the symbol and handout presentation. List and inline spacing are maintained by the owning renderers.

Third migration: label hooks `\xmHintLabelFormat`, `\xmSolutionLabelFormat`, `\xmInstructorIntroLabelFormat`, `\xmInstructorNotesLabelFormat` (zero arguments), `\xmFeedbackLabelFormat{translated feedback condition}` (one argument, preserve literal/detokenized behavior); corresponding `\xmHintBodyFormat`, `\xmSolutionBodyFormat`, `\xmFeedbackBodyFormat`, `\xmInstructorBodyFormat` (zero arguments); `\xmAfterInstructorBlock` (zero arguments). Defaults reproduce existing labels, body font and bottom rule. These are presentation hooks; existing HTML adapters remain unchanged, and solution/instructor HTML use the same labels by default. Keep semantic state and open/close groups outside hooks.

Fourth migration hooks: `\xmPromptBodyFormat` (default gray!50!black), `\xmFreeResponseLabelFormat`, `\xmGivenFreeResponseLabelFormat` (existing translated bold labels with spacing), `\xmFreeResponseBodyFormat` (empty). The new feature switches are separate from these hooks. Prompt transparency in xake/HTML and freeResponse HTML adapter are unchanged. Activity numbering remains normal-title presentation only until the title/sectioning refactor.

\xmPracticePathFormat{path} (one argument) prints the practice filename by default using texttt/detokenize; visibility is independent.

Existing xmNestingFrameColor and named palette remain the frame styling interface. The new independent frame/color booleans are initialization-time controls.

\xmLinkFootnoteText{link text}{url} controls named-link footnote content, not link or footnote creation. \xmPrintedAltTextFormat{description} controls the visible printed alternative text (including default font and color).

\xmAccordionItemHeadingFormat{title} defaults to paragraph; it is a PDF heading renderer, not the HTML accordion header.

\xmHtmlOnlyBodyFormat is the zero-argument PDF review formatter, default red!50!black; defined in both backends for shared-preamble customization, called only by the PDF review renderer.
