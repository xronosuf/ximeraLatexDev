# Feature reference — initial source inventory
Baseline: consolidated commit 3d65f81cca3e28c546633da4804278f679cbf974. Names with xm prefix in the initial proposal table are not implemented unless identified in the implemented-feature notes below. Source inspection only; validate in tests.

## Declared options
All legacy option booleans default false; firstinlinechoice is internal and defaults true. xourse forwards unknown options to ximera, which forwards to article.
| Option | Legacy flag | Effect / source |
|---|---|---|
| onlineProblemNumbers | numberedProblems | HTML hierarchical problem numbering in problem.dtx / ximera.4ht; not reset by HCode |
| handout | handout | Answer marks, answer/given formats, feedback, solutions, prompts, hints, instructor notes, free response, practice paths, problem breaks |
| noauthor | noauthor | Print author attribution in title.dtx; HTML metadata separately handled |
| nooutcomes | nooutcomes | Legacy title-footnote path commented; modern displayOutcomes independent |
| instructornotes | instructornotes | Instructor intro/notes, combined with handout |
| noinstructornotes | instructornotes | Currently sets true, same as instructornotes; known issue |
| hints | hints | Override handout hint hiding |
| newpage | newpage | Break after problem only with handout |
| numbers | numbers | Ordinary title/ToC/header numbering; section format |
| wordchoicegiven | wordchoicegiven | Render correct word choice only; separate from handout |
| xake | xake | Prompt pass-through; skip class-side activity/practice inclusion |
| tikzexport | tikzexport | Resets several flags, changes title role and loader behavior; historical externalization largely disabled |
| notoc (xourse) | notoc | Omit book ToC |
| nonewpage (xourse) | nonewpage | Define activity without clearpage |

HCode forces xake/tikzexport true, resets handout/numbers/newpage/hints/nooutcomes false. tikzexport option resets same five flags. Not every online option is dropped: numberedProblems has an active consumer in the consolidated HTML implementation. Audit all remaining options end-to-end. luaxake/luaxake passes original filename to make4ht, inputs original source for PDF, and adds PassOptionsToClass for handout; xmScripts/xmlatex has separate routes including injected options for preparatory PDF. This does not establish historical behavior or runtime equivalence. Verify direct and baked HTML, installed wrapper version, and explicit option combinations.

## Initial proposed switches
| Proposed ifxm name suffix | Legacy PDF default | Mapping |
|---|---|---|
| ShowCorrectChoiceMarks | true | handout false; choice, choiceEXP, inlinechoice |
| ShowAnswers | true | handout false; given answers remain |
| DecorateGivenAnswers | true | handout false |
| ShowFeedback | true | handout false |
| ShowSolutions | true | handout false |
| ShowHints | true | handout false unless hints |
| ShowPrompts | true | handout false unless xake |
| StylePrompts | true | xake pass-through |
| ShowInstructorNotes | true | legacy handout == instructornotes (XNOR) |
| ShowPracticePaths | true | handout false |
| BreakAfterProblem | false | handout AND newpage |
| BreakAfterActivity | true | nonewpage false |
| ShowBookTOC | true | notoc false |
| ShowAuthorAttribution | true | noauthor false |
| NumberActivityTitles | false | numbers true |
| ShowOnlyCorrectWordChoice | false | wordchoicegiven true |
| ShowOnlineProblemNumbers | false | onlineProblemNumbers true |
| CollectAnswers | false | new opt-in |

Other existing gates to inventory: dispNest (false, opt-in frames), dispNestColors (false), noNumberedProblems (HTML helper), online (backend), firstinlinechoice (state), presence-based xmPrintHtmlOnlyAlsoInPdf, xmNotHintAsExpandable, xmLinkHasFootnote, graphics/preamble defaults. Review all remaining feature-like definitions and secondary free-response behavior. Separate backend policy and state from public features. Do not activate nooutcomes for modern outcomes by accident.

