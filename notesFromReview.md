# Notes from manual housekeeping review

Review branch: work/feature-and-styling-refactor
Started: 2026-12-07
Reference checkpoint: a46e159950bead57ede2169171ff03379cafcd72

This is a working list of observations, requirements, questions, and possible follow-up changes from the manual review of the generated classes. It is NOT an approved implementation plan. The relocation candidates below come from a cursory inspection of the active class and adapter files; neither the necessity of relocation nor the suggested destination has been established. Verify dependencies, documented author usage, initialization and option order, compiler paths, external consumers, and regression behavior before making changes. Line numbers refer to the review version of ximera.cls at the checkpoint above and will drift.

Continue editing the generated review files deliberately; do not regenerate from .dtx until the manual review is complete. Do not modify xronos/custom or the textbook repositories during this pass. Record approved decisions separately from hypotheses. The optional answer collector is a separate review.

## 1. Author inheritance and attribution — explicit desired behavior; review implementation updated (see section 8)

An `\author{...}` declaration may be made in either a standalone ximera activity or a xourse document. A xourse-level author declaration should establish the default author for all its included activities. An activity containing its own author declaration should override that default locally, for that activity only. Activities before and after the override that do not declare their own authors must still inherit the xourse author. The cover's author must remain the xourse author.

Example: xourse author Alice, activity A has no author, activity B declares Bob, activity C has no author, activity D declares Carol, activity E has no author. Expected effective authors: Alice, Bob, Alice, Carol, Alice; cover: Alice. Standalone activities should continue to use their own declared author.

Current implementation (ximera.cls ~983–1009 and 1920, xourse.cls skip@preamble and xm@inputActivityFile):
- Global author setter writes @author; xm@setLocalAuthor uses a local definition instead.
- xm@beginActivityAuthor restores xm@defaultAuthor and temporarily uses the local author setter; inclusion is grouped.
- xm@defaultAuthor is captured during class loading, including a final snapshot after automatic preamble/printstyle loading, but ordinarily before the actual xourse document preamble's author declaration. This suggests the desired inheritance may be broken for a xourse-level author declared after documentclass. Confirm by compilation; do not assume this is a verified runtime failure.
- Investigate moving the collection-specific default capture and local-author setup (xm@defaultAuthor, xm@setLocalAuthor, xm@beginActivityAuthor) to xourse.cls, or restructuring them more simply. Keep ordinary author declarations and shared attribution formatting/printing available in ximera.cls. Capture the effective default at an appropriate point after the xourse's author declaration; preserve automatic preamble/printstyle contributions where applicable.
- Test standalone explicit/no author, xourse preamble author, preamble-provided default, mixed inherited and explicit activity authors, subsequent restoration, practice and chapter/section roles, cover attribution, noauthor behavior, and HTML metadata. Decide separately what (if anything) xourse defaults should mean for independently compiled online activities; do not silently change publishing metadata.

## 2. Automatic xourse table of contents — relocation implemented, pending testing

- Previous switch: ifxmShowBookTOC, default true, and notoc option in ximera.cls (~128–129, 368).
- Actual use: automatic tableofcontents after the xourse cover in xourse.cls. Does not govern explicit tableofcontents calls.
- Commit a46e159950bead57ede2169171ff03379cafcd72 moved ownership to xourse.cls using ifxmShowXourseTOC and a local notoc option. xourse.cls is flagged MANUAL REVIEW PENDING.
- The old ximera.cls switch/default were commented out in Jason's manual review and the remaining active option was removed in b22a4dc. Source migration, any external reference updates, and compile testing are pending.
- Verify ordinary xourse, notoc xourse, standalone activity, and HTML navigation behavior. Check the redundant consecutive clearpage calls separately if desired.

## 3. Potential xourse.cls relocations — preliminary, not approved

| Current ximera.cls item (approx. line) | Observed purpose / consumer | Initial hypothesis and things to verify |
| --- | --- | --- |
| ifxmBreakAfterActivity (130), nonewpage option (369) | Page break between included activities; xourse.cls xm@finishActivityInclusion | xourse.cls; handle nonewpage locally. Verify pagination and option forwarding. |
| ifxmShowPracticePaths (132) | Print a practice file path in xourse.cls practice | xourse.cls; currently configured by shared handout/full-content export presets. Avoid duplicating presets; verify paths, author overrides and option precedence. |
| ifxmSkipActivityBodies (324–325) | Replaces activity/practice inclusion commands with no-ops in xourse.cls | Possibly xourse.cls, or remove the switch if unnecessary. See section 4. |
| xmBookTitleFormat (1040–1053) | Formats xourse cover; consumed by xm@processBookTitle | xourse.cls; preserve printstyle customization and load order. |
| xmBetweenActivities (1055) | Spacing between included activities when page breaks disabled | xourse.cls; preserve spacing and printstyle hooks. |
| xmPracticePathFormat (1056) | Formats printed path of included practice file | xourse.cls; preserve printstyle hooks. |
| xm@defaultAuthor, xm@setLocalAuthor, xm@beginActivityAuthor (984–989, 1920) | Default/local author handling for included activities | xourse.cls for collection-specific logic, with shared author infrastructure in ximera.cls. See section 1. |
| xmChapterPretitleFormat, xmChapterTitleFormat (1061–1062) | Chapter-role title presentation | Possibly xourse.cls; audit standalone use and printstyles. |
| xmSectionPretitleFormat, xmSectionTitleFormat (1063–1064) | Section-role title presentation | Possibly xourse.cls; audit standalone use and printstyles. |
| xmChapterToCFormat, xmSectionToCFormat (1068–1069) | Chapter/section role ToC entries | Possibly xourse.cls; preserve activity ToC behavior. |
| ifxm@insidePractice, xmPracticeTitleFormat (1072–1074) | Tracks practice inclusion and formats its title | Possibly xourse.cls; shared activity title renderer currently depends on this state. Avoid introducing undefined commands in standalone activity titles. |
| xm@renderRoleTitle (1075–1081) | Dispatches practice vs ordinary role title formatting | Possibly separate xourse-specific override from shared title rendering. |
| xm@processChapterTitle (1098–1106) | Renders activity with chapter role; updates numbering, ToC, answer-location hook | Possibly xourse.cls; check counters and optional answer package integration. |
| xmSectionRoleHeadingStyle, xmSectionRoleSubheadingStyle, xm@sectionRoleSection, xm@sectionRoleSubsection, xm@processSectionTitle (1108–1129) | Section-role rendering, renumbering, local section/subsection remapping | Possibly xourse.cls; preserve role-specific numbering, grouping, ToC and answer-location hooks. |
| xm@titleProcessor, xm@dispatchTitle, xm@selectTitleProcessor (1133–1140) | Dispatches title processing among activity/chapter/section roles | Split shared ordinary maketitle from collection-specific selection if appropriate; verify one-shot cover restoration. |
| activitystyle, chapterstyle, sectionstyle, associated sectiontitlenumber (1153–1164) | Sets activity roles; activitystyle also consumed in xourse.4ht | Possibly xourse.cls plus backend overrides; check author-facing usage and export semantics. Counter may have shared dependencies. |
| ifxmUseExportTitleRoles and role override (326–327, 1174–1177) | Alternative chapter/section role strings for export | Possibly xourse.4ht for HTML behavior, xourse.cls if non-HTML export paths require it. Verify both before eliminating switch. |

Important caveat: the parent ximera.cls currently loads the automatic author preamble and PDF printstyle before returning to xourse.cls. Moving public formatting hooks naively can break printstyles that redefine them or overwrite their custom definitions. Investigate initialization sequencing before moving hooks. Do not rearrange the nuanced file-loading machinery simply to save lines.

Shared activity title formatting, ordinary maketitle, running headers, activity numbering, and ordinary activity section numbering have standalone consumers. They should not be moved wholesale just because they are adjacent to collection-specific code. The larger explicit textbook structure experiment is separate from this housekeeping pass.

## 4. SkipActivityBodies — removal approved (see section 7 for latest status)

Current behavior observed in ximera.cls (~324, 372, 387–390) and xourse.cls (~101–113):
- Default false: activity and practice commands read the referenced file in a group, with their normal inclusion side effects.
- The xake class option and detection of HCode both set it true.
- When true, xourse.cls replaces activity and practice commands with no-op definitions, so the full files are not read.
- xourse.4ht later redefines both commands to emit activity-card links (xm@emitActivityCard), retaining role, file reference and options. In online delivery the xourse is a collection of references, not a concatenation of all activity bodies.
- The underlying distinction between PDF inclusion and online navigation must remain. Investigate whether the intermediate no-op definitions are redundant under TeX4ht, since the adapter already replaces the commands. Trace actual xake/luaxake/xmlatex compiler paths, particularly xake without HCode, adapter load timing, and any non-HTML export runs before removing or moving the switch.
- If the switch survives, xourse.cls is a likely owner, with shared option handling considered separately. Test ordinary PDF, handout, xake-only, tikzexport and actual HTML; verify cards, roles, options, ordering, and absence of unintended file inclusion.

## 5. Potential HTML adapter relocations — preliminary, not approved

