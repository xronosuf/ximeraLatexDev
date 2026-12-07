# Notes from manual housekeeping review

Review branch: work/feature-and-styling-refactor
Started: 2026-12-07
Reference checkpoint: a46e159950bead57ede2169171ff03379cafcd72

This is a working list of observations, requirements, questions, and possible follow-up changes from the manual review of the generated classes. It is NOT an approved implementation plan. The relocation candidates below come from a cursory inspection of the active class and adapter files; neither the necessity of relocation nor the suggested destination has been established. Verify dependencies, documented author usage, initialization and option order, compiler paths, external consumers, and regression behavior before making changes. Line numbers refer to the review version of ximera.cls at the checkpoint above and will drift.

Continue editing the generated review files deliberately; do not regenerate from .dtx until the manual review is complete. Do not modify xronos/custom or the textbook repositories during this pass. Record approved decisions separately from hypotheses. The optional answer collector is a separate review.

## 1. Author inheritance and attribution — explicit desired behavior

An `\author{...}` declaration may be made in either a standalone ximera activity or a xourse document. A xourse-level author declaration should establish the default author for all its included activities. An activity containing its own author declaration should override that default locally, for that activity only. Activities before and after the override that do not declare their own authors must still inherit the xourse author. The cover's author must remain the xourse author.

Example: xourse author Alice, activity A has no author, activity B declares Bob, activity C has no author, activity D declares Carol, activity E has no author. Expected effective authors: Alice, Bob, Alice, Carol, Alice; cover: Alice. Standalone activities should continue to use their own declared author.

Current implementation (ximera.cls ~983–1009 and 1920, xourse.cls skip@preamble and xm@inputActivityFile):
- Global author setter writes @author; xm@setLocalAuthor uses a local definition instead.
- xm@beginActivityAuthor restores xm@defaultAuthor and temporarily uses the local author setter; inclusion is grouped.
- xm@defaultAuthor is captured during class loading, including a final snapshot after automatic preamble/printstyle loading, but ordinarily before the actual xourse document preamble's author declaration. This suggests the desired inheritance may be broken for a xourse-level author declared after documentclass. Confirm by compilation; do not assume this is a verified runtime failure.
- Investigate moving the collection-specific default capture and local-author setup (xm@defaultAuthor, xm@setLocalAuthor, xm@beginActivityAuthor) to xourse.cls, or restructuring them more simply. Keep ordinary author declarations and shared attribution formatting/printing available in ximera.cls. Capture the effective default at an appropriate point after the xourse's author declaration; preserve automatic preamble/printstyle contributions where applicable.
- Test standalone explicit/no author, xourse preamble author, preamble-provided default, mixed inherited and explicit activity authors, subsequent restoration, practice and chapter/section roles, cover attribution, noauthor behavior, and HTML metadata. Decide separately what (if anything) xourse defaults should mean for independently compiled online activities; do not silently change publishing metadata.

## 2. Automatic xourse table of contents — approved relocation, pending cleanup/testing

- Previous switch: ifxmShowBookTOC, default true, and notoc option in ximera.cls (~128–129, 368).
- Actual use: automatic tableofcontents after the xourse cover in xourse.cls. Does not govern explicit tableofcontents calls.
- Commit a46e159950bead57ede2169171ff03379cafcd72 moved ownership to xourse.cls using ifxmShowXourseTOC and a local notoc option. xourse.cls is flagged MANUAL REVIEW PENDING.
- The old ximera.cls switch/default/option were intentionally left for Jason's manual removal. Source migration, any external reference updates, and compile testing are pending.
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

## 4. SkipActivityBodies — investigate whether switch can be removed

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