## First migration
Consolidate checkmark renderer across choice, choiceEXP and inlinechoice. Keep legacy spacing, reset correctness independently of rendering; test omitted keys after correct choice, select-all, inline choice, default, handout, post-class setters, xake/tikzexport and HTML. Preserve correctness markup and value attributes. Document any state leak as a deliberate bug fix. No wholesale option rewrite before baseline.

The current compatibility baseline has a dedicated author attribution renderer and a public formatting hook; it no longer consumes ordinary footnote numbers. First migration still checkmark-only; defer behavior changes for legacy instructor-note aliases and choice value inheritance until separately tested and approved.

## First implemented feature: correct-choice marks
`\ifxmShowCorrectChoiceMarks` is declared in src/features.dtx, defaults true. Legacy `\handouttrue` sets it false, `\handoutfalse` sets it true, including existing option/backend resets. Direct feature setters affect only PDF marks, not handout, answers, hints, wordchoicegiven, or HTML correctness markup. Last setter wins; both legacy and feature setters obey TeX grouping. `\xmCorrectChoiceMark` is the symbol hook, defaults to `\checkmark`; list and inline spacing remain in the owning renderers. The correctness flag is now reset after a correct PDF choice even when marks are hidden (deliberate internal state fix needed for safe local toggles). No change to HTML choice logic, inherited values, wordChoice's otherchoice implementation, or other legacy features.

## Second migration batch (candidate)
Added five independently scoped switches in features.dtx, default values and legacy option mapping in options.dtx. `\xmShowAnswerstrue/false` selects existing defaultAnswerFormat/handoutAnswerFormat for ordinary PDF answers; `\xmDecorateGivenAnswerstrue/false` selects existing givenAnswerFormat vs plain given expression. No changes to answer keys, IDs, argument evaluation, formatter implementations or HTML answer markup. `\xmShowAuthorAttributiontrue/false` controls activity print attribution only, preserving metadata and cover/section renderers. `\xmBreakAfterProblemtrue/false` is independent of handout; legacy handout and newpage setters recompute their conjunction. `\xmShowOnlineProblemNumberstrue/false` controls existing online hierarchical problem numbering, preserving HTML structure and old numberedProblems setters. All mappings are scoped; last applicable legacy preset or explicit setter wins. No change to solution/feedback/prompt/hint modes yet. No class option is removed or renamed.

## Visibility environments (third migration, candidate)
`\xmShowHints`, `\xmShowSolutions`, `\xmShowFeedback`, and `\xmShowInstructorNotes` switches default true. Legacy presets reproduce class-option defaults: hints visible unless handout without hints; solutions and feedback visible unless handout; instructor notes/intro visible when handout and instructornotes agree. Legacy direct setters now update these features at runtime, including formerly class-load-only environments in PDF. This is a deliberate extension; a later explicit feature setter can override a preset. Existing hidden content still executes inside a discarded box; optional feedback argument is now parsed even when hidden, rather than treated as body text. Matching environment end implementations are selected at entry, not by re-testing the visibility flag at exit. The hints class option retains its legacy hintLevel counter policy (no tracking when hints was set at initialization). HTML feedback/hint adapters remain unchanged; solution and instructor visibility are frozen to their initial backend policy in HTML. No change to the existing noinstructornotes alias bug.