| Current ximera.cls item (approx. line) | Observed purpose | Initial hypothesis / risks |
| --- | --- | --- |
| HTML branch of link (1272–1283) | Emits anchor markup; starred and unstarred behavior, optional link text | ximera.4ht; keep public signature and PDF implementation in class, preserve URL handling and target behavior. |
| HTML learning outcome wrapper, outcomeBlock, markup in displayOutcomes (729–736, 749–761) | Outcome headings and HTML container tags | ximera.4ht rendering hooks; preserve lookup precedence, output stream lifecycle, author customizations and outcome content. Leave file-loading mechanics alone. |
| MathJax macro export (1785–1807) | Opens .xmjax, exports prompt environment, intercepts newcommand and DeclareMathOperator | ximera.4ht or early HTML initialization module; interception must precede author macro definitions and preserve export order and luaxake consumption. May need to remain in class for timing. Investigate before moving. |
| Export role overrides (1174–1177) | Sets chapter/section card role strings | xourse.4ht for actual HTML; verify non-HTML export expectations (also section 3). |
| HTML accordion branch (1822–1826) | HTML-specific accordion environment behavior | ximera.4ht; inspect existing accordion adapters, semantic markup, identifiers and whitespace before changing. |
| ifxmShowOnlineProblemNumbers (108), onlineProblemNumbers option | Consumed in ximera.4ht for online problem numbering | Keep centralized configuration unless there is a compelling reason to move; class options must be available at the appropriate time. |
| ifxmUseExpandableHints (151) | Consumed by ximera.4ht for hint rendering | Same concern: shared early configuration may belong in class even though renderer is HTML-only. |

No specific new ximera.cfg relocation has been established. ximera.cfg already contains document-wide TeX4ht configuration, CSS generation and conversion infrastructure. There is no xourse.cfg at the root of this review branch. Do not introduce one without demonstrated need.

## 6. Architectural review principles and guardrails

- ximera.cls: shared configuration, individual activity definitions, shared counters/keys and default PDF rendering.
- xourse.cls: collection-only inclusion, cover, automatic ToC, inter-activity pagination, practice and collection structure.
- ximera.4ht: HTML activity and interactive-element rendering/semantic markup.
- xourse.4ht: collection activity cards, roles, online navigation markup.
- ximera.cfg: document-wide TeX4ht configuration and conversion infrastructure.
- These are preliminary boundaries, not rigid rules: package loading, graphics drivers, shared conditionals (ifonline, ifonlineTF, htmlOnly, pdfOnly), shared problem counters and answer/choice keys, public definitions with PDF fallbacks, localization, and early preamble/printstyle setup generally should remain where they are unless a concrete improvement is demonstrated.
- Preserve documented author interfaces, HTML IDs/tags/classes, grading and validation, PDF formatting and printstyle overrides. Configuration can legitimately be in a shared class while implementation is in an adapter.
- Prompt review: ifxmShowPrompts controls only the documented prompt environment (online-specific response structures); keep it, clarify its comment. Related style/plain-export switches warrant later implementation review, not automatic removal.
- No compilation/regression tests have yet been run for these review-stage proposals. Before integrating, update the appropriate .dtx sources, regenerate, and run the regression suite; do not change expectations merely to hide accidental regressions.

## 7. Centralize PDF versus HTML detection — requested architectural review

Use one authoritative compilation-backend predicate across the classes and adapters. Audit active legacy ifxake/iftikzexport and direct ifdefined HCode tests as encountered; replace tests that merely distinguish HTML from PDF with the centralized mechanism, rather than inventing more Boolean switches. Do not assume all legacy option checks mean the same thing: explicit non-HTML export modes, backend initialization timing, compiler-specific capabilities and deliberate presentation settings may need separate treatment.

- Existing public interfaces: htmlOnly, pdfOnly, ifonlineTF, ifonline, onlyHtml and onlyPdf (ximera.cls ~674–722). Prefer the strict ifonline conditional for internal implementation logic, especially early package/option handling, definitions involving parameter tokens, verbatim, and conditional expansion. Use content wrappers where their existing semantics are appropriate.
- Currently ifonline is initialized late (~717–722) using ifdefined HCode. Investigate moving this single detection to an early shared initialization point before its first consumer. xourse inherits ximera, so do not duplicate the detector in xourse unless an actual pre-parent-load need is established; if necessary use a common initialization module. Check .4ht/.cfg loading timing and all supported compiler entry points.
- Important semantic difference: htmlOnly can intentionally emit content in PDF when xmShowHtmlOnlyInPdf is enabled (and applies formatting/grouping in that branch). ifonlineTF currently concatenates htmlOnly and pdfOnly, so both branches can execute in PDF with that override. See existing BLOAT REVIEW B13. It is not currently a strict backend selector. Investigate desired public compatibility and whether to make ifonlineTF strictly exclusive; do not silently change the public review override. Internal logic should not depend on the presentation override. Preserve existing hidden-environment body execution and whitespace semantics.
- Review direct HCode checks in export presets, hyperref/package and graphics initialization, math/theorem formatting, outcomes, styled blocks, verbatim listings, link rendering, recordvariable, solution/instructor behavior, MathJax export, accordion and printstyle loading. These are examples, not an exhaustive inventory or authorization to change them without tracing dependencies. Actual HCode calls for HTML markup are not redundant detection tests.
- Verify that xake and tikzexport class options are not used as proxies for backend identity when they can also be passed in a PDF run. Preserve or explicitly retire any real non-HTML export behavior separately. Do not conflate independent presentation settings with compilation mode.

### Follow-up findings on SkipActivityBodies (section 4; removal approved)

- Upstream base/upstream-master and historical commit f4d92a638340 already use ifxake in xourse.cls to replace activity/practice with no-ops. The new Boolean merely separated that responsibility from ifxake.
- Current luaxake/luaxake compiler definitions (~132–230) use make4ht for HTML, ordinary pdflatex for PDF, and tikzexport (not xake) for pdfexport. Explicit xake options in alternative compiler commands are commented out.
- MAC1140's Serve Test/Production tasks call serve-target.sh -> xmlatex ghaction; the reviewed development xmlatex delegates to luaxake ghaction. The MAC1140 Codespace uses v2.7.2-full; the actual installed container executable was not independently inspected.
- xourse.4ht already replaces activity and practice with card emitters. In standard HTML runs, the intermediate no-op definitions appear redundant provided no inclusion occurs before the adapter overrides them.
- Legacy xmScripts/xmlatex texHtml (~806–820) still actively invokes pdflatex with explicit xake and tikzexport options, followed by make4ht. This first non-HTML pass has no HCode/HTML adapter, so replacing its historical ifxake behavior with strict ifonline is not equivalent. Decide whether to retire that path or retain its special behavior separately; trace callers before deciding.
- Decision (2026-12-07): remove ifxmSkipActivityBodies as an independent feature switch. The two no-op blocks have been deleted from the generated xourse.cls in commit 0149e2da13ee2f4e7f099d8c6a729a28bc42960d; xourse.4ht remains responsible for HTML card generation. The declaration, default and two true assignments in ximera.cls are intentionally left for Jason's manual cleanup. The .dtx migration and regression tests remain pending. If an early HTML guard proves necessary, use the centralized strict backend conditional. If legacy non-HTML xake behavior must remain supported, address it separately rather than misidentifying a PDF run as HTML. Check the remaining xake option and ifxmUsePlainPrompts separately.
- Add a focused xourse fixture with activity/practice body sentinels, role/card/options checks and actual HTML compilation, normal and handout PDF, and explicit xake non-HTML mode if retained. Existing option matrix's xake case is a standalone activity, not a book-xake case. No runtime verification yet.

Prompt clarification: xmStylePrompts controls only special PDF formatting of visible prompt environments through xmPromptBodyFormat (default dark gray); it does not affect visibility or other prompts. Clarify the comment during manual review.


### Diagnostic override for online-only content — clarified intended behavior (2026-12-07)

- Retain xmShowHtmlOnlyInPdf as a generic, normally false diagnostic switch. Its purpose is to temporarily allow content marked for online/HTML-only compilation to be processed and displayed in a PDF for inspection and troubleshooting. The override is intentional, not itself a bug.
- It should support document-wide use and temporary local/scoped use (e.g. within a TeX group); verify the true/false assignments, grouping, and both the htmlOnly command and onlyHtml/onlineOnly environments. Check the existing legacy xmPrintHtmlOnlyAlsoInPdf gate for compatibility. The diagnostic switch must not change the actual compilation-backend identity.
- This is a temporary diagnostic tool, not a recommended permanent authoring or production presentation mechanism or workaround for intended behavior. Document that explicitly at the switch declaration. Suggested replacement comment in ximera.cls (and later in its .dtx source):

    \xmShowHtmlOnlyInPdffalse% Diagnostic only: temporarily allow HTML-only content in PDF (globally or locally). Default: omit; not for permanent use.

- The possibility of HTML-only content also appearing in a diagnostic PDF is deliberate. In particular, the existing ifonlineTF composition can execute both content branches during that diagnostic run; do not treat this alone as a defect or silently remove diagnostic content. Keep strict backend-only internal decisions independent of this override, using the centralized ifonline predicate or an equivalent strict selector. Verify/document public wrapper semantics in the later centralization review.
- No changes to the diagnostic implementation or to ximera.cls were made in this step; the comment and implementation review remain pending.

## 8. Processing checkpoint — 2026-12-07

Manual line-by-line review is paused while the notes are processed. The following changes are implemented in the generated review files, but not compilation-tested or migrated to .dtx sources.

| Item | Disposition / commit |
| --- | --- |
| Automatic ToC | Completed parent option cleanup; switch now solely in xourse.cls. b22a4dc. |
| SkipActivityBodies | Removed remaining declaration/default/assignments from ximera.cls; the two no-op blocks were already removed from xourse.cls. b22a4dc. Legacy texHtml compatibility still requires a decision. |
| Diagnostic override | Fixed missing newif declaration (duplicate false assignment in manual edit), retained default false and diagnostic-only wording. b22a4dc. |
| Prompt wording | Clarified visible prompt styling and plain-export prompt environment comments. b22a4dc. |
| Strict backend detection | Move existing ifonline initialization to before features/options. Replace 23 active direct ifdefined HCode tests in ximera.cls with ifonline; one direct detector remains. No active matching tests found in xourse.cls or the reviewed .4ht/.cfg files. Preserve htmlOnly/pdfOnly/ifonlineTF visibility semantics and historical commented code. dc6798d. |
| Author inheritance | Remove early captured default and inherit live xourse author through existing inclusion group. Local author setter in xourse.cls; standalone global author setter and attribution unchanged. d9f63ee, 1efdf80. |
| Inter-activity pagination | Move ifxmBreakAfterActivity and nonewpage option to xourse.cls. 9976466, 22a8ef4. |
| Focused test | Added tests/regression/check-housekeeping-review.sh for collection inheritance/overrides, option handling, diagnostic scope, strict backend identity and HTML cards without activity bodies. db0dfa4. Not run yet. |

### Remaining candidates and decisions

- Practice-path visibility: retain central configuration for now because handout and full-content export presets set it before the author preamble/printstyle. Relocating it without introducing a duplicate preset system needs a dependency/load-order design.
- Cover, inter-activity spacing and practice-path formatting hooks: class already explicitly defines them before automatic preamble/printstyle loading. Moving them to xourse after LoadClass would break customizations; moving before LoadClass may remove hooks from standalone documents that load the same printstyle. Audit actual customizations before moving. The same concern applies to role-specific title hooks and practice title formatting.
- Chapter/section role dispatch: keep intact pending standalone author usage, adapter role and non-HTML pdfexport verification; avoid preempting the separate explicit-book-structure experiment.
- HTML rendering relocations (link, outcome wrappers, accordion, role strings, MathJax export): still pending detailed adapter/initialization review. Central detection is now in place but moving rendering definitions is a separate change. MathJax must capture author declarations early, and accordion has an existing serialization/load-order warning. Do not move merely to reduce class line count.
- Keep online problem numbering and expandable-hint switches centrally configurable unless a specific improvement is demonstrated.
- Keep xake and tikzexport options and remaining plain-prompt/export-role behavior for now; decide legacy compiler support explicitly, rather than assuming non-HTML runs are HTML.
- Existing ifonlineTF remains a content wrapper (both branches can appear in diagnostic PDF); audit internal consumers for whether strict ifonline is more appropriate. Preserve public diagnostic behavior.
- Regression suite includes references to deliberately removed undocumented legacy switches (e.g. presentation-switches.tex). Update fixtures only to reflect approved semantics, not to mask regressions. Run focused housekeeping test before larger matrix; no .dtx regeneration until manual review is complete.

## 9. Backend detection timing — additional verification (2026-12-07)

Jason specifically cautioned that compiler wrappers and TeX4ht adapters may redefine or bypass class code and that an early cached ifonline may not always be equivalent to a fresh ifdefined HCode. Treat the consolidation in dc6798d as a review-stage proposal until real Ximera compilation verifies it. Distinguish backend identity from actual availability of a particular TeX4ht command or hook: genuine capability checks should stay direct where needed.

Source review:
- The current luaxake HTML compiler modes all invoke make4ht; the legacy xmlatex texHtml path invokes pdflatex first and then make4ht. The preliminary PDF pass is not HTML and remains a separate legacy-support question.
- No active direct HCode detection, ifonline redefinition, onlinetrue/onlinefalse assignment, or HCode redefinition was found in the reviewed xourse.cls, ximera.4ht, xourse.4ht or ximera.cfg. Actual HCode markup calls were untouched.
- TeX4ht's developer documentation (https://www.kodymirus.cz/tex4ht-doc/ForDevelopers.html, sections 10.1–10.2) explains that ordinary .4ht adapters are normally loaded after begin{document}, but early package hooks can intervene in package/class loading. The February 2024 make4ht update (https://ctan.org/ctan-ann/id/mailman.6765.1708800178.3764.ctan-ann%40ctan.org) moved tex4ht.sty loading before the processed document. Older launchers may bootstrap HCode before the document as well. Do not infer timing for untested external wrappers solely from these facts.

Executed an isolated initialization-order experiment with actual local TeX Live 2025/dev/Debian, pdfTeX 1.40.26 and make4ht v0.4c. A minimal parent class cached ifonline at class entry, with an inheriting collection class, corresponding .4ht adapters and .cfg; it compared the cached value with live ifdefined HCode at every probe and raised an error on mismatch. Tested both document classes using pdflatex, LuaTeX make4ht (-l), default-engine make4ht, and legacy htlatex: 8/8 compilations passed. Probes covered class entry, after LoadClass, after hyperref and TikZ loads, class exit, after parent class loading, author preamble, class/author begin-document hooks, .4ht and .cfg loading where applicable, document body, inside and after TikZ picture. All PDF probes were false/false, all HTML probes true/true. No discrepancy observed.

Limitations: this is a synthetic timing fixture, NOT a build of the actual Ximera repository, not a proof for arbitrary compiler hooks, and not a run inside the Codespace v2.7.2-full container. GitHub network access was unavailable to the local TeX runtime. The actual branch was inspected through the GitHub connector. Keep the existing changes provisionally; no further class or adapter edits made in this verification step.

Before accepting the centralization, run the real Ximera/xourse regression matrix and baked HTML fixtures, plus a Codespace-equivalent make4ht run and the focused housekeeping test. Ideally instrument the actual class in a temporary test copy to compare the cached value with fresh HCode detection at early option processing, later package/class setup, preamble, adapter initialization, body-time branches (notably link and styled blocks), MathJax export and printstyle loading. Check both standalone and collection documents; include graphics, answer/choice interaction, outcomes, accordion, authors, and custom printstyles. If any divergence occurs, investigate its timing and distinguish actual backend checks from capability checks; preserve direct detection at exceptional sites rather than forcing uniformity. Do not change public diagnostic override semantics.

## 10. Second processing checkpoint — 2026-12-07

Jason accepted the centralized ifonline checks provisionally, with real repository compilation tests on his laptop as the acceptance gate. Do not restore the former direct checks merely out of a general concern about initialization, but investigate any demonstrated difference.

Implemented in the generated review files (not yet migrated to .dtx; actual Ximera compilation pending):

| Item | Disposition |
| --- | --- |
| ifxmUseExportTitleRoles | Removed in 5f07689. The existing export-preset selection already has exactly the same value at the point of chapterstyle/sectionstyle definition. Retain the shared early role selection because the active non-HTML pdfexport path still requests tikzexport and author preambles may use role commands before adapters load. |
| ifxm@insidePractice | Removed in cece79c + 9bc6e58. Ordinary rendering is now the default macro; xourse locally selects the practice renderer inside the existing inclusion group. Preserve the public xmPracticeTitleFormat customization point (dynamic lookup, not a frozen copy) and explicitly select the ordinary renderer for activity inclusion. These commits are a dependent pair; test the resulting head, not the first commit alone. |
| ifxmUsePlainPrompts | Removed in 1836f1c. HTML retains the transparent prompt environment via ifonline, including its early MathJax definition. Explicit legacy xake uses the existing xmShowPrompts true and xmStylePrompts false settings; with handout it still overrides prompt visibility. The legacy PDF path now uses the normal grouped prompt implementation and its visibility/style switches remain overridable later, rather than bypassing them entirely. This is intentional consolidation, but test legacy xake presentation. No claim of exact equivalence for unusual grouping-sensitive legacy documents. |
| Feedback label formatting | In 5f07689 + a4b5e7a, choose the strict backend before selecting the formatting branch; diagnostic visibility should not cause a duplicate feedback label. Public ifonlineTF remains unchanged. |
| Link HTML rendering | f4f5adc + 9494139. Move to ximera.4ht, preserving starred/unstarred target and optional text/URL signatures; PDF class keeps the existing footnote gate. Adapter initialization must precede use; stored author-preamble commands that expand in the body should work. Test actual Ximera compilation, including begin-document timing if needed. |
| Learning outcome HTML rendering | Same pair of commits. Class owns file lookup, closeout, pre/post list formatting and shared renderer; adapter owns outcomeHead/outcomeContent markup. Preserve HTML outcomeBlock customization point before preamble, and currfiledir then currfilebase lookup order. This changes when the HTML default rendering becomes available (adapter load), so test body-time use and any early consumers. |
| Tests | Extend check-housekeeping-review.sh for PDF author/group behavior, collection roles, practice renderer, strict backend vs live HCode, diagnostic overrides, four link signatures and targets, outcome containers, and legacy handout+xake prompt display. fbcb947, 8d8b57b, 74bce28. TeX typeout checks for HTML read the actual .log, not make4ht stdout. |

Verification completed in this step: source-level check of generated classes/adapters found no active references to the removed SkipActivityBodies, UseExportTitleRoles, insidePractice, ShowBookTOC, old outcome wrapper or old author snapshot helpers. A local standalone synthetic class and its .4ht adapter using the same link and outcome rendering code compiled successfully with pdflatex and LuaTeX make4ht; the HTML contained the expected outcome containers, heading, item and all four links/targets. This is not a full Ximera regression test. A local git ls-remote attempt failed because the container cannot resolve github.com; the real branch is accessed through the GitHub connector. Laptop tests are the next gate.

### Ownership decisions for this pass