## Fourth migration (candidate)
Five switches: `\xmShowPrompts` (default true; false discards unexecuted body exactly as handout's collecting mechanism, xake/HTML retains transparent prompt), `\xmShowFreeResponses` (true; controls ordinary PDF freeResponse), `\xmDecorateGivenFreeResponses` (true; given responses remain visible, controls label), `\xmShowOnlyCorrectWordChoice` (false; selects existing PDF given-only renderer independently, legacy wordchoicegiven setter also retains its historical HTML behavior), `\xmShowActivityNumbers` (false; controls normal activity title, running header and ToC entry number, NOT chapterstyle/sectionstyle or internal section numbering initialization). Handout maps first three false; other options and their precedence unchanged. Prompt/free response previously class-load-only PDF behavior becomes runtime-configurable. Hidden prompts collect rather than execute; hidden ordinary free responses execute in a discarded box. HTML adapters unchanged. Word choice still uses existing renderers; no change to correctness/value handling. Numbering structure and title role dispatch are intentionally deferred to structural migration.

## Targeted checkpoint passed — 2026-12-02
User's actual Codespace run at 5cc0182 reported 5/5 exact docstrip matches and all three focused runners passed: presentation-switches (default and legacy-presets PDF/HTML, /tmp/ximera-presentation-switches.ZPqh0XWH), block-visibility (four PDF presets and two HTML configurations, /tmp/ximera-visibility.amsKyLg1), response-switches (two PDF and one HTML, /tmp/ximera-response-switches.8MbulIih). Total 8 PDF and 5 HTML compilations, all semantic assertions passed. Nonfatal MuPDF ICC warnings only. Together with prior first-feature verification, all 15 implemented switches have focused target-toolchain verification. Full original 27-case matrix comparison has passed only through de8abda, not the cumulative batches 2–4. Keep saved original /tmp/ximera-matrix.G1Y3JBOM and reserve full comparison for end of feature-control migration. Real-course bake, runtime video credit and promotion still pending. Next audit remaining class options and legacy switches, especially xourse ToC/inclusion page breaks/practice path labels and backend mode vs presentation. Keep structural title/sectioning migration separate.

## Xourse ToC and activity pagination (candidate)
\ifxmShowBookTOC and \ifxmBreakAfterActivity default true in features.dtx. xourse's legacy options are read before loading ximera; options.dtx maps their initial values before the shared preamble/printstyle loads. The legacy setters also map subsequent changes once the feature exists. The ToC gate controls rendering on the book title page, not addcontentsline calls or their auxiliary writes. The .toc file's creation/loading retains LaTeX's normal behavior when tableofcontents is skipped. The activity break gate is evaluated after each included activity (the no-break branch retains the original paragraph/topsep spacing); this deliberately permits scoped runtime changes where the old nonewpage option selected a fixed definition. HTML card adapters and xake inclusion suppression are unchanged. Standalone ximera accepts the setters but has no xourse inclusion consumer.

## Practice path display (candidate)
\ifxmShowPracticePaths defaults true; handout true/false selects false/true, including existing backend resets. Scoped setters control only the printed filename; inclusion, options, xake suppression and HTML practice cards are unchanged. The hidden branch retains the old leading space token. \xmPracticePathFormat{path} defaults to the original monospaced detokenized filename.

## Modern outcome list visibility (candidate)
\ifxmShowLearningOutcomes defaults true. The gate wraps only the explicit displayOutcomes renderer (including the missing-file message), in PDF and HTML. The output stream is closed even when the display is suppressed; declarations, .oc writes and HTML outcome declaration markup remain unchanged. Hidden lists are not input or executed. Legacy nooutcomes is deliberately still accepted without effect on the modern list. No changes to nested outcome-file lifecycle or legacy bugs.

## PDF nesting frames (candidate)
\ifxmShowNestingFrames and \ifxmUseColoredNestingFrames both default false. Legacy dispNest and dispNestColors setters update their corresponding public feature. Both are initialization-time settings consumed at begin document, not runtime switches; the existing tcolorbox installation and palette assignment are unchanged. HTML remains unaffected; nested unbreakable box overflow limitation remains.

## Printed supplemental information (candidate)
\ifxmShowLinkFootnotes and \ifxmShowPrintedAltText default true. Scoped setters independently gate PDF link footnotes for named links and the printed xmalt description. Existing presence-based opt-outs (undefining xmLinkHasFootnote or xmaltprint) remain effective at each invocation; both the new gate and legacy marker must permit display. Re-enable the marker as well if it was previously undefined. Link destinations, ordinary footnotes, and HTML accessible alt text/details remain unchanged.

## Prompt decoration and accordion item headings (candidate)
\ifxmStylePrompts defaults true and gates the existing body formatter, independently of prompt visibility. xake/HTML pass-through remains a backend requirement and is not decorated. \ifxmShowAccordionHeadings defaults true, with tikzexport and HTML presets false; the ordinary PDF accordion item heading is runtime-configurable, while the HTML adapter keeps its original markup and IDs. The heading formatter takes the optional title as its single argument.

## Automatic printstyle load (candidate)
\ifxmLoadPrintstyle defaults true, and can be set false in the shared xmPreamble.tex before the printstyle lookup runs. The existing tikzexport/HTML guard remains mandatory regardless of the setting. This is initialization-only, not a runtime styling switch. xmDefaultPrintstyle remains the filename configuration; disabling a printstyle after it loaded cannot undo its effects.

## PDF review of HTML-only material (candidate)
\ifxmShowHtmlOnlyInPdf defaults false; the old presence marker xmPrintHtmlOnlyAlsoInPdf enables it at its original class-loading decision point. The new runtime setter works after class loading. htmlOnly discards its unexecuted argument when hidden; onlyHtml and onlineOnly still execute in a discarded vbox when hidden. Both environment implementations close the same group; a switch change inside the body cannot mismatch the close. Review mode is for content that is safe to typeset in PDF, not raw HCode. Preserve ifonlineTF's historical two-branch review behavior. Internal outcome HTML wrapper emission now uses an actual backend test so it cannot accidentally execute HCode during review. HTML definitions and visibility are unaffected.

## Activity prefix in ordinary section numbers (candidate)
\ifxmUseActivitySectionNumbers defaults false and is mapped together with the existing activity-title numbering flag by the legacy numbers setters, including HTML/TikZ resets. The ordinary section/subsection representations select the original article representation or the existing activity-prefixed format at expansion time. This is independent of title-number visibility. Section counters, labels, title roles, existing secnumdepth assignments (including their historical unconditional override), and author redefinitions of thesection/thesubsection are otherwise unchanged. Chapterstyle/sectionstyle semantics remain for the next phase; do not interpret this as a chapter numbering switch.

## Online hint presentation adapter (candidate)
\ifxmUseExpandableHints defaults true, selecting the existing expandable hint renderer; false selects the existing problem-environment hint adapter. Initialization-only selection consumed while ximera.4ht is loaded; configure before adapter initialization. The legacy xmNotHintAsExpandable marker maps to false at that point and wins if present. Both renderers and their respective counters and IDs are unchanged. PDF visibility is independent. The separate xmNotExpandableAsAccordion marker changes expandable's argument signature in both backends; it remains an input-dialect compatibility setting, not a presentation boolean.

## End-of-feature audit classification
All 29 public feature booleans now have central defaults. The remaining active legacy conditions in the extracted classes/adapters are either preset synchronization, backend state (HCode, xake, tikzexport, online), presence-based compatibility opt-outs, input dialect (xmNotExpandableAsAccordion), or internal processing (firstinlinechoice, noNumberedProblems, given, hint depth, nesting/counters, Sage availability, logo metadata and ordinary TeX mode/conditionals). The historical disabled TikZ externalization and obsolete nooutcomes behavior remain unchanged. Filename/graphics path configuration is not a visibility boolean. CollectAnswers is a proposed new semantic feature, not a migration of existing behavior. Structural title roles, expandable dialect, answer collection, Sage and actual bake work remain separate phases. No changes to inactive validator extraction.

## Feature-control migration verified complete
All 29 central feature switches have passed focused target-toolchain verification. At c664d40 the full corrected 27-case matrix matched the original 2fb0420 baseline with only the explicitly reviewed two compiler-side xmjax substitutions permitted by --allow-feature-migration. Three actual LuaXake baked fixture HTML token streams matched exactly. The earlier candidate sections above describe the implementation history; their pending focused and matrix test notes are superseded by this successful checkpoint. Initialization-only settings, legacy aliases, and deliberately deferred structural work remain as documented. See REFACTORING_PROGRESS.md for provenance and future work.

## New feature: selected-answer collection (candidate, not target-verified)
\ifxmCollectAnswers defaults false, independent of all legacy presets and show-answer/correct-mark switches. Enable with \xmCollectAnswerstrue before entering the problem environments to collect; the setter is scoped. PDF only. \xmPrintAnswerAppendix explicitly closes/seals this run's file and renders the collected records; call it after all content, not inside a problem. No automatic appendix insertion. With collection disabled on a clean build, no .xmanswers file is created; a prior file is never read in the disabled build. Do not publish or distribute generated answer sidecars unintentionally. The file is a TeX input fragment, not a browser or grading format.

Policy: ordinary \answer is eligible inside numbered problem-like environments. Given answers and unknown validators are omitted in auto mode; factorCheck is initially registered, sameDerivative and sameParity are not. \xmDeclareCollectableValidator{name} registers an exact validator identifier in TeX scope (no-op in HTML). The new answer keys are collect=auto (default), collect=true (override automatic policy), collect=false (always omit), and appendix={math or \text{...}} (explicit alternative, implies opt-in unless collect=false). These keys are reset at each answer encounter; the existing given/id key behavior is not changed. Global collection and an eligible problem scope are prerequisites even for explicit overrides. No automatic collection of multipleChoice, selectAll, wordChoice or freeResponse. Answers in hint, feedback, solution, instructor blocks, freeResponse and suppress are excluded; collection outside problems is excluded. The amsmath measuring pass is skipped; other replay/moving-argument contexts are not guaranteed. Ordinals count all \answer encounters in an eligible problem scope, including given/validator/explicit omissions, so gaps are intentional. Nested problems have independent ordinals; parent numbering resumes. Current title context uses the existing titlenumber and sectiontitlenumber; practice without a title inherits the preceding context. Existing hierarchical problem numbering is unchanged. If an author overrides the legacy advancing problemNumber macro to use different semantics, collected identification is not guaranteed; enable before entering the problem.

Serialization uses protected mathematical tokens and local expandable value macros, with a conservative control-sequence allowlist and rejection of unsafe round-trip characters. Unsupported resolved expressions are omitted with location-specific warnings. This is not a general TeX serializer: arbitrary executable/fragile macros, unusual catcodes, environments/matrices, moving arguments, mathchoice, or macros whose expansion has side effects are outside the initial contract; expansion errors may still fail the compile. The appendix value must be valid in math mode (use \text for explanatory text). Explicit overrides do not bypass token checks. Direct single \sage{...} or \sagestr{...} in an eligible original answer resolves the current SageTeX inline label; the original Sage call is consumed once (script write/counter increment), and the inline renderer receives the cached expression, not the Sage call. Missing/paused cache is omitted with warning, normal Sage build must be completed. Composite/multiple Sage expressions, Sage inside appendix overrides, and more complex replay contexts are not supported initially. Noneligible answers retain existing inline behavior and may skip Sage calls when hidden; rebuild SageTeX cache using exactly the final print settings, do not reuse a cache generated from different visibility/eligibility settings. A stale but present cache cannot be certified by this collector. Real SageTeX execution and HTML grading behavior with the new optional keys require target testing. No changes to the SageTeX package itself or HTML adapters.

### Manual review: free-response given status

`freeResponse` accepts `given=true`, `given=false`, bare `given`, and the legacy `[true]` and `[false]` spellings. Omission now means given by default (previously false); set `\xmFreeResponseDefaultGivenfalse` in the preamble to restore the previous default. Each environment initializes its local state before applying keys. Given responses remain visible in PDF even when ordinary responses are hidden; `\xmDecorateGivenFreeResponses` controls their decoration. The HTML adapter consumes the options but preserves the existing completion-credit behavior.