- Retain xmShowPracticePaths in shared configuration: handout and export presets both set it. Moving it would require special conditional setters or duplicated preset logic without a real complexity reduction. Its consumer remains in xourse.
- Retain shared early presentation hooks for cover, inter-activity spacing, practice paths/titles, chapter/section titles and ToC. These are defined before automatic preamble/printstyle on purpose. MAC1140's fullTextPrintstyle.tex actually customizes xmShowPracticePaths and chapter/section pretitle/title/ToC hooks; its fullText.tex loads that style explicitly for the xourse. The official Ximera manual also overrides sectionstyle and calls chapterstyle in manual.sty. Searches of official author materials locate the documented role commands in collection files. Default-branch searches are not exhaustive of author branches or external consumers. Do not relocate a public hook after preamble loading or remove it from a shared standalone printstyle without an explicit architecture/compatibility decision.
- Keep chapter/section semantic processors and public role-selection commands where they are for this pass, rather than change title-dispatch/load-order behavior ahead of the separate explicit-book-structure experiment. The practice-state implementation was simplified without altering that architecture.
- Keep online problem-number and expandable-hint configuration central; HTML rendering already resides in adapters.
- Keep MathJax interception early in ximera.cls. The .xmjax hook captures author preamble definitions; ordinary late .4ht loading cannot be assumed to capture them. The apparently empty early HTML accordion definition is deliberately serialized by this hook, and the actual HTML accordion renderer already resides in ximera.4ht. Do not move or unify either until actual baked HTML comparison demonstrates equivalent serialization.
- No demonstrated need for new ximera.cfg or xourse.cfg changes.
- Legacy compiler policy remains open: modern luaxake does not explicitly pass xake, but xmlatex texHtml still does during an old non-HTML prepass. The active pdfexport compiler passes tikzexport. Both options remain accepted. Do not remove them or change compiler scripts further without deciding whether those modes are supported. The already-approved SkipActivityBodies removal changes legacy texHtml prepass inclusion and requires confirmation/retirement of that path.

### Next verification gate

Run on the laptop from the existing checkout:
    cd ~/sage-test/ximera-regression
    git pull --ff-only
    bash tests/regression/check-housekeeping-review.sh

Stop and inspect failures before continuing. Existing broader regression fixtures still contain old undocumented setters and removed frame switches; migrate only those intentionally obsolete expectations in a subsequent small test-only batch. Then run the relevant option matrix and baked HTML comparisons (including actual publishing/compiler entry points if available). Do not regenerate .dtx sources or restart the full manual review before deciding how to handle any failures.


## 11. Laptop focused regression and legacy compiler call-site audit — 2026-12-07

Jason ran tests/regression/check-housekeeping-review.sh on his laptop after fast-forwarding to 81b973e. All assertions completed successfully:
- PASS: ordered HTML activity/practice cards and roles without child body inclusion.
- PASS: link signatures, targets, and outcome rendering.
- Housekeeping fixture passed: /tmp/ximera-housekeeping.h5ZOlN8N.

The script uses set -euo pipefail and stops on compilation/assertion failures, so this also verifies the focused PDF author-inheritance, practice-renderer, collection-option, backend/diagnostic, and legacy prompt checks. This is a real Ximera regression run, not just the earlier synthetic timing experiment. It is not yet the full regression matrix or a Codespace publishing test.

Additional compiler trace:
- MAC1140's .devcontainer/docker-compose.yml specifies ghcr.io/ximeraproject/ximeralatex:v2.7.2-full. Inspected upstream source at the v2.7.2 tag, not only the development branch. xmScripts/xmlatex (~840–858) delegates ghaction to LUAXAKE; luaxake/luaxake directly defines pdflatex and make4ht compilers and defaults to pdf,html unless overridden. The HTML compiler does not invoke texHtml or pass the xake class option. README explicitly dates the replacement of Go xake by luaxake to May 2025.
- MAC1140 Serve Test/Production call serve-target.sh -> xmlatex ghaction; official ximeraNewProject and ximeraFirstSteps SERVE tasks also use ghaction. Direct serve/bake commands delegate to luaxake as well.
- Default-branch searches across XimeraProject/ximeraLatex, ximeraNewProject, ximeraFirstSteps, ximeraManuals, XronosUF/mac1140 and ximeraLatexDev for texHtml/texPdf found legacy command handlers and their comments, including an older manual xmlatex.test, but no active modern caller. Search is not exhaustive of other branches, historical deployments, external scripts or the installed container itself.
- Recommendation: treat texHtml and texPdf as legacy Go-xake entry points rather than prerequisites of modern Codespace publication. Decide explicitly whether to retire their behavior or retain compatibility entry points. The modern development pdfexport mode still actively passes tikzexport, so do not conflate removal of old xake behavior with removal of tikzexport. No compiler scripts or class definitions changed in this audit.
- Next: update obsolete regression fixtures carefully, then run wider PDF/HTML matrix and baked HTML checks before accepting all housekeeping changes. If desired, verify actual Codespace command paths via read-only inspection of the installed scripts, without serving or modifying production content.

## 12. Legacy retirement and broader test preparation — 2026-12-07

Following Jason's instruction to process the legacy-retirement recommendations in section 11:
- The modern Codespace publication trace and unsuccessful search for automatic callers are recorded in section 11. The configured v2.7.2-full release source, official project tasks and current branch all support the conclusion that texHtml/texPdf are old Go-xake callbacks rather than modern prerequisites.
- d95fec1: retired both callback implementations in xmScripts/xmlatex. A combined explicit error (exit 2) explains the supported replacement: xmlatex bake --compile pdf,html FILE, or --compile pdf for PDF only. Do not silently run the legacy prepass or its separate sed postprocessing. This is an intentional compatibility break for external scripts still explicitly calling the old callbacks; none were found in the reviewed sources.
- 451cecb: retired the xake class option's special PDF presentation behavior, keeping only an accepted warning-only option so old documents do not fail or pass an unknown option to article. Normal PDF options remain authoritative and HTML behavior follows ifonline and the adapter. 35f7d5b updates the focused test to verify that handout+xake hides PDF prompts but still exposes HTML prompts. This supersedes the previously passing legacy plain-prompt expectation.
- Retained tikzexport and the shared full-content export preset. Active development luaxake pdfexport explicitly requests it, and htmltask/all/servetask select pdfexport followed by htmlexport. Do not remove or rename it merely because the original externalizer is dead. Review its genuine PDF-export requirements separately if needed; modern standard Codespace ghaction does not require this special preset.
- Retain centralized ifonline and the diagnostic override as already tested. Prefer backend-specific rendering in .4ht where initialization permits it.

### Test-only follow-up

Updated focused choice/presentation fixtures to assert options using independent test markers instead of removed class booleans, and test direct scoped feature changes instead of removed setter wrappers. Updated remaining-book fixture and runner for xmShowXourseTOC, direct scoped controls, and printstyle overrides. Updated remaining-activity fixture and runner for the documented nooutcomes behavior, independent section numbering, no-printstyle and alternate hint modes; removed tests of the intentionally retired nesting-frame implementation while retaining checks for nested problem body visibility. The runner now copies its actual test preamble to the HTML workspace, so the alternate-hint test exercises the intended configuration. Retained the legacy diagnostic marker and other still-supported gates. Updated smoke author assertions for Book Owner inheritance and isolated the shared-preamble default case by omitting the explicit xourse author in that temporary copy. The original matrix input files are unchanged. Retired exactly two matrix cases that invoked deleted frame switches; 25 common cases remain. Baked comparison also checks for the relocated ToC conditional leaking into HTML. No general comparator allowance was added.

The test changes span c9806b9 through 1a6096b (including setup escaping corrections and documentation). Tests have been inspected at source level, but have NOT been run on the actual candidate. The previous laptop pass at 81b973e predates this batch. Run the focused gate documented in tests/regression/README.md, then capture the 25-case matrix and compare against a compatible pre-housekeeping baseline using only the common cases. Record every intentional/unexpected difference. The optional answer package tests and docstrip consistency are separate and must not be used to justify regenerating reviewed files now.

No further xourse title/preamble relocation is warranted in this pass without an explicit initialization architecture change; the shared early customization points and non-HTML export roles have actual consumers. MathJax and accordion early serialization remain intentionally retained. The remaining practical blockers are real compilation/semantic regression results, baked HTML comparison and the later .dtx synchronization. The manual class review stays paused until the current test gate is evaluated. No textbook or customization branch changes.

### First broader regression run

At 3f1da5d, the laptop housekeeping fixture passed all assertions (/tmp/ximera-housekeeping.yx4KdiVJ), including the revised retired-xake behavior. The default choice-mark PDF and HTML assertions also passed (/tmp/ximera-choice-marks.ZnKpC1LU). The handout choice-mark fixture failed before begin-document because the shell sed append operation dropped the initial backslash of the inserted test-only def command. This is a harness error, not an established class regression. Commits 1304e48 and 60528b4 replace both affected fixture-marker insertions with literal printf output in the choice and presentation runners. Resume from the choice-mark test; subsequent chained tests did not execute. No class or adapter changes in this correction.

### Second broader regression run

Laptop at 2bc9ae5: choice-mark default and handout PDF/HTML passed (/tmp/ximera-choice-marks.q1QrzNCs), presentation-switch default and combined presets PDF/HTML passed (/tmp/ximera-presentation-switches.c9WVAxeE), all four visibility PDF and both HTML cases passed (/tmp/ximera-visibility.jNS5OH4N). Response-switch default PDF passed but HTML failed with Missing HTML marker: OnlineIncorrectMarker (/tmp/ximera-response-switches.BdJEOLuE). Subsequent chained runners did not execute.

This is a real behavior regression in the housekeeping proposal that made both backends read xmShowOnlyCorrectWordChoice dynamically. Upstream and f4d92a638340 use the historical wordchoicegiven class option for HTML, while the latter uses the independent feature switch for PDF. A later direct PDF feature assignment must not suppress online distractors. The official manual describes wordchoicegiven in its printing guidance, but historical explicit class-option HTML behavior is retained for compatibility at this stage, not broadened to local PDF assignments.

28d8e75 restores an HTML snapshot of the option-selected feature meaning at class initialization (let alias), while PDF uses a dynamic def alias. This matches the already existing solution/instructor snapshot pattern without restoring a second newif or using a direct HCode check. bb9c528 extends the focused response runner to compile both default and explicit wordchoicegiven HTML, asserting both incorrect choices and interactive choice spans exist by default and are omitted only with the explicit historical option. The PDF expectations remain unchanged. Pending laptop rerun; if the explicit option HTML semantics are to change in the future, make that a separate deliberate author-interface decision. Resume at response-switches; no need to repeat the earlier passed runners yet, but run the full matrix after corrections.

### Focused regression gate passed

Laptop at 1b7bed0: both response-switch PDF and HTML configurations passed (/tmp/ximera-response-switches.7FoIwwJk), all six remaining-switch configurations passed (/tmp/ximera-remaining-switches.LBsDfhxM), both structural-role fixtures passed (/tmp/ximera-structural-roles.krpzgSvO), and default/styled PDF plus HTML/sidecar independence passed (/tmp/ximera-styling-hooks.K8ZUlXoi). Smoke runner completed all twelve PDF and twelve HTML documents plus shared-default author test, with author attribution, ordinary footnote numbering and HTML metadata/footnote assertions passing, exit status 0 (/tmp/ximera-smoke.ESTLBxpj).

Together with the earlier successful housekeeping, choice-mark, presentation-switch and block-visibility runs, all nine focused regression suites have passed across the current housekeeping batch. No new class or adapter changes in this checkpoint. Next capture the 25-case option matrix on the laptop and compare the common cases with a pre-housekeeping baseline from the same toolchain. The earlier 27-case reference includes two deliberately retired nesting-frame cases. Do not treat every comparison difference as acceptable: review changed PDF raster/text, HTML token streams, and sidecars. The baked HTML comparison, optional answer package tests, and later .dtx synchronization remain pending. Do not regenerate reviewed classes yet.

## 13. Manual review resumed — instructor-notes option proposal

Jason identified the confusing historical behavior of instructornotes and noinstructornotes: both request the same preset-relative inversion. He proposes instructornotes=show and instructornotes=hide, with bare instructornotes equivalent to show. Feasible with ordinary exact-name DeclareOption entries; no general key-value option parser is required.

Proposed implementation (not yet applied): retain one real feature switch xmShowInstructorNotes; replace xm@instructorToggleRequested with a deferred action initially equal to relax. The explicit show/hide options select the existing true/false setter, applied once after handout and full-content export presets, before the instructor-environment HTML snapshot is captured. No explicit option means follow the preset (ordinary PDF show, handout PDF hide, HTML/full-content export show). Explicit hide/show means the same thing in either backend. Consider retaining noinstructornotes as a spelling-compatible alias for hide, not its old toggle semantics. If conflicting explicit options are supplied, a deterministic hide-wins declaration order or a diagnostic should be documented; do not imply that ordinary ProcessOptions uses written option order.

This is an intentional author-interface behavior change, not a behavior-preserving simplification. Existing default+instructornotes changes from hide to show; handout+noinstructornotes changes from show to hide; HTML+instructornotes changes from hide to show. Audit documented author guidance and update relevant regression expectations explicitly, testing bare/show/hide, legacy alias if retained, default/handout/HTML, forwarding from xourse, and local PDF feature overrides. Leave generated implementation unchanged while accumulating the next manual-review batch unless Jason requests otherwise.

## 14. Consolidate Boolean declarations during source migration

Jason prefers all class-owned \newif declarations and their explicit default assignments to be easy to locate in one early toggle section, rather than interspersed with option handlers or later implementations. Source inspection confirms that the generated ximera.cls already has an early backend check and main feature list, followed by several additional state declarations before options; xm@exportRequested is currently declared within the options block. There is no dependency requiring its declaration there.

During the eventual approved .dtx synchronization, consolidate the surviving shared class-owned Boolean declarations in src/features.dtx, which both ximera.dtx and ximera.ins already extract before src/options.dtx. Organize backend detection, independent presentation/behavior features, and internal state/preset selection separately within that early section. Preserve an explicit default and short explanatory comment for each surviving switch. Move xm@exportRequested and review xmIgnoreHiddenIntroSpace, xm@trackHintDepth, xm@handoutRequested and firstinlinechoice for inclusion there; xm@instructorToggleRequested is a candidate for elimination under section 13, not a new permanent declaration. Keep actual runtime state changes and option preset assignments at their appropriate use sites. Preserve early HCode detection and initialization/snapshot ordering.

Collection-specific switches (xmShowXourseTOC and xmBreakAfterActivity) should remain together near the start of xourse before its own option processing; optional answer-package-specific state should stay with that package, likewise for genuinely adapter-private state with its own load-order needs. Do not move unrelated dependency-owned switches into the core class merely to centralize them. During source sync audit active \newif declarations across the generated files and source modules, retain only the approved ones, and verify both docstrip extraction paths. Do not regenerate or modify the current class solely for this organization change during manual review.

## 15. Clarify export preset name and PDF download use case

Jason suspects xm@exportRequested is connected to student-facing PDF downloads of the current online activity, as available at KU Leuven, and requests a more descriptive conditional name after verifying the use case.

Verified source trace:
- ximera.cls sets xm@exportRequested for explicit tikzexport or detected HTML; it applies the shared full-content preset and selects HTML-style chapter/section role definitions. It does not perform TikZ externalization or identify PDF output exclusively.
- luaxake/luaxake defines ordinary pdf -> ximera-downloads/with-answers, handout.pdf -> ximera-downloads/handouts, and experimental pdfexport (passes tikzexport) -> ximera-downloads/pdfexport. htmlexport uses make4ht. luaxake/luaxake-bake.lua post_process_pdf copies files into the selected download directory, preserving the source-relative path and basename. luaxake/luaxake-frost.lua force-adds ximera-downloads for publication.
- xmScripts/xmlatex htmltask and servetask invoke pdfexport then htmlexport. The all workflow also invokes both but explicitly deletes ximera-downloads/pdfexport before frost/serve; thus pdfexport can be an intermediate compilation rather than a student download.
- KU Leuven's live course documentation confirms individual-page and whole-course PDF downloads: https://set.kuleuven.be/voorkennis/blik-op-wiskunde/handboek/inleidingXimera . The download menu on https://set.kuleuven.be/voorkennis/blik-op-chemie/RemedChemie/cursus/RemedChemie/voorwoord links to https://set.kuleuven.be/voorkennis/blik-op-chemie/ximera-downloads/handout_pdf/RemedChemie/voorwoord.pdf (without answers), not pdfexport. Ordinary PDF/handout downloads therefore do not establish a dependency on this special preset. No verified link from the student-facing button specifically to pdfexport, nor verified UF server behavior. The exact special-mode motivation remains to be confirmed with the compiler author/server implementation.

Rename the internal conditional during the next review batch to describe its actual shared purpose, tentatively ifxm@useFullContentPreset (or a more specific name once the special PDF mode is understood). Do not name the shared flag as though it exclusively means a PDF download: HTML sets it too. If further evidence confirms a distinct downloadable-activity PDF preset, consider using a specifically named compiler option for that mode and sharing the common feature assignments with HTML without conflating backend identity and download generation. Retain the legacy tikzexport option as a compatibility spelling until the compiler invocation migration is coordinated. Do not delete the mode or change PDF/HTML output behavior based on the download hypothesis alone. During source migration consolidate the surviving Boolean with the other early switches per section 14. No implementation changes in this investigation.

### Naming refinement

Jason suggests that xmlatex all may be intended to exercise the publication pipeline as an author-content compilation test; generating and discarding special PDFs is consistent with that hypothesis but does not establish it. Avoid "Content" (normally authored material) and "Features" (too broad) in the flag name. Preferred tentative rename: ifxm@useOnlinePresentationPreset, describing application of the online-oriented presentation preset in either backend. Keep it distinct from strict ifonline. The special PDF-mode purpose remains unverified; retain actual behavior and option compatibility.

## 16. Separate shared hyperref loading from PDF-specific configuration

Jason observed that the two backend branches both load hyperref; only PDF supplies extra settings and the PDF-string warning workaround. Proposed replacement (not yet applied):

    \RequirePackage{hyperref}
    \ifonline\else
      \hypersetup{colorlinks=true,allcolors=blue!30!black}
      \pdfstringdefDisableCommands{\def\hskip{}}
    \fi

The current hyperref manual (https://tug.ctan.org/macros/latex/contrib/hyperref/doc/hyperref-doc.html, section 5) explicitly lists pdfpagelabels as load-time-only and documents its default as true. Do not move pdfpagelabels into hypersetup. Verify that dropping the redundant explicit option preserves behavior in supported toolchains and in the presence of global options/configuration files; if explicit enforcement remains necessary, use strict PDF-only PassOptionsToPackage{pdfpagelabels}{hyperref} immediately before the single unconditional load. Preserve colors, page labels, bookmark/PDF-string behavior, load location, HTML driver behavior and author override timing. Use strict backend selection, not a diagnostic content override. Apply and test in next manual-review batch; eventually sync src/hyperref.dtx. No generated class changes in this turn.

## 17. Metadata commands misusing comment package

Jason agrees these definitions warrant review:

    \newcommand{\license}{\excludecomment}
    \newcommand{\acknowledgement}{\excludecomment}
    \renewcommand{\tag}{\excludecomment}

comment's excludecomment defines an excluded environment named by its argument, rather than consuming a metadata argument harmlessly. The official ximeraFirstSteps xmPreamble.tex and aFirstFolder/aFirstActivity.tex actually use license{CC: 0} as metadata, consistent with Jason's hypothesis that these commands were intended to produce no output while allowing independent metadata extraction. No such consumer has yet been established. Audit compiler metadata parsing, adapters, documented usage and course sources for all three commands (including possible historical tag metadata use). If license/acknowledgement are merely metadata placeholders, use explicit one-argument no-op definitions or actual metadata storage as required by consumers. Do not overwrite amsmath's standard tag command; restore it if no indispensable incompatible Ximera usage is found, otherwise resolve the interface conflict explicitly. Check whether the comment package has any remaining class, adapter or documented author use before dropping it. Test ordinary equation tags, metadata declarations and HTML publication. No changes yet.

## 18. Inline mathematics style and forced limit style

Current generated class has xmInlineMathStyle and xmLimitStyle hooks defaulting to displaystyle, with strict backend branches hardcoding displaystyle in HTML and using the hooks dynamically in PDF. src/macros.dtx still contains the corresponding pre-centralization HCode versions. Upstream explicitly describes forcing display-style inline math and then separately forcing display-style limits; the hooks were introduced for PDF presentation customization, not as additional semantic functionality. MAC1140's current fullTextPrintstyle.tex and the styling regression fixture do not override either hook. Default-branch searches for these newer hook names found no results; that is not exhaustive of external printstyles or branches.

Distinguish display style from actual displayed equation layout. everymath inserts a style at the start of inline math; it does not establish display style in every nested math subformula. The global lim redefinition inserts a math-style declaration at the operator, potentially affecting subsequent mathematics within its current group, overriding author-selected text/script style and enlarging limits inside fractions/subscripts. It is not merely a limit-placement adjustment. Investigate whether the lim override is needed at all once ordinary inline math starts in displaystyle. Prefer native amsmath behavior, with explicit scoped style or limits commands where genuinely needed, over redefining a standard operator. Review the necessity of the two backend branches in light of PDF-only printstyle loading, while preserving isolation from shared author-preamble customizations and actual TeX4ht/MathJax serialization. Do not assume TeX everymath changes automatically govern browser MathJax style. Check actual HTML and sidecars. Decide whether to retain the independent printstyle hooks and test inline fractions, sums/limits, explicit textstyle, nested fractions/subscripts, displayed equations, PDF style customization and HTML rendering before changing. No implementation changes yet.

### Approved math-style direction

Jason approves reducing the inline math styling to the xmInlineMathStyle hook and everymath, and removing the global lim redefinition, prelim alias and separate xmLimitStyle hook. Treat the removal of forced display style within nested or explicitly text-style mathematics as intentional restoration of native LaTeX behavior. Verify backend isolation and HTML serialization as above; if the single-hook implementation needs a backend guard for a demonstrated reason, document it rather than introduce redundant settings.

## 19. Remove hardcoded page geometry and paragraph presentation from core class

Jason found the following six global assignments in ximera.cls:

    \setlength{\parindent}{0pt}
    \setlength{\parskip}{5pt}
    \oddsidemargin 62pt
    \evensidemargin 62pt
    \textwidth 345pt
    \headheight 14pt

Prefer article's inherited defaults rather than imposing Ximera-specific print layout in the core class. Remove these assignments unless a concrete functional dependency is demonstrated. Existing layout can be reproduced in an optional printstyle if desired; do not silently introduce a mandatory default printstyle or move the same hardcoded assignments into another always-loaded core module. The source scan finds no other direct use of these six lengths in the current class/xourse/HTML adapter except local parskip reset within suppress (unrelated, retain). The main page style uses titlesec/pagestyles custom running title and page number, so check headheight against actual header requirements before removing its override; retain a narrowly justified functional minimum only if necessary. Verify page layout in ordinary article sizes/options, xourse, custom printstyles and HTML/TikZ image conversion; HTML compilation currently also receives these global assignments, so check for effects on TeX4ht layout-sensitive output. Changes to stock PDF dimensions/paragraph appearance and pagination are intentional if approved, not regressions to mask globally. Do not alter independent local environment spacing or running-header logic in this task. During eventual dtx synchronization remove corresponding source assignments. No implementation changes yet.

## 20. Simplify onlyHtml/onlineOnly environment begin helper (B12)

Jason approves the B12 simplification. Replace xm@htmlOnlyVisibleBegin, xm@htmlOnlyHiddenBegin and the temporary xm@htmlOnlyBegin alias with one shared begin helper, using branch selection that closes the conditional before opening the group or box:

    \newcommand{\xm@htmlOnlyEnvBegin}{%
      \ifxmShowHtmlOnlyInPdf
        \expandafter\@firstoftwo
      \else
        \expandafter\@secondoftwo
      \fi
      {\bgroup\xmHtmlOnlyBodyFormat}%
      {\setbox0\vbox\bgroup}%
    }

Retain both onlyHtml and onlineOnly environment definitions with this shared begin helper and \egroup as their end. Preserve strict backend detection, diagnostic toggle (including local overrides), formatting hook, existing legacy gate pending any separate policy decision, and the hidden box's execution/side effects. This is a simplification only, not a visibility or body-processing behavior change. Test ordinary PDF hiding, diagnostic PDF visibility, grouping/nesting and HTML behavior; eventually synchronize src/only.dtx. No implementation changes yet.

## 21. Document cross-file HTML adapter dependencies

Jason approves the relocation of outcome HTML formatting and requests explicit source comments wherever the core class refers to a macro defined in an adapter rather than in the class. In particular, next to the early outcomeBlock declaration in ximera.cls, identify ximera.4ht as the location of xm@outcomeHtmlBegin and the HTML replacements for xm@outcomeBegin/xm@outcomeEnd. Explain briefly that the early public customization point exists before the author preamble, while the adapter implementation is installed before ordinary rendering. During the next review batch audit active cross-file references throughout ximera.cls, not just outcomes, and add concise comments giving the exact defining file (ximera.4ht, ximera.cfg, etc., as appropriate). Also identify empty/default hooks deliberately replaced by an adapter when useful for following the implementation. Do not add speculative references, redundant comments for standard package commands, or duplicate the renderer in the class. Preserve these comments in the eventual .dtx source migration.

## 22. Manual edits checkpoint and approved counter consolidation (B10/B19)

Compared the full ximera.cls at the previous verified checkpoint b6f223480fb76ef0b888b78281de84c2c594fe8f against Jason's pushed head 029ab087073647a3ec075d21b062409176a28316. GitHub reports 29 additions and 64 deletions across the class; all changes are comments/formatting, not active semantic changes. The latest push alone (relative to 14db62ec8576b603b16ba5c793c14fb9ba9675d9) indents onlyPdf/onlyHtml/onlineOnly definitions and pdfOnly/htmlOnly declarations. Preserve the following review decisions and editorial cleanup during synchronization:

- B10 explicitly approved in the class comment: consolidate Make@Counter and MakeCounter, whose bodies are identical. Keep the public MakeCounter name; create the counter only when undefined and reset it to zero in either case. Change the sole active class Make@Counter call (problem@Depth, B19) to MakeCounter. Audit other sources/adapters for external use before dropping the internal name; retain an alias only if a concrete compatibility reason is identified. Verify creation, reset, and nested problem counter behavior; sync src/makeCounter.dtx and the corresponding problem source at final migration.
- Jason removed the commented-out obsolete TikZ externalization block (B09) and the commented frame-specific tcolorbox imports. These are accepted removals, not code to restore from older .dtx modules. Preserve live tikzexport preset and current PGF/TeX4ht driver functionality; keep the retired renderer and frame-specific package load out of generation.
- Preserve new Options and Load Packages section headings, revised newpage description, and consistent conditional indentation for prompt, onlyPdf/onlyHtml/onlineOnly, and pdfOnly/htmlOnly. The nooutcomes historical review comment was removed after the intended modern PDF behavior was confirmed; retain its concise current option comment and implementation.
- No need to separately implement cosmetic changes already present in the generated class; carry them into the source migration. No compilation run or active class edits in this notes-only pass. The approved B10/B19 change remains queued for the next implementation batch.

## 23. Second review batch implementation checkpoint (sections 13–22)

Applied directly to generated ximera.cls, deliberately without docstrip/source synchronization, on work/feature-and-styling-refactor after cb550aea. Preserve Jason's manual edits, the corrected banner.dtx, the existing optional answer package separation, and the decision to defer the full option matrix and baked comparison until the end.

- Section 13: 9bf1e9f replaces instructor inversion with a deferred existing setter applied after the presets. Bare instructornotes and instructornotes=show show; instructornotes=hide and legacy noinstructornotes hide; unspecified follows preset. Hide wins conflicting requests by declaration order. Old toggle and both inversion checks removed. Historical B06 comment marked superseded in 8c483b3. The upstream author manual furtherInfo/printing.tex currently describes both spellings as toggles; update that guidance when upstreaming, and update src/options.dtx documentation in final sync. Do not edit upstream manual repo during this branch pass.
- Sections 14–16: a3b56ea centralizes all active core newif declarations with explicit defaults in the early switch section, renames the internal flag to ifxm@useOnlinePresentationPreset, and retains actual tikzexport option/behavior. xourse and answer-package-owned state remain local. Hyperref now has one unconditional load, with PDF-only hypersetup for colors and existing PDF-string workaround. Deliberately retained explicit pdfpagelabels via PDF-only PassOptionsToPackage before load, rather than relying on the package default. No claim that special pdfexport is necessarily the student download pipeline.
- Section 17: src/metadata.dtx explicitly describes license, acknowledgement and tag as currently ignored parseable preamble metadata (license SPDX expression, acknowledgement credit, tag free-form taxonomy). Inspected current luaxake compiler/bake, core adapters and selected indexed author repositories; no consumer found for these three fields in those sources. Search is default-branch/index limited, not exhaustive of external parsers or repositories. afec3b2 makes license and acknowledgement actual one-argument no-ops. Tag is left pending: the source documents a metadata interface, so do not silently remove it or continue globally commandeering the amsmath operator without a decision. Recommended new namespaced metadata command (e.g. ximeraTag), standard amsmath tag intact, and migrate existing authored preamble uses if any; alternatively consider a carefully scoped legacy preamble-only bridge, with tests. Retain comment package until that decision and author-environment compatibility audit; removal would affect authors relying on the class's implicit comment package load. No verified evidence of actual existing taxonomy consumers.
- Sections 18–20 and 22 B10/B19: afec3b2 reduces math style to xmInlineMathStyle/everymath, restores native lim (no prelim or xmLimitStyle), removes all six page-layout assignments, simplifies HTML-only environment branch selection, and consolidates the counter helpers into MakeCounter with one reset and the sole internal call converted. Inspected indexed upstream references and active generated adapters; no external Make@Counter dependency established. Do not reintroduce the private name solely for speculative compatibility. The page header and actual PDF/HTML layout still require runtime verification. These intentional PDF appearance changes need individually reviewed comparison differences, not a relaxed comparator.
- Section 21: afec3b2 names ximera.4ht next to outcome begin hook. Compared active core macro references against definitions in ximera.4ht and ximera.cfg, filtering comments and standard syntax; xm@outcomeHtmlBegin is the only clearly adapter-defined custom macro directly invoked from the core without a core definition. This is a static scan, not an expansion-level proof. a7a42fe also clarifies cfg outcome replacement, .4ht alt-text and expandable renderers, xourse.4ht card role consumption and existing preset comments. Existing link and accordion comments identify the renderer/early serialization; retain those explanations.
- Section 22: preserve manual headings/indentation and deletions; no generated-source regeneration. The original disabled frame/TikZ code remains excluded. Final migration must preserve corrected banner.dtx rather than copy its old generated form back.

Focused tests prepared but NOT run in this connector session:
- 9c3b47d expands check-block-visibility.sh to ten PDF cases and nine HTML cases, including show/hide, bare/legacy spelling, preset interactions, conflict precedence, and positive/negative HTML visibility assertions.
- 7bcb1d6 extends check-housekeeping-review.sh to exercise xourse forwarding of instructornotes=hide and PDF HTML-only hidden-body side effects, local toggle restoration, and positive/negative text markers.
- 8e9d055 adds check-review-presentation.sh to compare all six preamble layout lengths with article, detect header-height warnings, verify counter creation/reset and harmless metadata, test inline display style, a local style-hook override and native explicit text-style limit placement, plus an HTML compile with metadata/body/link markers. This does not establish browser MathJax appearance, PDF page-label equivalence or all layout-sensitive TikZ/HTML output; those need review of actual outputs and later matrix/baked checks.

Laptop next step (after git pull on the regression checkout and setting the normal TEXINPUTS if needed):

    bash tests/regression/check-block-visibility.sh &&
    bash tests/regression/check-housekeeping-review.sh &&
    bash tests/regression/check-review-presentation.sh

Use the emitted temporary output paths/logs to investigate failures. Do not run the full matrix or generated-file consistency check yet. No TeX compilation results have been claimed for this batch; prior focused suite results apply to the previous checkpoint only.

### Metadata decision resolved

Jason approves replacing the historical taxonomy metadata command with \xmTag (not \ximeraTag), with no legacy metadata alias for \tag. Authors using the old metadata spelling should migrate their preamble declarations; standard amsmath equation tags must remain untouched. Commit aa725f1 implements the one-argument no-op xmTag and removes the global tag redefinition in the generated class. Commit b430d60 extends check-review-presentation.sh to verify harmless xmTag metadata and compile a native custom equation tag in both backends, checking its HTML marker. Carry this into src/metadata.dtx and author documentation at final synchronization. Keep the comment package for now pending the separate author-environment compatibility audit: the metadata definitions no longer require it, but removing an implicitly available author package is a distinct decision. The same three laptop test commands above apply; no compilation results yet.

### Laptop results — second review batch

Jason's laptop output confirms checkout 099eb62cb06d39e531a19bb67005b4efb8b9e1ce and successful completion of all three targeted runners:
- check-block-visibility.sh: /tmp/ximera-visibility.wxEWgJud — all ten PDF cases and nine HTML cases PASS, including explicit show/hide, handout, legacy hide and conflict precedence.
- check-housekeeping-review.sh: /tmp/ximera-housekeeping.YJfgosk1 — PASS, including HTML-only environment visibility/local scope/hidden side effects, xourse option forwarding and activity cards, links and outcomes.
- check-review-presentation.sh: /tmp/ximera-review-presentation.O7Nf6rmj — PASS, including its inherited layout, header warning, metadata, counter and math-style assertions and HTML compile.

These results cover 099eb62, not the subsequent xmTag implementation aa725f1 and equation-tag fixture b430d60. Pull the current branch and rerun only check-review-presentation.sh to verify those final changes; the other two runners and their exercised implementation are unchanged apart from the metadata declaration. Full matrix/baked and docstrip checks remain deferred.

### Second batch verification complete

Jason's laptop successfully pulled 62bc27ba5c233356006d95bc503dd17c1a93abcc and reran check-review-presentation.sh: PASS (/tmp/ximera-review-presentation.xvyvj7rZ). This includes the new xmTag metadata declaration and native equation-tag compilation and HTML marker check. Together with the three successful runners at 099eb62, all targeted tests for this second review batch have passed. Resume manual review of ximera.cls near the outcomes block, accounting for changed line numbers. No further laptop runs required at this checkpoint. Retain the comment package pending its separate compatibility audit. Full option matrix, baked HTML comparisons, and final .dtx synchronization/generated-file consistency remain deferred until the end of manual review.

### Intermediate full matrix compilation checkpoint

At Jason's request during a break in manual review, the laptop ran the complete current option matrix at 864c275458f568f60aeb780e3cbb18731eff1c66 using env -u XM_MATRIX_CASES bash tests/regression/run-option-matrix.sh /tmp/ximera-matrix-housekeeping-batch2. All 25 cases reported PDF PASS / HTML PASS (50 successful case/backend results, zero reported failures). Manifest: /tmp/ximera-matrix-housekeeping-batch2/manifest.tsv. Preserve this output directory as an intermediate reference for subsequent housekeeping changes. This verifies compilation success, not equivalence to pre-housekeeping output; deliberate geometry, instructor visibility and other changes still need reviewed comparisons. Full baseline comparisons, baked HTML checks, optional answer-package integration and final .dtx synchronization/generated-file consistency remain outstanding. No further tests required before resuming manual review.

## 24. Unify hierarchical problem-number reading (B16–B18)

Jason will manually replace the Iteration@probCnt declaration and the loop-based xm@readProblemNumber with the approved expandable recursive reader (xm@readProblemNumberAtDepth). Retain MakeCounter{problem} and MakeCounter{problem@Depth}. At the next processing batch inspect his actual pushed implementation before reconciling the other consumers; do not overwrite his edits. Verify the recursive macro expands to digits and dots only (including in edef and TeX4ht HCode), with no assignments, stray spaces, or counter advances. In particular check TeX number scanning/conditional termination and recursion at arbitrary depth rather than assuming the proposed snippet is already tested.

- PDF and HTML already share the same depth-specific counters and enter/advance/leave operations. The duplication is in reading the hierarchical identifier, not in reset policy. Replace the HTML adapter's hardcoded five-level traversal with the shared reader, preserving the numbered attribute's leading space when enabled, empty value when disabled, existing markup, translation, independent identification counter, and reference behavior. Remove the mirrored noNumberedProblems Boolean if no other consumer requires it.
- In ximera-answers.sty replace the separate answerDepthIndex traversal with edef of the shared reader and remove the now-unused scratch count. Retain answerProblemSerial and per-problem answer ordinals; these are independent identities, not redundant display counters. Check that legacy problemNumber overrides do not cause extra advances or attempt to read uninitialized depth counters. Preserve collection scope and location tracking.
- Preserve numbering reset policies. Independent online activities start fresh in separate compilations; xourse.4ht emits links, not included problem bodies. PDF xourse includes activity bodies in a single compilation with global counter changes. MAC1140 fullTextPrintstyle.tex explicitly resets depthICount at xm@processChapterTitle, not every activity. Core title processors reset the unrelated ordinary problem counter. Keep that ordinary counter: ximera.4ht uses refstepcounter{problem} for theorem-like environments, word choices, select-all and free responses. Do not conflate it or HTML identification with visible hierarchical numbering.
- Jason prefers removing trivial one-command wrappers xm@stepProblemNumber and xm@enterProblemDepth, replacing their calls directly in class and adapter. Preserve existing rendering glue explicitly where needed. Keep useful multistep shared ensure/leave helpers; consider B17 redundant zero initialization and B18 direct child-counter lookup independently, retaining existence and positive-value guards unless proven unnecessary. Avoid broad rewrites of working counter management merely for consolidation.
- Separate server issue: XimeraProject/server at 7c820599dceb90656aaf5c18b16849fa828f7d8e public/stylesheets/theorems.scss renders the TeX-supplied number via attr(numbered), but public/javascripts/references.js assigns flat numbers while processing labels and overwrites numbered; main.js invokes texLabel on a.ximera-label. This can conflict with hierarchical numbering, but current UF deployed behavior has not been verified. Do not change server code in this class review or infer deployed behavior from source alone.
- Test PDF labels, actual HTML numbered attributes (enabled/disabled), mixed problem/exercise/question/exploration types, nested siblings and depths beyond five, chapter resets and activity inclusion, legacy overrides, and optional appendix records matching visible PDF numbers. Check whitespace and unchanged interactive IDs/reference contracts against the intermediate matrix baseline. Sync corresponding src/problem.dtx at final migration. No implementation changes made by assistant in this notes-only update.

## 25. Investigate and potentially retire \spaceatend (B20)

Deferred until a later processing batch. Jason recalls that the original intent was to reserve student working space after a problem statement in PDF and to space problems online. The current review found no reader in the generated class, HTML adapters or indexed author examples; the assignment is commented out in the manual-review class, but the optional problem argument remains accepted. Treat that finding as preliminary, not proof of external non-use.

- Audit definitions, assignments, expansions and readers of \spaceatend throughout core/generated sources, .dtx sources, adapters, printstyles, server/component rendering and representative author repositories (including indirect references or redefinitions). Also audit actual uses of the optional problem argument (historical default 2in), separately from references to the macro itself.
- If any consumer exists, trace what it really does in PDF and HTML. Check actual rendered spacing, mode/preset interactions, scoping and nesting, and whether CSS overrides, duplicates or otherwise makes the old online spacing ineffective. Distinguish deliberate student writing space from ordinary inter-problem layout.
- Prefer CSS for online presentation. For PDF, consider a printstyle-controlled default or a meaningful spacing/styling hook, with a per-problem optional argument if authors need explicit working space. Do not blindly restore the old flat spacing value or move dead code to a different file.
- If the macro is unused or its behavior is redundant, remove it entirely after verification; if useful behavior remains, first design and test the replacement. Preserve accepted legacy problem syntax unless a separately justified compatibility decision is made. Check for required author migrations and synchronize the relevant .dtx sources only at the appropriate final migration stage.
- Test representative PDF and HTML output (including nested problems, omitted and explicit spacing arguments, handout/printstyle variants and actual CSS rendering), and compare against the appropriate regression baseline. Record actual findings before proposing implementation.

No implementation changes authorized by this note; continue manual review.

## 26. Simplify problem and theorem-like presentation hooks

Jason specifies four logical styling points for problems, exercises, questions and explorations, and the same four plus an optional title styling point for theorem-like environments (including definitions). Refactor the current presentation API around these points; purge surplus public style hooks rather than add another layer of wrappers. Proposed names below are illustrative pending implementation review; prefer explicit, consistent names describing what is styled.

Problem-like environments:
1. \xmBeforeProblemStyle — before any visible problem heading or body, for spacing, dividers, page breaks, etc.
2. \xmProblemNumberStyle (or Format) — control the visible number's representation (including decimal versus Roman components), color, size, font and typeface. Provide a documented read-only current-number interface, including access to numeric components or a formatter applied to each component; a dotted string alone cannot be passed to Roman. Keep counter advancement and identity independent from formatting. Account for the environment's translated label (Problem, Exercise, etc.) within the heading presentation without creating surplus hooks.
3. \xmProblemBodyStyle — style actual body content (fonts, colors, background, etc.). Design this as a body styling region, not merely a font declaration: backgrounds/boxes need balanced opening and closing and should support nested and multipage content without collecting/replaying the body or losing interactive/answer semantics.
4. \xmAfterProblemStyle — after the body and its layout region have closed, for closing bars, student working space, spacing, etc. Coordinate with section 25 spacing audit and existing page-break policy; do not restore arbitrary working-space defaults.

Theorem-like environments: corresponding \xmBeforeTheoremStyle, \xmTheoremNumberStyle, \xmTheoremTitleStyle, \xmTheoremBodyStyle, \xmAfterTheoremStyle. The title hook styles the optional theorem note/name (including default parentheses, punctuation and omission when absent) between numbered heading and body. Preserve environment-specific roles/translations, ordinary theorem counters and references, starred/unnumbered environments, and amsthm semantics. Exact signatures, default formats and placement to be worked out in processing, not fixed by this note.

Current problem hooks in ximera.cls are xmProblemLabelFormat, xmProblemNumberFormat, xmProblemHeadingStyle, xmProblemBodyFormat, xmProblemListBegin/End. Current theorem hooks are xmTheoremBodyStyle, xmTheoremHeadingStyle, xmTheoremNoteStyle, xmTheoremHeadingPunctuation, xmTheoremHeadingGap, xmTheoremBeforeSkip, xmTheoremAfterSkip, xmTheoremHeadingFormat, wired through amsthm. Inventory consumers including course printstyles and regression fixtures before consolidating; migrate known uses rather than preserve unnecessary parallel hook APIs. Consider direct trivlist calls or another suitable internal renderer; do not require the styling author to supply a list that works with hardcoded item. Distinguish logical style points from any internal paired begin/end mechanics necessary for scoped body rendering. Retain existing default appearance/spacing unless a deliberate change is approved. Preserve HTML adapter markup, IDs, CSS presentation, counter lifecycle, labels/references and answer collection; PDF styling must not leak into HTML. Test custom before/after, Roman hierarchical components, body scope/background, titled/untitled theorem and definition, nesting, multipage output and legacy numbering compatibility. Coordinate with section 24 shared numeric reader and later docstrip synchronization. Notes only; no implementation changes yet.

### Body-hook clarification

Jason explicitly wants paired public body styling hooks, not a single body-style command or a body-capturing wrapper. Use provisional names \xmProblemBodyBegin and \xmProblemBodyEnd, and \xmTheoremBodyBegin and \xmTheoremBodyEnd, replacing the proposed BodyStyle hooks above. Invoke the begin hook after heading/title presentation, immediately before authored body content; invoke the end hook immediately after body content, before the outer layout closes and before the After hook. Before/After remain separate outer styling points (e.g. a page break or divider outside the problem). This gives five actual hooks for problems and six for theorem-like environments, with body styling spanning two endpoints. Inject these at the existing environment begin/end processing boundaries as appropriate, without capturing/replaying body content. Ensure balanced grouping, safe nesting, default font behavior, multipage support where the chosen style permits, and PDF/HTML isolation. No implementation changes yet.

Naming decision: Jason prefers the explicit outer hook names \xmBeforeProblemStyle, \xmAfterProblemStyle, \xmBeforeTheoremStyle, and \xmAfterTheoremStyle as recorded above. Other provisional hook names and the paired body endpoints remain unchanged.

## 27. Audit hintLevel and hint-depth tracking without redesigning hints (B23)

Jason's intended online hint experience: progressively reveal hints for a problem, one at a time, using successive Show hint buttons or a single button with progress such as Show hint 2/x (depending on server/CSS version). The reveal delay (roughly 6–10 seconds, exact value to verify) is intended to discourage immediate hint use. Ideally each reveal restarts that problem's delay before the next hint becomes available; Jason reports that this does not currently happen. Authoring is also counterintuitive: consecutive sibling hint environments currently produce the progressive sequence, whereas nesting hint environments as one nests problem environments can produce incorrect counts or unexpected display. Jason would prefer a future design supporting natural nested authoring. These are reported behavior and desired semantics, not verified findings about the current server implementation.

For the present housekeeping pass only:
- Trace hintLevel and xm@trackHintDepth from declaration/initialization and class-load selection to all increments, decrements, reads, expansions, author overrides and generated output. Inspect the generated class, src hint-related .dtx modules, ximera.4ht/ximera.cfg, old and new server/component CSS/JavaScript and representative authored content and regression fixtures. Distinguish actual data dependencies from merely similar variable names in client code. The current B23 finding (no core reader) is preliminary; do not assume hintLevel drives sequential reveal merely because its name suggests hierarchy.
- Determine whether the counter is exported as markup, consumed in TeX rendering, used by author extensions, or genuinely unused. Check the class-load versus local visibility behavior and whether tracking has side effects on nested hints or problem numbering. Preserve working hint visibility, interactive markup, IDs, grading and existing reveal semantics during cleanup. If no meaningful consumer is found, consider removing dead counter/tracking code; otherwise retain or minimally simplify it with evidence and tests.
- Record how existing sibling and nested hints are represented and how the client discovers, counts, orders and reveals them, including any delay state and per-problem scope that can be established from source. Distinguish repository findings from actual deployed server behavior.
- Future separate task (not authorized for this housekeeping pass): redesign hint authoring/reveal hierarchy to support natural nested hint environments, determine migration/compatibility for consecutive hints, and implement a per-problem delay that restarts after each reveal. Do not redesign the hint environment, change timers, or alter server/CSS behavior now.

Notes only; no implementation changes or new runtime verification.

### Extend the presentation-hook model to text-displaying environments

Jason extends section 26's styling model to all environments that visibly render textual content. Inventory each environment and its existing presentation hooks; use a consistent minimal set of outer before/after hooks and paired body begin/end hooks wherever applicable. Include number and title styling hooks only where the environment has the corresponding semantic component (numbering and optional or required title, respectively). Do not invent numbering or titles for unnumbered/untitled environments merely for symmetry. Preserve visibility policy, grouping, nesting, default appearance, and backend-specific behavior; avoid hooks for purely structural or invisible environments unless a concrete presentation need is established.

In particular, hints should have the same five logical styling endpoints as problems: \xmBeforeHintStyle, \xmHintNumberStyle, \xmHintBodyBegin, \xmHintBodyEnd, and \xmAfterHintStyle (provisional names following section 26). No title hook for hints. Audit the existing hint numbering/label semantics and section 27's hintLevel findings before defining the number hook's interface; do not create a competing numbering algorithm or redesign hint hierarchy, disclosure, or timing as part of this styling work. Keep online rendering/markup and CSS contracts intact. Consolidate existing auxiliary-block styling hooks rather than layering redundant APIs on top of them; migrate actual printstyle consumers and test visible/hidden, nested, and multipage cases. Notes only, implementation deferred to the next appropriate review batch.

