%%
%% This is file `ximera.cls',
%% generated with the docstrip utility.
%%
%% The original source files were:
%%
%% ximera.dtx  (with options: `classXimera')
%% src/banner.dtx  (with options: `classXimera')
%% src/features.dtx  (with options: `classXimera')
%% src/options.dtx  (with options: `classXimera')
%% src/packages.dtx  (with options: `classXimera')
%% src/tikzexport.dtx  (with options: `classXimera')
%% src/hyperref.dtx  (with options: `classXimera')
%% src/suppress.dtx  (with options: `classXimera')
%% src/makeCounter.dtx  (with options: `classXimera')
%% src/pagesetup.dtx  (with options: `classXimera')
%% src/metadata.dtx  (with options: `classXimera')
%% src/macros.dtx  (with options: `classXimera')
%% src/theorems.dtx  (with options: `classXimera')
%% src/enumerate.dtx  (with options: `classXimera')
%% src/proof.dtx  (with options: `classXimera')
%% src/only.dtx  (with options: `classXimera')
%% src/outcomes.dtx  (with options: `classXimera')
%% src/problem.dtx  (with options: `classXimera')
%% src/pdfstyling.dtx  (with options: `classXimera')
%% src/hints.dtx  (with options: `classXimera')
%% src/abstract.dtx  (with options: `classXimera')
%% src/title.dtx  (with options: `classXimera')
%% src/image.dtx  (with options: `classXimera')
%% src/interactives/javascript.dtx  (with options: `classXimera')
%% src/interactives/include.dtx  (with options: `classXimera')
%% src/interactives/geogebra.dtx  (with options: `classXimera')
%% src/interactives/doenet.dtx  (with options: `classXimera')
%% src/interactives/desmos.dtx  (with options: `classXimera')
%% src/interactives/google.dtx  (with options: `classXimera')
%% src/interactives/graph.dtx  (with options: `classXimera')
%% src/interactives/hallmos.dtx  (with options: `classXimera')
%% src/link.dtx  (with options: `classXimera')
%% src/interactives/video.dtx  (with options: `classXimera')
%% src/answer.dtx  (with options: `classXimera')
%% src/choice.dtx  (with options: `classXimera')
%% src/solution.dtx  (with options: `classXimera')
%% src/feedback.dtx  (with options: `classXimera')
%% src/freeresponse.dtx  (with options: `classXimera')
%% src/verbatim.dtx  (with options: `classXimera')
%% src/dialogue.dtx  (with options: `classXimera')
%% src/instructornotes.dtx  (with options: `classXimera')
%% src/xkcd.dtx  (with options: `classXimera')
%% src/foldable.dtx  (with options: `classXimera')
%% src/leash.dtx  (with options: `classXimera')
%% src/interactives/sagemath.dtx  (with options: `classXimera')
%% src/jax.dtx  (with options: `classXimera')
%% src/accordion.dtx  (with options: `classXimera')
%% src/ungraded.dtx  (with options: `classXimera')
%% src/clearEnv.dtx  (with options: `classXimera')
%% src/hideEnv.dtx  (with options: `classXimera')
%% src/localization.dtx  (with options: `classXimera')
%% src/preamble.dtx  (with options: `classXimera')
%% ------------:| ------------------------------------------------------------
%%       ximera:| Simultaneously writing print and online interactive materials
%%       Author:| Jim Fowler and Oscar Levin and Jason Nowell and Wim Obbels and Hans Parshall and Bart Snapp
%%       E-mail:| bart.snapp@gmail.com
%%      License:| Released under the LaTeX Project Public License v1.3c or later
%%          See:| http://www.latex-project.org/lppl.txt
%% 
\NeedsTeXFormat{LaTeX2e}[1999/12/01]
\ProvidesClass{ximera}
 [2024/05/12 v1.5.1
 Simultaneously write print and online interactive materials]


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% BLOAT REVIEW B01 [SIMPLIFY]: The decorative log banner defines and then undefines eight short control sequences, including names normally used for accents. Consider a grouped banner or a single typeout; check whether any original definitions must be preserved.
\let\m\message
\def\w{\m{::}}\def\t{\m{:::}}\def\s{\m{ }}\def\n{\m{^^J}}\def\u{::'}\def\d{'::}\def\v{:::::}
\n
\m{\d.}\s\m{.\u}\w\m{}\m{\v}\s\s\m{\v}\m{}\m{.\v\v\v::::.}\s\m{}\t\n
\s\m{\d.\u}\s\w\t\t\s\t\t\w\m{}\s\s\s\s\s\s\s\t\s\m{\u::}\n
\s\s\t\s\s\w\t\m{}\t\t\m{}\t\m{ ::::\v}\m{.\v:\u}\m{}\m{\u}\m{\d}\n
\s\m{.\u::.}\s\w\t\m{}\t\t\m{}\t\w\s\s\s\s\w\m{}\m{\d.}\s\m{\u}\s\m{\d}\n
\m{.\u}\s\m{\d.}\w\t\s\m{':\u}\s\t\m{\d\v::}\w\s\m{}\m{\d.\u}\s\s\m{\d}\n
\n
\let\w\undefined
\let\t\undefined
\let\s\undefined
\let\n\undefined
\let\u\undefined
\let\d\undefined
\let\v\undefined
\let\m\undefined
%% Single authoritative compilation-backend check; distinct from content visibility.
\newif\ifonline
\ifdefined\HCode
  \onlinetrue
\else
  \onlinefalse
\fi

%% BLOAT REVIEW B02 [POLICY]: Feature defaults are intentionally explicit. The many false initializers repeat newif's default, but removing them would obscure the default configuration. Keep unless a consistent declarative feature table replaces this whole block.
\newif\ifxmShowCorrectChoiceMarks% Mark correct choices in PDF lists. 
\xmShowCorrectChoiceMarkstrue% Default: show marks.
\newif\ifxmShowAnswers% Fill ordinary answer blanks in PDF. 
\xmShowAnswerstrue% Default: show answers.
% Optional answer collection lives in ximera-answers.sty (load explicitly).
\newif\ifxmDecorateGivenAnswers% Decorate given answers with a labeled box in PDF.
\xmDecorateGivenAnswerstrue% Default: decorate.
\newif\ifxmShowAuthorAttribution% Print activity author attribution.
\xmShowAuthorAttributiontrue% Default: show authors.
\newif\ifxmBreakAfterProblem% Start a new PDF page after a problem.
\xmBreakAfterProblemfalse% Default: keep continuous.
\newif\ifxmShowOnlineProblemNumbers% Display (hierarchical) numbers on online problems.
\xmShowOnlineProblemNumbersfalse% Default: hide numbers.
\newif\ifxmShowHints% Display hints in PDF.
\xmShowHintstrue% Default: show hints.
\newif\ifxmShowSolutions% Display solutions in PDF.
\xmShowSolutionstrue% Default: show solutions.
\newif\ifxmShowFeedback% Display feedback in PDF.
\xmShowFeedbacktrue% Default: show feedback.
\newif\ifxmShowInstructorNotes% Display instructor introductions and notes.
\xmShowInstructorNotestrue% Default: show notes.
\newif\ifxmShowPrompts% Display prompts (from the prompt environment) in PDF.
\xmShowPromptstrue% Default: show prompts.
\newif\ifxmShowFreeResponses% Display nongiven free responses in PDF.
\xmShowFreeResponsestrue% Default: show responses.
\newif\ifxmDecorateGivenFreeResponses% Label given free responses in PDF.
\xmDecorateGivenFreeResponsestrue% Default: label responses.
\newif\ifxmShowOnlyCorrectWordChoice% Print only the correct word-choice option.
\xmShowOnlyCorrectWordChoicefalse% Default: show all choices.
\newif\ifxmShowActivityNumbers% Number activity titles in PDF.
\xmShowActivityNumbersfalse% Default: omit numbers.
%%%  Remove this from the ximera.cls as it belongs in the xourse.cls: \newif\ifxmShowBookTOC% Print the table of contents (for a book pdf).
%%%  Remove this from the ximera.cls as it belongs in the xourse.cls: \xmShowBookTOCtrue% Default: include ToC.
\newif\ifxmShowPracticePaths% Print practice file paths in PDF.
\xmShowPracticePathstrue% Default: show paths.
\newif\ifxmShowLearningOutcomes% Display learning outcome lists.
\xmShowLearningOutcomestrue% Default: show outcomes.
% Nested PDF frames disabled pending review of nonbreakable deeply nested boxes.
\newif\ifxmShowLinkFootnotes% Add URL footnotes to named PDF links.
\xmShowLinkFootnotestrue% Default: add footnotes.
\newif\ifxmShowPrintedAltText% Print image alt text when legacy gate permits.
\xmShowPrintedAltTexttrue% Default: print alt text.
\newif\ifxmStylePrompts% Apply special PDF formatting to visible prompt environments.
\xmStylePromptstrue% Default: style prompts.
\newif\ifxmShowAccordionHeadings% Print accordion item headings.
\xmShowAccordionHeadingstrue% Default: show headings.
\newif\ifxmLoadPrintstyle% Load the automatic PDF printstyle if present.
\xmLoadPrintstyletrue% Default: load printstyle.
\newif\ifxmShowHtmlOnlyInPdf% Diagnostic only: temporarily allow HTML-only content in PDF (globally or locally).
\xmShowHtmlOnlyInPdffalse% Default: omit; not for permanent use.
\newif\ifxmUseActivitySectionNumbers% Prefix internal section numbers with activity number.
\xmUseActivitySectionNumbersfalse% Default: use ordinary numbers.
\newif\ifxmUseExpandableHints% Render online hints as expandable content.
\xmUseExpandableHintstrue% Default: use expandable hints.

%% REVIEW PROPOSAL C — Class options are presets over independent switches; no mirrored legacy ifs or setter wrappers.
%% BLOAT REVIEW B03 [KEEP]: These early tests bridge xourse's preexisting notoc/nonewpage switches. Do not remove just because an ordinary standalone ximera run lacks them.
% REVIEW OLD: \@ifundefined{ifnotoc}{}{\ifnotoc\xmShowBookTOCfalse\fi}
% REVIEW OLD: \@ifundefined{ifnonewpage}{}{\ifnonewpage\xmBreakAfterActivityfalse\fi}
%% BLOAT REVIEW B04 [SIMPLIFY]: The legacy setter bridges through line 281 and the analogous nesting bridges are a major source of growth. Consider a small generator for one-to-one mappings; retain handout's multi-feature preset and existing direct setter semantics. Do not alias conditional meanings with let: a later newif setter would leave a stale alias.
% REVIEW OLD: \newif\ifnumberedProblems
% REVIEW OLD: \numberedProblemsfalse% Default to no numbers, as that was previous behavior.
% REVIEW OLD: \let\xm@legacyNumberedProblemsTrue\numberedProblemstrue
% REVIEW OLD: \let\xm@legacyNumberedProblemsFalse\numberedProblemsfalse
% REVIEW OLD: \def\numberedProblemstrue{\xm@legacyNumberedProblemsTrue\xmShowOnlineProblemNumberstrue}
% REVIEW OLD: \def\numberedProblemsfalse{\xm@legacyNumberedProblemsFalse\xmShowOnlineProblemNumbersfalse}
% REVIEW OLD: \DeclareOption{onlineProblemNumbers}{\numberedProblemstrue}
% REVIEW OLD: \newif\ifhandout
% REVIEW OLD: \handoutfalse
% REVIEW OLD: \let\xm@legacyHandoutTrue\handouttrue
% REVIEW OLD: \let\xm@legacyHandoutFalse\handoutfalse
% REVIEW OLD: \def\handouttrue{%
% REVIEW OLD:   \xm@legacyHandoutTrue
% REVIEW OLD:   \xmShowCorrectChoiceMarksfalse
% REVIEW OLD:   \xmShowAnswersfalse
% REVIEW OLD:   \xmDecorateGivenAnswersfalse
% REVIEW OLD:   \xmShowSolutionsfalse
% REVIEW OLD:   \xmShowFeedbackfalse
% REVIEW OLD:   \xmShowPromptsfalse
% REVIEW OLD:   \xmShowFreeResponsesfalse
% REVIEW OLD:   \xmShowPracticePathsfalse
% REVIEW OLD:   \xmDecorateGivenFreeResponsesfalse
% REVIEW OLD:   \xm@syncHintPreset
% REVIEW OLD:   \xm@syncInstructorPreset
% REVIEW OLD:   \xm@syncProblemBreakPreset
% REVIEW OLD: }
% REVIEW OLD: \def\handoutfalse{%
% REVIEW OLD:   \xm@legacyHandoutFalse
% REVIEW OLD:   \xmShowCorrectChoiceMarkstrue
% REVIEW OLD:   \xmShowAnswerstrue
% REVIEW OLD:   \xmDecorateGivenAnswerstrue
% REVIEW OLD:   \xmShowSolutionstrue
% REVIEW OLD:   \xmShowFeedbacktrue
% REVIEW OLD:   \xmShowPromptstrue
% REVIEW OLD:   \xmShowFreeResponsestrue
% REVIEW OLD:   \xmShowPracticePathstrue
% REVIEW OLD:   \xmDecorateGivenFreeResponsestrue
% REVIEW OLD:   \xm@syncHintPreset
% REVIEW OLD:   \xm@syncInstructorPreset
% REVIEW OLD:   \xm@syncProblemBreakPreset
% REVIEW OLD: }
% REVIEW OLD: \DeclareOption{handout}{\handouttrue}
% REVIEW OLD: \newif\ifnoauthor
% REVIEW OLD: \noauthorfalse
% REVIEW OLD: \let\xm@legacyNoAuthorTrue\noauthortrue
% REVIEW OLD: \let\xm@legacyNoAuthorFalse\noauthorfalse
% REVIEW OLD: \def\noauthortrue{\xm@legacyNoAuthorTrue\xmShowAuthorAttributionfalse}
% REVIEW OLD: \def\noauthorfalse{\xm@legacyNoAuthorFalse\xmShowAuthorAttributiontrue}
% REVIEW OLD: \DeclareOption{noauthor}{\noauthortrue}
%% BLOAT REVIEW B05 [CHECK]: Possible missing compatibility bridge: nooutcomes sets the legacy flag, but displayOutcomes tests xmShowLearningOutcomes. Check options and direct legacy setters, including export resets. An option-matrix comparison alone may not exercise actual outcome content.
% REVIEW OLD: \newif\ifnooutcomes
% REVIEW OLD: \nooutcomesfalse
% REVIEW OLD: \DeclareOption{nooutcomes}{\nooutcomestrue}
% REVIEW OLD: \newif\ifinstructornotes
% REVIEW OLD: \instructornotesfalse
%% BLOAT REVIEW B06 [SIMPLIFY]: Instructor preset implements opposite visibility for handout versus non-handout; the hint and page-break presets below have simpler truth tables. Consider one initial default plus conditional overrides, preserving the inverted historical noinstructornotes/instructornotes semantics.
% REVIEW OLD: \def\xm@syncInstructorPreset{%
% REVIEW OLD:   \ifhandout
% REVIEW OLD:     \ifinstructornotes
% REVIEW OLD:       \xmShowInstructorNotestrue
% REVIEW OLD:     \else
% REVIEW OLD:       \xmShowInstructorNotesfalse
% REVIEW OLD:     \fi
% REVIEW OLD:   \else
% REVIEW OLD:     \ifinstructornotes
% REVIEW OLD:       \xmShowInstructorNotesfalse
% REVIEW OLD:     \else
% REVIEW OLD:       \xmShowInstructorNotestrue
% REVIEW OLD:     \fi
% REVIEW OLD:   \fi
% REVIEW OLD: }
% REVIEW OLD: \let\xm@legacyInstructorNotesTrue\instructornotestrue
% REVIEW OLD: \let\xm@legacyInstructorNotesFalse\instructornotesfalse
% REVIEW OLD: \def\instructornotestrue{\xm@legacyInstructorNotesTrue\xm@syncInstructorPreset}
% REVIEW OLD: \def\instructornotesfalse{\xm@legacyInstructorNotesFalse\xm@syncInstructorPreset}
% REVIEW OLD: \DeclareOption{instructornotes}{\instructornotestrue}
% REVIEW OLD: \DeclareOption{noinstructornotes}{\instructornotestrue}
% REVIEW OLD: \newif\ifhints
% REVIEW OLD: \hintsfalse
% REVIEW OLD: \def\xm@syncHintPreset{%
% REVIEW OLD:   \ifhandout
% REVIEW OLD:     \ifhints
% REVIEW OLD:       \xmShowHintstrue
% REVIEW OLD:     \else
% REVIEW OLD:       \xmShowHintsfalse
% REVIEW OLD:     \fi
% REVIEW OLD:   \else
% REVIEW OLD:     \xmShowHintstrue
% REVIEW OLD:   \fi
% REVIEW OLD: }
% REVIEW OLD: \let\xm@legacyHintsTrue\hintstrue
% REVIEW OLD: \let\xm@legacyHintsFalse\hintsfalse
% REVIEW OLD: \def\hintstrue{\xm@legacyHintsTrue\xm@syncHintPreset}
% REVIEW OLD: \def\hintsfalse{\xm@legacyHintsFalse\xm@syncHintPreset}
% REVIEW OLD: \DeclareOption{hints}{\hintstrue}
% REVIEW OLD: \newif\ifnewpage
% REVIEW OLD: \newpagefalse
% REVIEW OLD: \def\xm@syncProblemBreakPreset{%
% REVIEW OLD:   \ifhandout
% REVIEW OLD:     \ifnewpage
% REVIEW OLD:       \xmBreakAfterProblemtrue
% REVIEW OLD:     \else
% REVIEW OLD:       \xmBreakAfterProblemfalse
% REVIEW OLD:     \fi
% REVIEW OLD:   \else
% REVIEW OLD:     \xmBreakAfterProblemfalse
% REVIEW OLD:   \fi
% REVIEW OLD: }
% REVIEW OLD: \let\xm@legacyNewPageTrue\newpagetrue
% REVIEW OLD: \let\xm@legacyNewPageFalse\newpagefalse
% REVIEW OLD: \def\newpagetrue{\xm@legacyNewPageTrue\xm@syncProblemBreakPreset}
% REVIEW OLD: \def\newpagefalse{\xm@legacyNewPageFalse\xm@syncProblemBreakPreset}
% REVIEW OLD: \DeclareOption{newpage}{\newpagetrue}
% REVIEW OLD: \newif\ifnumbers
% REVIEW OLD: \numbersfalse
% REVIEW OLD: \let\xm@legacyNumbersTrue\numberstrue
% REVIEW OLD: \let\xm@legacyNumbersFalse\numbersfalse
% REVIEW OLD: \def\numberstrue{\xm@legacyNumbersTrue\xmShowActivityNumberstrue\xmUseActivitySectionNumberstrue}
% REVIEW OLD: \def\numbersfalse{\xm@legacyNumbersFalse\xmShowActivityNumbersfalse\xmUseActivitySectionNumbersfalse}
% REVIEW OLD: \DeclareOption{numbers}{\numberstrue}
% REVIEW OLD: \newif\ifwordchoicegiven
% REVIEW OLD: \wordchoicegivenfalse
% REVIEW OLD: \let\xm@legacyWordChoiceGivenTrue\wordchoicegiventrue
% REVIEW OLD: \let\xm@legacyWordChoiceGivenFalse\wordchoicegivenfalse
% REVIEW OLD: \def\wordchoicegiventrue{\xm@legacyWordChoiceGivenTrue\xmShowOnlyCorrectWordChoicetrue}
% REVIEW OLD: \def\wordchoicegivenfalse{\xm@legacyWordChoiceGivenFalse\xmShowOnlyCorrectWordChoicefalse}
% REVIEW OLD: \DeclareOption{wordchoicegiven}{\wordchoicegiventrue}
% REVIEW OLD: \newif\iffirstinlinechoice% Support for other wordchoice command contents.
% REVIEW OLD: \firstinlinechoicetrue
% REVIEW OLD: 
% REVIEW OLD: \newif\ifxake
% REVIEW OLD: \xakefalse
% REVIEW OLD: \DeclareOption{xake}{\xaketrue}
% REVIEW OLD: 
%% BLOAT REVIEW B07 [SIMPLIFY]: The tikzexport option and HCode block immediately below LoadClass repeat seven assignments. Extract the common export preset and call it from both paths; preserve xake as an additional HCode-only setting and option processing order.
% REVIEW OLD: \newif\iftikzexport
% REVIEW OLD: \tikzexportfalse
% REVIEW OLD: \DeclareOption{tikzexport}{%
% REVIEW OLD:   \tikzexporttrue%
% REVIEW OLD:   \xmShowAccordionHeadingsfalse%
% REVIEW OLD:   \handoutfalse%
% REVIEW OLD:   \numbersfalse%
% REVIEW OLD:   \newpagefalse%
% REVIEW OLD:   \hintsfalse%
% REVIEW OLD:   \nooutcomesfalse%
% REVIEW OLD: }
% REVIEW OLD: 
% REVIEW OLD: \DeclareOption*{%
% REVIEW OLD:   \PassOptionsToClass{\CurrentOption}{article}%
% REVIEW OLD: }
% REVIEW OLD: \ProcessOptions\relax
% REVIEW OLD: \LoadClass{article}
% REVIEW OLD: 
% REVIEW OLD: \ifdefined\HCode
% REVIEW OLD:   \xaketrue%
% REVIEW OLD:   \tikzexporttrue%
% REVIEW OLD:   \xmShowAccordionHeadingsfalse%
% REVIEW OLD:   \handoutfalse%
% REVIEW OLD:   \numbersfalse%
% REVIEW OLD:   \newpagefalse%
% REVIEW OLD:   \hintsfalse%
% REVIEW OLD:   \nooutcomesfalse%
% REVIEW OLD: \fi
%% Proposed replacement:
\newif\ifxmIgnoreHiddenIntroSpace% Discard trailing space after a hidden instructor introduction.
\xmIgnoreHiddenIntroSpacefalse% Default: preserve normal spacing.
\newif\ifxm@trackHintDepth% Track nested hint depth.
\xm@trackHintDepthtrue% Default: track depth.
% Temporary option-processing state only; not a second feature interface.
\newif\ifxm@handoutRequested% Remember handout selection during option processing.
\xm@handoutRequestedfalse% Default: not selected.
\newif\ifxm@instructorToggleRequested% Remember instructor visibility override during option processing.
\xm@instructorToggleRequestedfalse% Default: not selected.
\newif\iffirstinlinechoice% Track the first inline word-choice item.
\firstinlinechoicetrue% Default: first item.

\DeclareOption{onlineProblemNumbers}{\xmShowOnlineProblemNumberstrue}% Show hierarchical problem numbers online.
\DeclareOption{handout}{% PDF-only handout presentation; HTML export keeps interactive content.
  \xm@handoutRequestedtrue% Handout selected.
  \xmShowCorrectChoiceMarksfalse% Hide marks.
  \xmShowAnswersfalse% Hide answers.
  \xmDecorateGivenAnswersfalse% Print plainly.
  \xmShowSolutionsfalse% Hide solutions.
  \xmShowFeedbackfalse% Hide feedback.
  \xmShowPromptsfalse% Hide prompts.
  \xmShowFreeResponsesfalse% Hide responses.
  \xmShowPracticePathsfalse% Hide paths.
  \xmDecorateGivenFreeResponsesfalse% Omit label.
  \xmShowHintsfalse% Hide hints.
  \xmShowInstructorNotesfalse% Hide notes.
  \xmIgnoreHiddenIntroSpacetrue% Discard trailing space.
}
\DeclareOption{noauthor}{\xmShowAuthorAttributionfalse}% Omit printed author attribution.
% REVIEW: nooutcomes historically became inert when title-footnote outcomes
% were removed. Proposed: honor the documented option for modern PDF lists.
\DeclareOption{nooutcomes}{\xmShowLearningOutcomesfalse}% Hide learning outcome lists in PDF.
% Both historical spellings are the same toggle; apply once even if both occur.
\DeclareOption{instructornotes}{\xm@instructorToggleRequestedtrue}% Toggle instructor visibility relative to the preset.
\DeclareOption{noinstructornotes}{\xm@instructorToggleRequestedtrue}% Alternate spelling of the instructor visibility toggle.
\DeclareOption{hints}{\xmShowHintstrue\xm@trackHintDepthfalse}% Show hints; retain the existing hint-depth preset.
\DeclareOption{newpage}{\ifxm@handoutRequested\xmBreakAfterProblemtrue\fi}% Break after each problem when using handout.
\DeclareOption{numbers}{\xmShowActivityNumberstrue\xmUseActivitySectionNumberstrue}% Number PDF activity titles and prefix internal section numbers.
\DeclareOption{wordchoicegiven}{\xmShowOnlyCorrectWordChoicetrue}% Replace word choices with their correct option (including the historical HTML class-option behavior).
% Obsolete Go-xake option: accept old source without changing presentation.
\DeclareOption{xake}{\ClassWarningNoLine{ximera}{Obsolete xake option ignored; use the normal PDF/HTML compilation workflow}}
% tikzexport is still used by the LuaXake pdfexport compiler as a preset,
% not as a request to run the obsolete TikZ externalization renderer.
\newif\ifxm@exportRequested% Select full-content export presentation, including export title roles.
\xm@exportRequestedfalse% Default: ordinary PDF presentation.
\DeclareOption{tikzexport}{\xm@exportRequestedtrue}% Select full-content export presentation; not the obsolete externalizer.
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{article}}
% Process in declaration order so handout precedes hints/newpage.
\ProcessOptions\relax
\ifxm@instructorToggleRequested
  \ifxmShowInstructorNotes\xmShowInstructorNotesfalse\else\xmShowInstructorNotestrue\fi
\fi
\LoadClass{article}

% Preserve the existing full-content export preset. The author manual
% describes the print options as PDF-only; HTML must keep interactive data.
% Explicit online switches (e.g. onlineProblemNumbers) remain independent.
\ifonline
  \xm@exportRequestedtrue% Export selected.
\fi
\ifxm@exportRequested
  \xmLoadPrintstylefalse% Skip printstyle.
  \xmShowAccordionHeadingsfalse% Omit headings.
  \xmShowCorrectChoiceMarkstrue% Show marks.
  \xmShowAnswerstrue% Show answers.
  \xmDecorateGivenAnswerstrue% Decorate.
  \xmShowSolutionstrue% Show solutions.
  \xmShowFeedbacktrue% Show feedback.
  \xmShowPromptstrue% Show prompts.
  \xmShowFreeResponsestrue% Show responses.
  \xmShowPracticePathstrue% Show paths.
  \xmDecorateGivenFreeResponsestrue% Label responses.
  \xmShowHintstrue% Show hints.
  \xmShowInstructorNotestrue% Show notes.
  % Preserve the historical instructor toggle in full-content export.
  \ifxm@instructorToggleRequested\xmShowInstructorNotesfalse\fi
  \xmBreakAfterProblemfalse% Keep continuous.
  \xmShowActivityNumbersfalse% Omit numbers.
  \xmUseActivitySectionNumbersfalse% Use ordinary numbers.
  \xmShowLearningOutcomestrue% Show outcomes.
  \xmIgnoreHiddenIntroSpacefalse% Preserve normal spacing.
  \xm@trackHintDepthtrue% Track depth.
\fi

\RequirePackage[makeroom]{cancel}
\RequirePackage[inline]{enumitem}
\RequirePackage[pagestyles]{titlesec}
\RequirePackage{titletoc}
\RequirePackage{titling}
\RequirePackage{url}
\RequirePackage[table]{xcolor}
\RequirePackage{tikz}
\RequirePackage{pgfplots}
\usepgfplotslibrary{groupplots}
\usetikzlibrary{calc}
\RequirePackage{fancyvrb}
\RequirePackage{forloop}
\RequirePackage{environ}% Included to allow saving of environment contents. This does *not* play well with various verbatem environments however and would be great to find a way around utilizing this package. One option is the "Suppress" command included below.
\RequirePackage{amssymb}% Included to have access to math typeset.
\RequirePackage{amsmath}% Included to have access to math typeset.
\RequirePackage{amsthm}%  Included to have access to math typeset.
\RequirePackage{xifthen}% http://ctan.org/pkg/xifthen
\RequirePackage{multido}% http://ctan.org/pkg/multido
%% BLOAT REVIEW B08 [CHECK]: Package audit: listings is not used by an active class definition here, but authored lstlisting content and TeX4ht support may depend on it. Audit actual courses and backend adapters before removing. Similarly check direct versus transitive needs for titling, titletoc, gettitlestring, nameref and epstopdf; do not remove solely because this file has no direct call.
\RequirePackage{listings} %% is this required???

\RequirePackage{xkeyval}
% REVIEW E: frame-specific tcolorbox imports disabled with the frame module.
% \RequirePackage{tcolorbox}
% \tcbuselibrary{breakable,skins}

\RequirePackage{currfile}
\RequirePackage{comment}
\RequirePackage{gettitlestring}
\RequirePackage{nameref}
\RequirePackage{epstopdf}
%% REVIEW PROPOSAL B — Retire the disabled pre-TeX4ht externalizer; modern make4ht/dvisvgm handles pictures. Retain compiler option and actual PGF driver.
%% BLOAT REVIEW B09 [REMOVE?]: An entire alternative TikZ externalization implementation is guarded by reallyneverever, which is not defined anywhere in this class. If no external consumer deliberately sets it, retire this historical experiment to Git history/docs. Do not confuse this with the live tikzexport option above.
% REVIEW OLD: \ifdefined\reallyneverever
% REVIEW OLD: 
% REVIEW OLD: \ifdefined\HCode
% REVIEW OLD:   \tikzexporttrue
% REVIEW OLD: \fi
% REVIEW OLD: 
% REVIEW OLD: \iftikzexport
% REVIEW OLD:   \usetikzlibrary{external}
% REVIEW OLD: 
% REVIEW OLD:   \ifdefined\HCode
% REVIEW OLD:     % in htlatex, just include the svg files
% REVIEW OLD:     \def\pgfsys@imagesuffixlist{.svg}
% REVIEW OLD: 
% REVIEW OLD:     \tikzexternalize[prefix=./,mode=graphics if exists]
% REVIEW OLD:   \else
% REVIEW OLD:     % in pdflatex, actually generate the svg files
% REVIEW OLD:     \tikzset{
% REVIEW OLD:       /tikz/external/system call={
% REVIEW OLD:         pdflatex \tikzexternalcheckshellescape
% REVIEW OLD:         -halt-on-error -interaction=batchmode
% REVIEW OLD:         -jobname "\image" "\\PassOptionsToClass{tikzexport}{ximera}\texsource";
% REVIEW OLD:         mutool draw -F svg \image.pdf > \image.svg ;     % mutool adds "1" to filename ????
% REVIEW OLD:         mutool draw -o \image.svg \image.pdf ;
% REVIEW OLD:         mutool draw -r 150 -c rgbalpha -o \image.png \image.pdf ;
% REVIEW OLD:         ebb -x \image.png
% REVIEW OLD:       }
% REVIEW OLD:     }
% REVIEW OLD:     \tikzexternalize[optimize=false,prefix=./]
% REVIEW OLD:   \fi
% REVIEW OLD: 
% REVIEW OLD:   \fi
% REVIEW OLD: \fi
%% Proposed replacement:
% No replacement renderer required.
\ifonline
\RequirePackage{hyperref}
\else
\RequirePackage[pdfpagelabels,colorlinks=true,allcolors=blue!30!black]{hyperref}
\pdfstringdefDisableCommands{\def\hskip{}}%% quiets warning
\fi
\font\dummyft@=dummy \relax
\def\suppress{%
  \begingroup\par
  \xm@excludeAnswerScope%
  \parskip\z@
  \offinterlineskip
  \baselineskip=\z@skip
  \lineskip=\z@skip
  \lineskiplimit=\maxdimen
  \dummyft@
  \count@\sixt@@n
  \loop\ifnum\count@ >\z@
    \advance\count@\m@ne
    \textfont\count@\dummyft@
    \scriptfont\count@\dummyft@
    \scriptscriptfont\count@\dummyft@
  \repeat
  \let\selectfont\relax
  \let\mathversion\@gobble
  \let\getanddefine@fonts\@gobbletwo
  \tracinglostchars\z@
  \frenchspacing
  \hbadness\@M}
\def\endsuppress{\par\endgroup}
%% BLOAT REVIEW B10 [DUPLICATE]: Make@Counter and MakeCounter immediately below have identical bodies. The internal version has one call here (problem@Depth); use the public helper there, and retain an alias if external compatibility requires it. Both branches also reset the counter, so creation and reset can be factored.
\newcommand{\Make@Counter}[1]{% This is an internal macro that should probably be depreciated for the below universal macro.
  \@ifundefined{c@#1}% Check to see if counter exists
       {     % If not, create it and set it to 0.
\newcounter{#1}
\setcounter{#1}{0}
}
{%If so, reset to 0.
\setcounter{#1}{0}
}
}

\newcommand{\MakeCounter}[1]{%% Code located in "Utilitymacros.dtx"
  \@ifundefined{c@#1}% Check to see if counter exists
       {     % If not, create it and set it to 0.
\newcounter{#1}
\setcounter{#1}{0}
}
{%If so, reset to 0.
\setcounter{#1}{0}
}
}

\setlength{\parindent}{0pt}
\setlength{\parskip}{5pt}
\oddsidemargin 62pt
\evensidemargin 62pt
\textwidth 345pt
\headheight 14pt

\newcommand{\license}{\excludecomment}

\newcommand{\acknowledgement}{\excludecomment}

\renewcommand{\tag}{\excludecomment}
\newcommand{\xmInlineMathStyle}{\displaystyle}
\ifonline
  \everymath{\displaystyle}
\else
  \everymath{\xmInlineMathStyle}
\fi
\let\prelim\lim
\newcommand{\xmLimitStyle}{\displaystyle}
\ifonline
  \renewcommand{\lim}{\displaystyle\prelim}
\else
  \renewcommand{\lim}{\xmLimitStyle\prelim}
\fi
%% BLOAT REVIEW B11 [KEEP]: The theorem hooks add code but retain native amsthm behavior rather than rebuilding environments. These are intentional styling APIs, not redundant defaults; evaluate API granularity separately from correctness.
%% Preserve amsthm's definition-style semantics, including numbered and
%% unnumbered environments, optional notes, references and list handling.
%% Only the PDF style is changed; the HTML adapter retains definition style.
\newcommand{\xmTheoremBodyStyle}[1]{\normalfont}
\newcommand{\xmTheoremHeadingStyle}[1]{\bfseries}
\newcommand{\xmTheoremNoteStyle}[1]{\fontseries\mddefault\upshape}
\newcommand{\xmTheoremHeadingPunctuation}[1]{.}
\newcommand{\xmTheoremHeadingGap}[1]{5\p@ plus\p@ minus\p@}
\newcommand{\xmTheoremBeforeSkip}[1]{\topsep}
\newcommand{\xmTheoremAfterSkip}[1]{\thm@preskip}
\newcommand{\xmTheoremHeadingFormat}[4]{\thmhead@plain{#2}{#3}{#4}}
\def\th@xmdefinition{%
  \edef\xm@theoremRole{\@currenvir}%
  \xmTheoremBodyStyle{\xm@theoremRole}%
  \thm@headfont{\xmTheoremHeadingStyle{\xm@theoremRole}}%
  \thm@notefont{\xmTheoremNoteStyle{\xm@theoremRole}}%
  \thm@headpunct{\xmTheoremHeadingPunctuation{\xm@theoremRole}}%
  \thm@headsep\xmTheoremHeadingGap{\xm@theoremRole}\relax
  \thm@preskip\xmTheoremBeforeSkip{\xm@theoremRole}\relax
  \thm@postskip\xmTheoremAfterSkip{\xm@theoremRole}\relax
  \def\thmhead##1##2##3{\xmTheoremHeadingFormat{\xm@theoremRole}{##1}{##2}{##3}}%
}
\ifonline
  \theoremstyle{definition}%
\else
  \theoremstyle{xmdefinition}%
\fi


      \newtheorem{theorem}{\GetTranslation{Theorem}}

      \newtheorem{algorithm}{\GetTranslation{Algorithm}}

      \newtheorem{axiom}{\GetTranslation{Axiom}}

      \newtheorem{claim}{\GetTranslation{Claim}}

      \newtheorem{conclusion}{\GetTranslation{Conclusion}}

      \newtheorem{condition}{\GetTranslation{Condition}}

      \newtheorem{conjecture}{\GetTranslation{Conjecture}}

      \newtheorem{corollary}{\GetTranslation{Corollary}}

      \newtheorem{criterion}{\GetTranslation{Criterion}}

      \newtheorem{definition}{\GetTranslation{Definition}}

      \newtheorem{example}{\GetTranslation{Example}}

      \newtheorem*{explanation}{\GetTranslation{Explanation}}

      \newtheorem{fact}{\GetTranslation{Fact}}

      \newtheorem{lemma}{\GetTranslation{Lemma}}

      \newtheorem{formula}{\GetTranslation{Formula}}

      \newtheorem{idea}{\GetTranslation{Idea}}

      \newtheorem{notation}{\GetTranslation{Notation}}

      \newtheorem{model}{\GetTranslation{Model}}

      \newtheorem{observation}{\GetTranslation{Observation}}

      \newtheorem{proposition}{\GetTranslation{Proposition}}

      \newtheorem{paradox}{\GetTranslation{Paradox}}

      \newtheorem{procedure}{\GetTranslation{Procedure}}

      \newtheorem{remark}{\GetTranslation{Remark}}

      \newtheorem{summary}{\GetTranslation{Summary}}

      \newtheorem{template}{\GetTranslation{Template}}

      \newtheorem{warning}{\GetTranslation{Warning}}
\renewcommand{\theenumi}{\textup{(\alph{enumi})}}
\renewcommand{\labelenumi}{\theenumi}
\renewcommand{\theenumii}{\textup{(\roman{enumii})}}
\renewcommand{\labelenumii}{\theenumii}
\renewcommand{\qedsymbol}{$\blacksquare$}
\newcommand{\xmProofLabelFormat}[1]{\itshape \bfseries #1{}\hspace{2ex}}
\renewenvironment{proof}[1][\proofname]
  {\begin{trivlist}\item[\hskip \labelsep \xmProofLabelFormat{#1}]}
{\qed\end{trivlist}}


\newcommand{\xmPromptBodyFormat}{\color{gray!50!black}}
% HTML prompts are transparent; the PDF renderer uses the ordinary feature switches.
\ifonline
        \newenvironment{prompt}{}{}
\else
\newcommand{\xm@promptVisibleBegin}{\bgroup\ifxmStylePrompts\xmPromptBodyFormat\fi}
\newcommand{\xm@promptVisibleEnd}{\egroup}
\newcommand{\xm@promptHiddenBegin}{\Collect@Body\@gobble}
\newcommand{\xm@promptHiddenEnd}{\ignorespacesafterend}
\newenvironment{prompt}{%
  \ifxmShowPrompts
    \let\xm@promptBegin\xm@promptVisibleBegin
    \let\xm@promptEnd\xm@promptVisibleEnd
  \else
    \let\xm@promptBegin\xm@promptHiddenBegin
    \let\xm@promptEnd\xm@promptHiddenEnd
  \fi
  \xm@promptBegin
}{\xm@promptEnd}
\fi
\newcommand{\xmHtmlOnlyBodyFormat}{\color{red!50!black}}
\ifonline
\newenvironment{onlyPdf}{\setbox0\vbox\bgroup}{\egroup}
\newenvironment{onlyHtml}{\bgroup}{\egroup}
\newenvironment{onlineOnly}{\bgroup}{\egroup}
\else
\newenvironment{onlyPdf}{\bgroup}{\egroup}
  \ifdefined\xmPrintHtmlOnlyAlsoInPdf
    \xmShowHtmlOnlyInPdftrue
  \fi
%% BLOAT REVIEW B12 [SIMPLIFY]: Both onlyHtml/onlineOnly PDF start paths have the same end group. A conditional can select and finish before opening the group/box, without three named begin helpers, provided TeX's conditional and grouping behavior and hidden-body side effects remain unchanged.
  \newcommand{\xm@htmlOnlyVisibleBegin}{\bgroup\xmHtmlOnlyBodyFormat}
  \newcommand{\xm@htmlOnlyHiddenBegin}{\setbox0\vbox\bgroup}
  \newcommand{\xm@htmlOnlyEnvBegin}{%
    \ifxmShowHtmlOnlyInPdf
      \let\xm@htmlOnlyBegin\xm@htmlOnlyVisibleBegin
    \else
      \let\xm@htmlOnlyBegin\xm@htmlOnlyHiddenBegin
    \fi
    \xm@htmlOnlyBegin
  }
  \newenvironment{onlyHtml}{\xm@htmlOnlyEnvBegin}{\egroup}
  \newenvironment{onlineOnly}{\xm@htmlOnlyEnvBegin}{\egroup}
\fi


\ifonline
\newcommand{\pdfOnly}[1]{}
\newcommand{\htmlOnly}[1]{#1}
\else
  \newcommand{\pdfOnly}[1]{#1}
  \newcommand{\htmlOnly}[1]{%
    \ifxmShowHtmlOnlyInPdf
      \expandafter\@firstofone
    \else
      \expandafter\@gobble
    \fi
    {\bgroup\xmHtmlOnlyBodyFormat#1\egroup}%
  }
\fi

%% BLOAT REVIEW B13 [CHECK]: ifonlineTF currently concatenates htmlOnly and pdfOnly rather than choosing strictly one branch. With xmShowHtmlOnlyInPdf enabled it executes both in PDF. Keep the public API, but decide whether this is intended before consolidating online predicates.
\providecommand{\ifonlineTF}[2]{\htmlOnly{#1}\pdfOnly{#2}}
\newcommand{\preOutcomeLine}{\item }
\newcommand{\postOutcomeLine}{}
\newcommand{\preOutcomeBlock}{After completing this content, students should be able to: \begin{itemize}}
\newcommand{\postOutcomeBlock}{\end{itemize} So go forth and learn!}

\newcommand{\outcomeHeader}{Goals for this Section}
% REVIEW OLD: \ifonline
% REVIEW OLD:   \let\xm@outcomeHtmlOnly\@firstofone
% REVIEW OLD: \else
% REVIEW OLD:   \let\xm@outcomeHtmlOnly\@gobble
% REVIEW OLD: \fi
% REVIEW OLD: \xm@outcomeHtmlOnly{
% REVIEW OLD:   \newcommand{\outcomeBlock}{\ifvmode\IgnorePar\fi\EndP\HCode{<div class="outcomeHead">} \outcomeHeader \ifvmode\IgnorePar\fi\EndP\HCode{</div>} \ifvmode\IgnorePar\fi\EndP\HCode{<div class="outcomeContent">}}
% REVIEW OLD: }
% HTML adapter replaces these rendering hooks. Keep the existing HTML
% outcomeBlock customization point available before the author preamble.
\newcommand{\xm@outcomeBegin}{}
\newcommand{\xm@outcomeEnd}{}
\ifonline
  \providecommand{\outcomeBlock}{\xm@outcomeHtmlBegin}
\fi

\newwrite\outcomefile
\immediate\openout\outcomefile=\jobname.oc
\newcommand{\outcome}[1]{%
  \immediate\write\outcomefile{\expandafter\unexpanded\expandafter{\preOutcomeLine #1} \expandafter\unexpanded\expandafter{\postOutcomeLine}}
}

%% BLOAT REVIEW B14 [DUPLICATE]: The two successful outcome file lookup branches duplicate the same five rendering operations. Extract one renderer taking the found path; preserve lookup precedence and closeout behavior. Separately investigate whether jobname versus currfile naming is correct for combined books.
% REVIEW OLD: \newcommand{\displayOutcomes}[1][]{%
% REVIEW OLD:   \immediate\closeout\outcomefile
% REVIEW OLD:   \ifxmShowLearningOutcomes
% REVIEW OLD:   \IfFileExists{\currfiledir\currfilebase.oc}{
% REVIEW OLD:     \xm@outcomeHtmlOnly{\outcomeBlock}
% REVIEW OLD:       \expandafter\preOutcomeBlock
% REVIEW OLD:       \input{\currfiledir\currfilebase.oc}
% REVIEW OLD:       \postOutcomeBlock
% REVIEW OLD:       \xm@outcomeHtmlOnly{\ifvmode\IgnorePar\fi\EndP\HCode{</div>}}
% REVIEW OLD:     }
% REVIEW OLD:     {
% REVIEW OLD:     \IfFileExists{\currfilebase.oc}{
% REVIEW OLD:       \xm@outcomeHtmlOnly{\outcomeBlock}
% REVIEW OLD:         \expandafter\preOutcomeBlock
% REVIEW OLD:         \input{\currfilebase.oc}
% REVIEW OLD:         \postOutcomeBlock
% REVIEW OLD:         \xm@outcomeHtmlOnly{\ifvmode\IgnorePar\fi\EndP\HCode{</div>}}
% REVIEW OLD:       }
% REVIEW OLD:       {
% REVIEW OLD:         No outcome file found.
% REVIEW OLD:       }
% REVIEW OLD:     }
% REVIEW OLD:   \fi
% REVIEW OLD:   }
\newcommand{\xm@renderOutcomes}[1]{%
  \xm@outcomeBegin
  \expandafter\preOutcomeBlock
  \input{#1}%
  \postOutcomeBlock
  \xm@outcomeEnd
}
\newcommand{\displayOutcomes}[1][]{%
  \immediate\closeout\outcomefile
  \ifxmShowLearningOutcomes
    \IfFileExists{\currfiledir\currfilebase.oc}%
      {\xm@renderOutcomes{\currfiledir\currfilebase.oc}}%
      {\IfFileExists{\currfilebase.oc}%
        {\xm@renderOutcomes{\currfilebase.oc}}%
        {No outcome file found.}}%
  \fi
}

%% BLOAT REVIEW B15 [CHECK]: hang has no active call in this class; hung is still used by instructor blocks. Check authored use of hang before retiring it. Do not delete multido simply because one decoration may be unused.
%% REVIEW PROPOSAL G — No call to hang found in class or inspected adapters; hung remains used by instructor notes.
% REVIEW OLD: \newcommand{\hang}{% top theorem decoration
% REVIEW OLD:   \begingroup%
% REVIEW OLD:   \setlength{\unitlength}{.005\linewidth}% \linewidth/200
% REVIEW OLD: \begin{picture}(0,0)(1.5,0)%
% REVIEW OLD:   \linethickness{1pt} \color{black!50}%
% REVIEW OLD:   \put(-3,2){\line(1,0){206}}% Top line
% REVIEW OLD:   \multido{\iA=2+-1,\iB=50+-10}{5}{% Top hangs
% REVIEW OLD: \color{black!\iB}%
% REVIEW OLD: \put(-3,\iA){\line(0,-1){1}}% Top left hang
% REVIEW OLD:   }%
% REVIEW OLD: \end{picture}%
% REVIEW OLD:   \endgroup%
% REVIEW OLD: }%
%% Proposed replacement:
% Retire the unused top decoration; keep the bottom decoration and multido.
\newcommand{\hung}{% bottom theorem decoration
  \nobreak
  \begingroup%
\setlength{\unitlength}{.005\linewidth}% \linewidth/200
\begin{picture}(0,0)(1.5,0)%
  \linethickness{1pt} \color{black!50}%
  \put(60,0){\line(1,0){143}}% Bottom line
  \multido{\iA=0+1,\iB=50+-10}{5}{% Bottom hangs
\color{black!\iB}%
\put(203,\iA){\line(0,1){1}}% Bottom right hang
\put(\iB,0){\line(60,0){10}}% Left fade out
  }%
\end{picture}%
  \endgroup%
}%
%% BLOAT REVIEW B16 [SIMPLIFY]: There are two implementations of hierarchical number traversal: readProblemNumber and beginAnswerProblem below. Consider one pure numeric identifier routine shared by both; retain historical visible label glue and legacy problemNumber overrides, which must not advance counters during collection.
\MakeCounter{Iteration@probCnt}
\MakeCounter{problem}
%% Shared counter primitives for the two backend adapters. Preserve the
%% historical spaces emitted when a depth counter is first created.
%% BLOAT REVIEW B17 [CHECK]: newcounter initializes its value to zero, so the explicit setcounter immediately after creation is a candidate for removal. Existing regression comment warns about emitted spaces; keep exact visible glue and verify PDF/HTML numbering.
\def\xm@ensureProblemDepthCounter{%
\ifcsname c@depth\Roman{problem@Depth}Count\endcsname%
\else
\expandafter\newcounter{depth\Roman{problem@Depth}Count}
\expandafter\setcounter{depth\Roman{problem@Depth}Count}{0}
\fi
}
\def\xm@stepProblemNumber{\expandafter\stepcounter{depth\Roman{problem@Depth}Count} }
\def\xm@enterProblemDepth{\stepcounter{problem@Depth}}
%% BLOAT REVIEW B18 [SIMPLIFY]: leaveProblemDepth increments depth, resets the child counter if positive, then subtracts two. Consider computing the child depth once or using a direct child-reset helper. The existence guard is necessary; positive-only reset may preserve negative values, so verify that invariant before dropping the value test.
\def\xm@leaveProblemDepth{%
\stepcounter{problem@Depth}
\ifcsname c@depth\Roman{problem@Depth}Count\endcsname
\expandafter\ifnum\expandafter\value{depth\Roman{problem@Depth}Count}>0
\expandafter\setcounter{depth\Roman{problem@Depth}Count}{0}
\fi
\fi
\addtocounter{problem@Depth}{-2}%
}
%% PDF label processing keeps the historical glue in the label box.
\def\xm@advanceProblemNumber{ \xm@ensureProblemDepthCounter\par\xm@stepProblemNumber}
\def\xm@readProblemNumber{\arabic{depthICount}%

\forloop{Iteration@probCnt}{2}{\arabic{Iteration@probCnt} < \numexpr \value{problem@Depth} + 1 \relax}{%
.\expandafter\arabic{depth\Roman{Iteration@probCnt}Count}%
}
}
%% Legacy direct calls still advance the counter. The default label
%% processor advances independently of the number formatting hook.
\newcommand{\problemNumber}{\xm@advanceProblemNumber\xm@readProblemNumber}
\let\xm@legacyProblemNumber\problemNumber
\newcommand{\xmProblemLabelFormat}[1]{\GetTranslation{#1} }
\newcommand{\xmProblemNumberFormat}[1]{#1}
\newcommand{\xmProblemHeadingStyle}{\sffamily\bfseries}
\newcommand{\xmProblemBodyFormat}{\slshape}
\newcommand{\xmProblemListBegin}{\begin{trivlist}}
\newcommand{\xmProblemListEnd}{\end{trivlist}}
\def\xm@processProblemNumber{%
\ifx\problemNumber\xm@legacyProblemNumber
\xm@advanceProblemNumber\xmProblemNumberFormat{\xm@readProblemNumber}%
\else
\problemNumber
\fi
}
%%%%%% Configure various problem environment commands
%% BLOAT REVIEW B19 [DUPLICATE]: This is the sole Make@Counter call in the class; migrate to MakeCounter if B10 is accepted.
\Make@Counter{problem@Depth}
%% Optional appendix integration points. Inert without ximera-answers.sty.
\def\xm@setAnswerLocation#1{}
\def\xm@beginAnswerProblem{}
\def\xm@excludeAnswerScope{}
%%%% Configure environments start content
\newcommand{\problemEnvironmentStart}[2]{%
\xm@enterProblemDepth%
%% BLOAT REVIEW B20 [CHECK]: spaceatend is assigned but never read anywhere in this class. Audit external uses; the optional 2in problem argument may be an old spacing feature. Preserve accepted syntax if removing the unused assignment/parameter internally.
% REVIEW G: no reader found in generated class, HTML adapters or indexed author examples.
% \def\spaceatend{#1}%
% Retain the accepted problem environment argument; only remove dead assignment.
\xmProblemListBegin%
\item[\hskip\labelsep\xmProblemHeadingStyle\xmProblemLabelFormat{#2}\xm@processProblemNumber%
]%
\xm@beginAnswerProblem%
\xmProblemBodyFormat
}
%%%%% Configure environments end content %%%%%%
\newcommand{\problemEnvironmentEnd}{%This configures all the end content for a problem.
\xm@leaveProblemDepth
\ifxmBreakAfterProblem
\newpage
\fi
\xmProblemListEnd
}
%% Add a simple command that handles all the problem creation aspects:
\newcommand{\createProblemEnv}[2]{% This is a nice command to define a new problem-like environment for a content-author.
\newenvironment{#1}[1][2in]%
{%Env start code
\problemEnvironmentStart{#1}{#2}
}
{%Env end code
\problemEnvironmentEnd
}
}

%%%% Now populate the old environment names

\createProblemEnv{problem}{Problem}
\createProblemEnv{exercise}{Exercise}
\createProblemEnv{exploration}{Exploration}
\createProblemEnv{question}{Question}
% Nested PDF frames removed from review class; source module retained and excluded from docstrip.
%% Paired list layout hooks for the visible auxiliary blocks. The online
%% instructor and solution adapters still use their original trivlists.
% REVIEW D: leave theorem/problem declarations and .4ht ConfigureEnv tags
% unchanged; this helper shares mechanics only, not HTML identity or labels.
\newcommand{\xmBlockListBegin}[1]{\begin{trivlist}}
\newcommand{\xmBlockListEnd}[1]{\end{trivlist}}
\def\xm@beginStyledBlock#1{%
  \ifonline
    \begin{trivlist}%
  \else
    \xmBlockListBegin{#1}%
  \fi
}
\def\xm@endStyledBlock#1{%
  \ifonline
    \end{trivlist}%
  \else
    \xmBlockListEnd{#1}%
  \fi
}
%% BLOAT REVIEW B23 [CHECK]: hintLevel is initialized to zero by newcounter and never read in this class, although increment/decrement remain. Search authored content and HTML adapters before removing the counter or trackHintDepth state. The tracking decision is made at class load, not dynamically.
% REVIEW G: no production reader found in inspected adapters; the current
% block-visibility regression explicitly checks that depth returns to zero.
% Keep the counter for this review rather than silently invalidating that test.
\newcounter{hintLevel}
% \setcounter{hintLevel}{0} % newcounter already initializes it.
\newcommand{\xmHintLabelFormat}{\small\slshape\bfseries \GetTranslation{Hint}:\hspace{2ex}}
\newcommand{\xmHintBodyFormat}{\small\slshape}
%% REVIEW PROPOSAL D — Shared auxiliary block mechanics; preserve visible item, role, body style, end spacing and hidden-body execution.
% REVIEW OLD: \newcommand{\xm@hintVisibleEnd}{\xm@endStyledBlock{hint}}
% REVIEW OLD: \newcommand{\xm@hintHiddenEnd}{\egroup\ignorespacesafterend}
%% REVIEW PROPOSAL C — Hint-depth tracking now selected by class option preset, not legacy hints flag.
% REVIEW OLD: \newif\ifxm@trackHintDepth
% REVIEW OLD: \xm@trackHintDepthtrue
% REVIEW OLD: \ifhints\xm@trackHintDepthfalse\fi
%% Proposed replacement:
% Tracking switch declared with feature defaults above.
% REVIEW OLD: \newenvironment{hint}{
% REVIEW OLD:   \xm@excludeAnswerScope%
% REVIEW OLD:   \ifxmShowHints
% REVIEW OLD:     \let\xm@hintEnd\xm@hintVisibleEnd
% REVIEW OLD:     \xm@beginStyledBlock{hint}\item[\hskip \labelsep\xmHintLabelFormat]
% REVIEW OLD:     \xmHintBodyFormat
% REVIEW OLD:   \else
% REVIEW OLD:     \let\xm@hintEnd\xm@hintHiddenEnd
% REVIEW OLD:     \setbox0\vbox\bgroup
% REVIEW OLD:   \fi
% REVIEW OLD:   \ifxm@trackHintDepth\stepcounter{hintLevel} \fi
% REVIEW OLD: }{
% REVIEW OLD:   \xm@hintEnd
% REVIEW OLD:   \ifxm@trackHintDepth\addtocounter{hintLevel}{-1} \fi
% REVIEW OLD: }
%% Proposed replacement:
% The enclosing environment group owns the end action; hidden box and
% nested environments must not overwrite their parent's end action.
\newcommand{\xm@visibleAuxBlock}[4]{%
  \def\xm@auxEnd{\xm@endStyledBlock{#1}#4}%
  \xm@beginStyledBlock{#1}%
  #2%
  #3%
}
\newcommand{\xm@hiddenAuxBlock}[1]{%
  \def\xm@auxEnd{\egroup#1}%
  \setbox0\vbox\bgroup
}
\newenvironment{hint}{%
  \xm@excludeAnswerScope%
  \ifxmShowHints
    \xm@visibleAuxBlock{hint}{\item[\hskip \labelsep\xmHintLabelFormat]}{\xmHintBodyFormat}{}%
  \else
    \xm@hiddenAuxBlock{\ignorespacesafterend}%
  \fi
  \ifxm@trackHintDepth\stepcounter{hintLevel} \fi
}{%
  \xm@auxEnd
  \ifxm@trackHintDepth\addtocounter{hintLevel}{-1} \fi
}

\let\abstract\relax
\let\endabstract\relax
\NewEnviron{abstract}{\protected@xdef\theabstract{\BODY}}
\let\@author\@empty
%% BLOAT REVIEW B24 [CHECK]: @emptyauthor is assigned but not read in this class. Check external dependencies. The initial defaultAuthor snapshot is also overwritten at end of class after preamble/printstyle loading; do not remove the final snapshot or local author isolation.
% REVIEW G: unused author snapshot; actual default author is captured separately.
% \let\@emptyauthor\@author
\def\author#1{\gdef\@author{#1}}
%% Collection author inheritance is handled by grouped inclusion in xourse.cls.
% REVIEW OLD: \let\xm@defaultAuthor\@author
% REVIEW OLD: \newcommand{\xm@setLocalAuthor}[1]{\def\@author{#1}}
% REVIEW OLD: \newcommand{\xm@beginActivityAuthor}{%
% REVIEW OLD:   \let\@author\xm@defaultAuthor
% REVIEW OLD:   \let\author\xm@setLocalAuthor
% REVIEW OLD: }
\newcommand{\xmAuthorAttributionFormat}[1]{Author(s):~#1}
\newcommand{\xm@printAuthorAttribution}{%
  \pdfOnly{%
    \ifxmShowAuthorAttribution
      \ifx\@author\@empty\else
        \insert\footins{%
          \reset@font\footnotesize
          \interlinepenalty\interfootnotelinepenalty
          \splittopskip\footnotesep
          \splitmaxdepth\dp\strutbox\floatingpenalty\@MM
          \hsize\columnwidth\@parboxrestore
          \color@begingroup
          \noindent\rule\z@\footnotesep\xmAuthorAttributionFormat{\@author}%
          \@finalstrut\strutbox\par
          \color@endgroup
        }%
      \fi
    \fi
  }%
}
\def\and{and }

\let\title\relax
\newcommand{\title}[1][]{{\protected@xdef\@pretitle{#1}}\protected@xdef\@title}

\title{}

\newcounter{titlenumber}
\renewcommand{\thetitlenumber}{\arabic{titlenumber}}
\setcounter{titlenumber}{0}

%% Page marks are evaluated at shipout, retaining the legacy numbering flag.
\newcommand{\xmRunningTitleFormat}[3]{\textsl{#1#2#3}}
\newcommand{\xmRunningPageFormat}[1]{#1}
\def\xm@runningTitle{%
  \ifxmShowActivityNumbers
    \xmRunningTitleFormat{\thetitlenumber}{\hspace{1em}}{\@title}%
  \else
    \xmRunningTitleFormat{}{}{\@title}%
  \fi
}
\newpagestyle{main}{
\sethead[\xm@runningTitle][][] % even
{}{}{\xm@runningTitle} % odd
\setfoot[\xmRunningPageFormat{\thepage}][][] % even
{}{}{\xmRunningPageFormat{\thepage}} % odd
}
\pagestyle{main}
%% Define book-specific presentation hooks before the shared preamble and
%% automatic printstyle are loaded. Xourse owns the semantic operations.
\def\xmBookTitleFormat#1#2#3{%
\begin{center}
~\\ %puts space at top of page to move title down.
\vskip .25\textheight
\hrulefill\\
\vskip 1em
\bfseries{\Huge #1} \\
\hrulefill\\
\vskip 3em
{\Large #2}
\vskip 2em
{\large #3}
\end{center}
}
%% Called only when the feature requests continuous activity layout.
\def\xmBetweenActivities{\par\vspace{\topsep}}
\def\xmPracticePathFormat#1{\texttt{\detokenize{#1}}}
%% Title renderers accept metadata and a number, not counter/ToC operations.
\newcommand{\xmActivityPretitleFormat}[1]{{\flushleft\large\bfseries #1\par\vspace{-1em}}}
\newcommand{\xmActivityTitleFormat}[3]{{\flushleft\LARGE\bfseries {#1}{#2}#3 \par }}
%% BLOAT REVIEW B25 [SIMPLIFY]: Chapter and section pretitle renderers currently have identical definitions; consider delegating to one shared default while preserving both public customization points and independent overrides.
\newcommand{\xmChapterPretitleFormat}[1]{{\flushleft\small\sffamily\bfseries#1\par\vspace{-1.5em}}}
\newcommand{\xmChapterTitleFormat}[2]{{\flushleft\LARGE\sffamily\bfseries#1\hspace{1em}#2 \par }}
\newcommand{\xmSectionPretitleFormat}[1]{{\flushleft\small\sffamily\bfseries#1\par\vspace{-1.5em}}}
\newcommand{\xmSectionTitleFormat}[2]{{\flushleft\Large\sffamily\bfseries#1\hspace{1em}#2 \par}}
\newcommand{\xmTitleAbstractFormat}[1]{\vskip .6em\noindent\textit#1}
\newcommand{\xmAfterTitleAbstract}{\par\vspace{2em}}
\newcommand{\xmActivityToCFormat}[2]{\if\relax\detokenize{#1}\relax#2\else#1~#2\fi}
\newcommand{\xmChapterToCFormat}[2]{\textbf{#1\hspace{1em}#2}}
\newcommand{\xmSectionToCFormat}[2]{#1\hspace{1em}#2}
%% Practice inclusion is a semantic role independent of the inherited
%% chapter/section title counter policy. The default renderer is unchanged.
% REVIEW OLD: \newif\ifxm@insidePractice
% REVIEW OLD: \xm@insidePracticefalse% Track whether the current inclusion is practice. Default: not inside practice.
% REVIEW OLD: \newcommand{\xmPracticeTitleFormat}[4]{#4}
% REVIEW OLD: \def\xm@renderRoleTitle#1#2#3#4{%
% REVIEW OLD:   \ifxm@insidePractice
% REVIEW OLD:     \xmPracticeTitleFormat{#1}{#2}{#3}{#4}%
% REVIEW OLD:   \else
% REVIEW OLD:     #4%
% REVIEW OLD:   \fi
% REVIEW OLD: }
\newcommand{\xmPracticeTitleFormat}[4]{#4}
% Default title renderer; xourse locally selects practice rendering when needed.
\def\xm@renderRoleTitle#1#2#3#4{#4}
%% BLOAT REVIEW B26 [SIMPLIFY]: Activity/chapter/section processors share pretitle, title, abstract spacing, ToC and location responsibilities. Extract shared operations only where counter resets, grouping, author behavior, and heading rebinding match. The pending explicit-book-structure work is a good reason not to over-refactor title semantics here.
\def\xm@processActivityTitle{%
  \addtocounter{titlenumber}{1}%
  \xm@setAnswerLocation{\thetitlenumber}%
  \xmActivityPretitleFormat{\@pretitle}\space
  \ifxmShowActivityNumbers
    \xm@renderRoleTitle{activity}{\thetitlenumber}{\@title}{\xmActivityTitleFormat{\thetitlenumber}{\hspace{1em}}{\@title}}%
  \else
    \xm@renderRoleTitle{activity}{}{\@title}{\xmActivityTitleFormat{}{\hspace{0em}}{\@title}}%
  \fi\space
  \phantomsection%
  \ifxmShowActivityNumbers\addcontentsline{toc}{section}{\xmActivityToCFormat{\thetitlenumber}{\@title}}\else\addcontentsline{toc}{section}{\xmActivityToCFormat{}{\@title}}\fi
  \xmTitleAbstractFormat{\theabstract}\setcounter{problem}{0}\setcounter{section}{0}\setcounter{subsection}{0}\xmAfterTitleAbstract
  \xm@printAuthorAttribution
  \aftergroup\@afterindentfalse
  \aftergroup\@afterheading}
\def\xm@processChapterTitle{%
  \addtocounter{titlenumber}{1}%
  \xm@setAnswerLocation{\thetitlenumber}%
  \xmChapterPretitleFormat{\@pretitle}%
  \xm@renderRoleTitle{chapter}{\thetitlenumber}{\@title}{\xmChapterTitleFormat{\thetitlenumber}{\@title}}%
  {\xmTitleAbstractFormat{\theabstract}\setcounter{problem}{0}\setcounter{section}{0}}%
  \xmAfterTitleAbstract
  \phantomsection\addcontentsline{toc}{section}{\xmChapterToCFormat{\thetitlenumber}{\@title}}%
}
%% Named heading implementations, installed at the historical section-title boundary.
\newcommand{\xmSectionRoleHeadingStyle}{\normalfont\large\bfseries}
\newcommand{\xmSectionRoleSubheadingStyle}{\normalfont\normalsize\bfseries}
\def\xm@sectionRoleSection{\@startsection{subsection}{2}{\z@}%
                                       {-3.25ex\@plus -1ex \@minus -.2ex}%
                                       {1.5ex \@plus .2ex}%
                                       {\xmSectionRoleHeadingStyle}}
\def\xm@sectionRoleSubsection{\@startsection{subsubsection}{3}{\z@}%
                                          {-3.25ex\@plus -1ex \@minus -.2ex}%
                                          {1.5ex \@plus .2ex}%
                                          {\xmSectionRoleSubheadingStyle}}
\def\xm@processSectionTitle{%
  \addtocounter{section}{1}
  \setcounter{sectiontitlenumber}{\value{section}}
  \xm@setAnswerLocation{\thetitlenumber.\thesectiontitlenumber}%
  \xmSectionPretitleFormat{\@pretitle}%
  \xm@renderRoleTitle{section}{\thetitlenumber.\thesectiontitlenumber}{\@title}{\xmSectionTitleFormat{\thetitlenumber.\thesectiontitlenumber}{\@title}}%
  {\xmTitleAbstractFormat{\theabstract}\setcounter{subsection}{0}}%
  \xmAfterTitleAbstract
  \phantomsection\addcontentsline{toc}{section}{\xmSectionToCFormat{\thetitlenumber.\thesectiontitlenumber}{\@title}}%
  \let\section\xm@sectionRoleSection
  \let\subsection\xm@sectionRoleSubsection
}
%% The public command dispatches to the selected role. A role selection also
%% restores the dispatcher if an author or the book cover replaced maketitle,
%% as the legacy chapterstyle/sectionstyle commands did.
\let\xm@titleProcessor\xm@processActivityTitle
\def\xm@dispatchTitle{\xm@titleProcessor}
\let\maketitle\xm@dispatchTitle
%% BLOAT REVIEW B27 [REMOVE?]: The ifx check only avoids assigning maketitle to the dispatcher when it already has that meaning. An unconditional let is simpler and normally equivalent in the same scope; verify local/global grouping and legacy author overrides.
\def\xm@selectTitleProcessor#1{%
  \let\xm@titleProcessor#1%
  \ifx\maketitle\xm@dispatchTitle\else\let\maketitle\xm@dispatchTitle\fi
}

%% BLOAT REVIEW B28 [CHECK]: This conditional secnumdepth assignment is unconditionally overwritten by setcounter{secnumdepth}{2} below before author content. Decide which behavior was intended; removing dead setup preserves current behavior, while removing the later assignment changes numbering.
\ifxmUseActivitySectionNumbers
\setcounter{secnumdepth}{2}
\else
\setcounter{secnumdepth}{-2}
\fi
\let\xm@baseThesection\thesection
\let\xm@baseThesubsection\thesubsection
\renewcommand{\thesection}{\ifxmUseActivitySectionNumbers\arabic{titlenumber}.\arabic{section}\else\xm@baseThesection\fi}
\renewcommand{\thesubsection}{\ifxmUseActivitySectionNumbers\arabic{titlenumber}.\arabic{section}.\arabic{subsection}\else\xm@baseThesubsection\fi}

\def\activitystyle{}
\newcounter{sectiontitlenumber}
\setcounter{secnumdepth}{2}
\setcounter{tocdepth}{2}
\newcommand\chapterstyle{%
  \def\activitystyle{activity-chapter}
  \xm@selectTitleProcessor\xm@processChapterTitle
}
\newcommand\sectionstyle{%
  \def\activitystyle{activity-section}
  \xm@selectTitleProcessor\xm@processSectionTitle
}

%% BLOAT REVIEW B29 [REMOVE?]: The else branch of the tikzexport chapterstyle/sectionstyle adapter is empty. Remove the empty else, not the adapter.
%% REVIEW PROPOSAL C/B — Preserve export title role strings; independent switch replaces overloaded TikZ flag.
% REVIEW OLD: \iftikzexport%% allows xake to handle \chapterstyle and \sectionstye
% REVIEW OLD: \renewcommand\chapterstyle{\def\activitystyle{chapter}}
% REVIEW OLD: \renewcommand\sectionstyle{\def\activitystyle{section}}
% REVIEW OLD: \else
% REVIEW OLD: \fi
%% Proposed replacement:
% The same export preset selects the role strings; no separate mirrored switch.
\ifxm@exportRequested
  \renewcommand\chapterstyle{\def\activitystyle{chapter}}
  \renewcommand\sectionstyle{\def\activitystyle{section}}
\fi

\providecommand{\xmDefaultGraphicsPath}{/xmPictures}
\graphicspath{  %% When looking for images,
{./}            %% look here first,
{.\xmDefaultGraphicsPath/}   %% then look for a pictures folder,
{..\xmDefaultGraphicsPath/}   %% then look for a pictures folder,
{../..\xmDefaultGraphicsPath/}   %% then look for a pictures folder,
{../../..\xmDefaultGraphicsPath/}   %% then look for a pictures folder,
}
\newcommand{\xmDefaultImageWidth}{3in}
\newcommand{\xmImageFormat}[2]{\begin{center}\resizebox{#1}{!}{#2}\end{center}}
\NewEnviron{image}[1][\xmDefaultImageWidth]{%
  \xmImageFormat{#1}{\BODY}%
}
\newcommand{\alt}[1]{}       %% Deprecated

%% BLOAT REVIEW B30 [POLICY]: Legacy xmaltprint existence and xmShowPrintedAltText are two gates for the same output. Consolidate only after deciding whether undefining xmaltprint must remain supported; similar issue for link footnotes below.
\providecommand\xmaltprint{}
%% use \undef\xmaltprint to NOT have \xmalt output in the PDF
\newcommand{\xmPrintedAltTextFormat}[1]{{\footnotesize\color{gray}Alt text: #1}}
\newcommand{\xmalt}[1]{%     %% see infra for HTML implementation;  2026, J. Kuan
  \ifxmShowPrintedAltText
    \ifdefined\xmaltprint%
      \xmPrintedAltTextFormat{#1}%
    \fi%
  \fi%
}


%% BLOAT REVIEW B31 [SIMPLIFY]: Six verbatim environments duplicate their literal HTML defaults and PDF key-based defaults. A helper or shared key table might reduce repetition, but FancyVerb scanning, star/optional keys and MathJax/TeX4ht serialization must remain identical. Do not simply wrap verbatim in a body-collecting macro.
%% A FancyVerb key expands the public per-environment key list at entry.
%% Keep the native scanner, starred variant and optional user keys intact.
\define@key{FV}{xmListingOptions}{%
  \expandafter\let\expandafter\xm@listingOptions\csname xm#1ListingOptions\endcsname
  \expandafter\fvset\expandafter{\xm@listingOptions}%
}
\newcommand{\xmJavaScriptListingOptions}{numbers=left,frame=lines,label=JavaScript,labelposition=topline}
\ifonline
\DefineVerbatimEnvironment{javascript}{Verbatim}{numbers=left,frame=lines,label=JavaScript,labelposition=topline}
\else
\DefineVerbatimEnvironment{javascript}{Verbatim}{xmListingOptions=JavaScript}
\fi


\newcommand{\xmInlineJavaScriptFormat}[1]{\mbox{\texttt{\detokenize{#1}}}}
\def\js#1{\xmInlineJavaScriptFormat{#1}}


\define@key{interactive}{id}{\def\interactive@id{#1}}
\setkeys{interactive}{id=}
%% Generic printed web-resource presentation receives the resource role,
%% literal destination and legacy renderer. The third argument executes once
%% by default, preserving URL token handling and line breaking.
\newcommand{\xmResourceLinkFormat}[3]{#3}
\newcommand{\xmInteractiveFormat}[2]{Interactive}
\newcommand{\includeinteractive}[2][]{
\setkeys*{interactive}{#1}%
\ifthenelse{\equal{\interactive@id}{}}{}{\recordvariable{\interactive@id}}
\xmInteractiveFormat{#1}{#2}
}

%% BLOAT REVIEW B32 [SIMPLIFY]: Resource renderers repeat destination literals in the generic hook and the legacy URL renderer. A helper taking role, label and destination once may reduce duplication; preserve detokenization and URL catcodes, especially googleSheet and URL line breaking.
\newcommand{\xmGeoGebraFormat}[3]{\xmResourceLinkFormat{geogebra}{https://www.geogebra.org/m/#1}{GeoGebra link: \url{https://www.geogebra.org/m/#1}}}
\newcommand{\geogebra}[3]{\xmGeoGebraFormat{#1}{#2}{#3}}
\newcommand{\xmDoenetFormat}[3]{\xmResourceLinkFormat{doenet}{https://beta.doenet.org/activityViewer/#1}{Doenet link: \url{https://beta.doenet.org/activityViewer/#1}}}
\newcommand{\doenet}[3]{\xmDoenetFormat{#1}{#2}{#3}}%
\newcommand{\xmDesmosFormat}[3]{\xmResourceLinkFormat{desmos}{https://www.desmos.com/calculator/#1}{Desmos link: \url{https://www.desmos.com/calculator/#1}}}
\newcommand{\desmos}[3]{\xmDesmosFormat{#1}{#2}{#3}}
\newcommand{\xmDesmosThreeDFormat}[3]{\xmResourceLinkFormat{desmosThreeD}{https://www.desmos.com/3d/#1}{Desmos3D link: \url{https://www.desmos.com/3d/#1}}}
\newcommand{\desmosThreeD}[3]{\xmDesmosThreeDFormat{#1}{#2}{#3}}
\newcommand{\xmGoogleSheetFormat}[5]{%
  \xmResourceLinkFormat{googleSheet}{https://docs.google.com/spreadsheets/d/#1}{Google Spreadsheet link: \expandafter\url{\detokenize{https://docs.google.com/spreadsheets/d/#1}}}%
}
\newcommand{\googleSheet}[5]{\xmGoogleSheetFormat{#1}{#2}{#3}{#4}{#5}}


\newcommand{\xmGraphFormat}[2]{\text{Graph of $#2$}}
\newcommand{\graph}[2][]{\xmGraphFormat{#1}{#2}}


\newcommand{\xmHallmosBegin}{\par\noindent}
\newcommand{\xmHallmosEnd}{\par}
\newcommand{\xmHallmosFormat}[2]{\xmHallmosBegin #2\xmHallmosEnd}
\newcommand{\hallmos}[2][]{\xmHallmosFormat{#1}{#2}}
\newenvironment{hallmosEnv}[1][]{\xmHallmosBegin}{\xmHallmosEnd}
%% \link[name]{url}   (opens in new tab)
%% \link*[name]{url}   (opens in *same* tab)  (this was default behaviour for \link till 2025/06))
%%  In PDF  \link[name]{url} uses \href but adds a Footnote with the url
%%  The footnote is not added after  \let\xmLinkHasFootnote\undefined
\def\xmLinkHasFootnote{1}
\newcommand{\xmLinkFootnoteText}[2]{See #1 at \url{#2}}
%% BLOAT REVIEW B33 [SIMPLIFY]: HTML link branches repeat anchor text rendering for starred/unstarred forms. A shared text renderer can reduce duplication without changing target attribute or Hurl behavior. PDF's legacy footnote flag is a compatibility decision, not safe dead code.
% REVIEW OLD: \NewDocumentCommand{\link}{s o m}%
% REVIEW OLD:  {%
% REVIEW OLD: \ifonline%
% REVIEW OLD:   \IfBooleanTF{#1}%
% REVIEW OLD:     { % Starred version    %
% REVIEW OLD:       \IfNoValueTF{#2}%
% REVIEW OLD:         {    \HCode{<a href="#3">}\Hurl{#3}\HCode{</a>}}%
% REVIEW OLD:         {    \HCode{<a href="#3">}#2\HCode{</a>}}%
% REVIEW OLD:     }%
% REVIEW OLD:     { % Unstarred version%
% REVIEW OLD:       \IfNoValueTF{#2}%
% REVIEW OLD:         {    \HCode{<a href="#3" target="_blank">}\Hurl{#3}\HCode{</a>}}%
% REVIEW OLD:         {    \HCode{<a href="#3" target="_blank">}#2\HCode{</a>}}%
% REVIEW OLD:     }%
% REVIEW OLD: \else   % PDF %
% REVIEW OLD:       \IfNoValueTF{#2}%
% REVIEW OLD:         {\url{#3}}%
% REVIEW OLD:         {\href{#3}{#2}\ifxmShowLinkFootnotes\ifdefined\xmLinkHasFootnote\footnote{\xmLinkFootnoteText{#2}{#3}}\fi\fi}% SWITCH ARGS ... !%
% REVIEW OLD:  \fi%
% REVIEW OLD:  }%
% PDF implementation; ximera.4ht supplies the HTML renderer.
\NewDocumentCommand{\link}{s o m}{%
  \IfNoValueTF{#2}%
    {\url{#3}}%
    {\href{#3}{#2}\ifxmShowLinkFootnotes\ifdefined\xmLinkHasFootnote\footnote{\xmLinkFootnoteText{#2}{#3}}\fi\fi}%
}


\newcommand{\xmYouTubeFormat}[1]{\xmResourceLinkFormat{youtube}{https://www.youtube.com/watch?v=#1}{YouTube link: \url{https://www.youtube.com/watch?v=#1}}}
\newcommand{\youtube}[1]{\xmYouTubeFormat{#1}}

\ifonline
\newcommand{\recordvariable}[1]{}
\else
\newwrite\idfile
\immediate\openout\idfile=\jobname.ids
\newcommand{\recordvariable}[1]{\ifthenelse{\equal{#1}{}}{}{\immediate\write\idfile{var #1;}}}
\fi
%% BLOAT REVIEW B34 [CHECK]: ans@tol is assigned but not read in this class; id and the HTML-accepted option keys are not equivalent to unused functionality. Check adapters and author code before dropping any accepted keys. PDF compatibility no-op keys may be intentional.
\define@key{answer}{given}[true]{\def\ans@given{#1}}
% REVIEW G: tolerance is documented author syntax and must stay accepted.
% PDF renderer never reads ans@tol; online answer metadata processing is separate.
% \define@key{answer}{tolerance}{\def\ans@tol{#1}}
\define@key{answer}{tolerance}{}
\define@key{answer}{validator}{}
% Accept appendix-specific author keys harmlessly without the optional package.
\define@key{answer}{collect}{}
\define@key{answer}{appendix}{}
\define@key{answer}{id}{\def\ans@id{#1}}
\define@key{answer}{format}{}
\define@key{answer}{onlinenoinput}[false]{}
\define@key{answer}{onlineshowanswerbutton}[false]{}
\setkeys{answer}{id=,given=false,onlinenoinput=false,onlineshowanswerbutton=false}

\newcommand{\answerFormatLength}{2cm}
%% Presentation values; existing named answer renderers remain the public
%% selection interface. These are evaluated at each use.
\newcommand{\xmAnswerRuleThickness}{0.4pt}
\newcommand{\xmAnswerFlexibleScale}{2}
\newcommand{\xmAnswerColor}{blue}
\newcommand{\xmGivenAnswerAnnotation}{\scriptstyle\mathrm{given}}
\newcommand{\xmAnswerDots}{\ldots\ldots}

\newcommand{\answerFormatDots}[1]{\xmAnswerDots}
\newcommand{\answerFormatLine}[1]{\protect\rule{\answerFormatLength}{\xmAnswerRuleThickness}}
\newcommand{\answerFormatFlexibleLine}[1]{\protect\rule{\widthof{$#1$}*\xmAnswerFlexibleScale}{\xmAnswerRuleThickness}}
\newcommand{\answerFormatFlexibleBox}[1]{\fbox{\scalebox{\xmAnswerFlexibleScale}{\phantom{$#1$}}}}

\newcommand{\answerFormatPlain}[1]{\ensuremath{#1}}
\newcommand{\answerFormatBlue}[1]{\color{\xmAnswerColor}\ensuremath{#1}}
\newcommand{\answerFormatBoxed}[1]{\fbox{\ensuremath{#1}}}
\newcommand{\answerFormatBoxedGiven}[1]{\underset{\xmGivenAnswerAnnotation}{\fbox{\ensuremath{#1}}}}

\let\handoutAnswerFormat\answerFormatDots
\let\defaultAnswerFormat\answerFormatBlue
\let\givenAnswerFormat\answerFormatBoxedGiven

%% Ordinary answer implementation restored from pre-appendix commit f4d92a6.
\newcommand{\answer}[2][]{%
	\ifmmode%
		\setkeys{answer}{#1}%
		\recordvariable{\ans@id}
		\ifthenelse{\boolean{\ans@given}}
			{% Start then statement
			\ifxmDecorateGivenAnswers
				\givenAnswerFormat{#2} %% in case the argument helps formatting
			\else
				#2
			\fi
			}% End then statement
			{% Start else statement
			\ifxmShowAnswers
				\defaultAnswerFormat{#2} %% in case the argument helps formatting
			\else
				\handoutAnswerFormat{#2} %% in case the argument helps formatting
			\fi
			}% End else statement
	\else%
		\GenericError{\space\space\space\space}% Throw an error based on... something? -- Jason
		{Attempt to use \@backslashchar answer outside of math mode}
		{See https://github.com/ximeraProject/ximeraLatex for explanation.}
		{Need to use either inline or display math.}%
	\fi
}
\define@key{choice}{value}[]{\def\choice@value{#1}}
\define@boolkey{choice}{correct}[true]{\def\choice@correct{#1}}
\define@key{multipleChoice}{id}{\def\mc@id{#1}}
\define@key{otherchoice}{value}[]{\def\otherchoice@value{#1}}
\define@boolkey{otherchoice}{correct}[true]{\def\otherchoice@correct{#1}}
\setkeys{choice}{correct=false,value=}
\setkeys{multipleChoice}{id=}
\setkeys{otherchoice}{correct=false,value=}
\newcommand{\xmCorrectChoiceMark}{\checkmark}
\newcommand{\xmChoiceListMarkFormat}{\,\xmCorrectChoiceMark\,}
\newcommand{\xmChoiceInlineMarkFormat}{\xmCorrectChoiceMark\ignorespaces}
\newcommand{\xmChoiceItemFormat}[1]{#1}
\newcommand{\xmMultipleChoiceLabelFormat}{\small\bfseries \GetTranslation{Multiple Choice}:}
\newcommand{\xmSelectAllLabelFormat}{\small\bfseries \GetTranslation{Select All Correct Answers}:}
\newcommand{\xmChoiceListBegin}{\begin{enumerate}}
\newcommand{\xmChoiceListEnd}{\end{enumerate}}
\newcommand{\xmWordChoiceOpen}{(\hspace{-.25em} }
\newcommand{\xmWordChoiceSeparator}{/ }
\newcommand{\xmWordChoiceAfterItem}{\hspace{-.25em}\ignorespaces}
\newcommand{\xmWordChoiceClose}{)}
\newcommand{\xm@finishChoice}[1]{%
  \ifthenelse{\boolean{\choice@correct}}{%
    \ifxmShowCorrectChoiceMarks
      #1%
    \fi
    \setkeys{choice}{correct=false}%
  }{}%
}
\newcommand{\choice}[2][]{%
\setkeys{choice}{#1}%
\item{\xmChoiceItemFormat{#2}}
\xm@finishChoice{\xmChoiceListMarkFormat}%
}

%% BLOAT REVIEW B43 [SIMPLIFY]: choiceEXP repeats choice's body but expands the options once. Keep both public entry points; extract the common item and mark renderer if useful, not the option-expansion distinction.
\newcommand{\choiceEXP}[2][]{%
\expandafter\setkeys\expandafter{choice}{#1}%
\item{\xmChoiceItemFormat{#2}}
\xm@finishChoice{\xmChoiceListMarkFormat}%
}

\newcommand{\otherchoice}[2][]{%
\ignorespaces%
\setkeys{otherchoice}{#1}%
\ifthenelse{\boolean{\otherchoice@correct}}%
{% Start then result
#2\ignorespaces\setkeys{otherchoice}{correct=false}\ignorespaces%
}% End then result
{}% Start/End else result
\ignorespaces%
}%
\newcommand{\inlinechoice}[2][]{%
\setkeys{choice}{#1}%
\iffirstinlinechoice
\xmWordChoiceOpen
\firstinlinechoicefalse
\else
\xmWordChoiceSeparator
\fi
\xmChoiceItemFormat{#2}
\xm@finishChoice{\xmChoiceInlineMarkFormat}%
\xmWordChoiceAfterItem%
}


%% BLOAT REVIEW B44 [SIMPLIFY]: multipleChoice and selectAll share the same list wrapper and differ in label plus ID/key handling. Consider a shared begin/end helper; preserve optional arguments, list glue and HTML adapter contracts.
\newenvironment{multipleChoice}[1][]
{% Environment Start Code
\setkeys{multipleChoice}{#1}%
\recordvariable{\mc@id}%
\begin{trivlist}
\item[\hskip \labelsep\xmMultipleChoiceLabelFormat]\hfil
\xmChoiceListBegin
}% Note this means that \item has to be the first line after \begin{multipleChoice}.
{% Environment End Code
\xmChoiceListEnd
\end{trivlist}
}

\newenvironment{multipleChoice@}[1][]{}{\xmWordChoiceClose}


%% REVIEW PROPOSAL C — Share the class-option switch, preserving backend-specific timing.
% REVIEW OLD: \ifdefined\HCode
% REVIEW OLD:   \expandafter\@firstoftwo
% REVIEW OLD: \else
% REVIEW OLD:   \expandafter\@secondoftwo
% REVIEW OLD: \fi
% REVIEW OLD: {\def\xm@ifShowOnlyCorrectWordChoice{\ifwordchoicegiven}}
% REVIEW OLD: {\def\xm@ifShowOnlyCorrectWordChoice{\ifxmShowOnlyCorrectWordChoice}}
%% Proposed replacement:
% HTML preserves the class-option selection; later PDF presentation changes
% must not suppress interactive choices. PDF reads the live feature switch.
\ifonline
  \expandafter\@firstoftwo
\else
  \expandafter\@secondoftwo
\fi
{\let\xm@ifShowOnlyCorrectWordChoice\ifxmShowOnlyCorrectWordChoice}
{\def\xm@ifShowOnlyCorrectWordChoice{\ifxmShowOnlyCorrectWordChoice}}
\newcommand{\wordChoice}[1]{%
\let\choicetemp\choice% Assign a "choicetemp" command to duplicate choice.
\xm@ifShowOnlyCorrectWordChoice
\let\choice\otherchoice%
#1
\else% If it isn't the regular "choice" command should work.
\let\choice\inlinechoice%
\begin{multipleChoice@}%
#1%
\end{multipleChoice@}%
\fi%
\let\choice\choicetemp% Now that choicetmp has been manipulated to what we want, replace choice with it.
}%


\newenvironment{selectAll}[1][]
{\begin{trivlist}\item[\hskip \labelsep\xmSelectAllLabelFormat]\hfil\xmChoiceListBegin}
    {\xmChoiceListEnd\end{trivlist}}



\newcommand{\xmSolutionLabelFormat}{\bfseries \GetTranslation{Solution}:\hspace{2ex}}
\newcommand{\xmSolutionBodyFormat}{}
%% REVIEW PROPOSAL D — Solution uses common helper, keeping HTML snapshot semantics verified by block-visibility fixture.
% REVIEW OLD: \newcommand{\xm@solutionVisibleEnd}{\xm@endStyledBlock{solution}}
% REVIEW OLD: \newcommand{\xm@solutionHiddenEnd}{\egroup}
%% BLOAT REVIEW B45 [KEEP/CHECK]: HTML captures the conditional meaning with let while PDF uses dynamic def. The same pattern occurs for instructor notes below. This is not equivalent to a single dynamic alias when the feature is changed later; inspect HTML regression intent before simplifying.
% REVIEW OLD: \ifdefined\HCode
% REVIEW OLD:   \expandafter\@firstoftwo
% REVIEW OLD: \else
% REVIEW OLD:   \expandafter\@secondoftwo
% REVIEW OLD: \fi
% REVIEW OLD: {\let\xm@ifShowSolutions\ifxmShowSolutions}
% REVIEW OLD: {\def\xm@ifShowSolutions{\ifxmShowSolutions}}
% REVIEW OLD: \newenvironment{solution}{%
% REVIEW OLD:   \xm@excludeAnswerScope%
% REVIEW OLD:   \xm@ifShowSolutions
% REVIEW OLD:     \let\xm@solutionEnd\xm@solutionVisibleEnd
% REVIEW OLD:     \xm@beginStyledBlock{solution}
% REVIEW OLD:     \item[\hskip \labelsep\xmSolutionLabelFormat]
% REVIEW OLD:     \xmSolutionBodyFormat
% REVIEW OLD:   \else
% REVIEW OLD:     \let\xm@solutionEnd\xm@solutionHiddenEnd
% REVIEW OLD:     \setbox0\vbox\bgroup
% REVIEW OLD:   \fi
% REVIEW OLD: }{\xm@solutionEnd}
% REVIEW OLD: 
%% BLOAT REVIEW B46 [CHECK]: PH@Command is reused as a scratch macro in validator and feedback. Consider local named scratch or direct expansion; check detokenize semantics and authored/adapter references, rather than deleting the validator interface.
%% Proposed replacement:
\ifonline
  \expandafter\@firstoftwo
\else
  \expandafter\@secondoftwo
\fi
{\let\xm@ifShowSolutions\ifxmShowSolutions}
{\def\xm@ifShowSolutions{\ifxmShowSolutions}}
\newenvironment{solution}{%
  \xm@excludeAnswerScope%
  \xm@ifShowSolutions
    \xm@visibleAuxBlock{solution}{\item[\hskip \labelsep\xmSolutionLabelFormat]}{\xmSolutionBodyFormat}{}%
  \else
    \xm@hiddenAuxBlock{}%
  \fi
}{\xm@auxEnd}

\newcommand{\PH@Command}{}
\newcommand{\xmValidatorFormat}[1]{\mbox{\texttt{\detokenize\expandafter{#1}}}}
\newenvironment{validator}[1][]{
\def\PH@Command{#1}% Use PH@Command to hold the content and be a target for "\expandafter" to expand once.
\xmValidatorFormat{\PH@Command}% Now expand PH@Command once and then detokenize.
}{}
\newcommand{\xmFeedbackLabelFormat}[1]{%
  \small\slshape\bfseries \GetTranslation{Feedback}%
  \ifonline\expandafter\@firstoftwo\else\expandafter\@secondoftwo\fi
    {(\texttt{\expandafter\detokenize\expandafter{#1}})}%
    {(\expandafter\texttt{#1})}:%
  \hspace{2ex}%
}
\newcommand{\xmFeedbackBodyFormat}{\small\slshape}
%% BLOAT REVIEW B47 [SIMPLIFY]: Hint, solution, feedback, freeResponse and instructor blocks share visible/hidden end dispatch and boxed hidden bodies. A small common internal block helper could replace repeated mechanics. Preserve each environment's label/body styling, end-space handling, depth counter and excluded-answer scopes.
%% REVIEW PROPOSAL D — Feedback uses common helper; retain translated condition and the separate .4ht feedback adapter.
% REVIEW OLD: \newcommand{\xm@feedbackVisibleEnd}{\xm@endStyledBlock{feedback}}
% REVIEW OLD: \newcommand{\xm@feedbackHiddenEnd}{\egroup}
% REVIEW OLD: \newenvironment{feedback}[1][attempt]{%
% REVIEW OLD:   \xm@excludeAnswerScope%
% REVIEW OLD:   \ifxmShowFeedback
% REVIEW OLD:     \let\xm@feedbackEnd\xm@feedbackVisibleEnd
% REVIEW OLD:     \edef\PH@Command{\GetTranslation{#1}}%
% REVIEW OLD:     \xm@beginStyledBlock{feedback}
% REVIEW OLD:     \item[\hskip \labelsep\xmFeedbackLabelFormat{\PH@Command}]\xmFeedbackBodyFormat
% REVIEW OLD:   \else
% REVIEW OLD:     \let\xm@feedbackEnd\xm@feedbackHiddenEnd
% REVIEW OLD:     \setbox0\vbox\bgroup
% REVIEW OLD:   \fi
% REVIEW OLD: }{\xm@feedbackEnd}
% REVIEW OLD: 
%% BLOAT REVIEW B48 [CHECK]: The boolean named given appears unused internally (freeResponse tests its argument as a boolean expression). Verify external ifthen boolean use before removal; do not change accepted true/false arguments.
%% Proposed replacement:
\newenvironment{feedback}[1][attempt]{%
  \xm@excludeAnswerScope%
  \ifxmShowFeedback
    \edef\PH@Command{\GetTranslation{#1}}%
    \xm@visibleAuxBlock{feedback}{\item[\hskip \labelsep\xmFeedbackLabelFormat{\PH@Command}]}{\xmFeedbackBodyFormat}{}%
  \else
    \xm@hiddenAuxBlock{}%
  \fi
}{\xm@auxEnd}

% REVIEW G: freeResponse tests \boolean{#1}; [given] therefore refers to this
% named boolean. It is not the answer key ans@given, which defaults false.
% Preserve [given] until author syntax and the online counterpart are reviewed.
\newboolean{given} %% required for freeResponse
\setboolean{given}{true} %% could be replaced by a key=value pair later if needed

\newcommand{\xmFreeResponseLabelFormat}{\bfseries \GetTranslation{Free Response}:\hspace{2ex}}
\newcommand{\xmGivenFreeResponseLabelFormat}{\bfseries \GetTranslation{Free Response (Given)}:\hspace{2ex}}
\newcommand{\xmFreeResponseBodyFormat}{}
%% REVIEW PROPOSAL D — Free response uses shared helper; preserve bare item for undecorated given responses.
% REVIEW OLD: \newcommand{\xm@freeResponseVisibleEnd}{\xm@endStyledBlock{freeResponse}}
% REVIEW OLD: \newcommand{\xm@freeResponseHiddenEnd}{\egroup}
%% BLOAT REVIEW B49 [SIMPLIFY]: FreeResponse repeats visible begin and body formatting in its given/non-given branches. Compute visibility and label once or share a visible helper, preserving bare item for undecorated given content and hidden-body behavior.
% REVIEW OLD: \newenvironment{freeResponse}[1][false]{%
% REVIEW OLD:   \xm@excludeAnswerScope%
% REVIEW OLD:   \ifthenelse{\boolean{#1}}{%
% REVIEW OLD:     \let\xm@freeResponseEnd\xm@freeResponseVisibleEnd
% REVIEW OLD:     \xm@beginStyledBlock{freeResponse}
% REVIEW OLD:     \ifxmDecorateGivenFreeResponses
% REVIEW OLD:       \item[\hskip \labelsep\xmGivenFreeResponseLabelFormat]
% REVIEW OLD:     \else
% REVIEW OLD:       \item
% REVIEW OLD:     \fi
% REVIEW OLD:     \xmFreeResponseBodyFormat
% REVIEW OLD:   }{%
% REVIEW OLD:     \ifxmShowFreeResponses
% REVIEW OLD:       \let\xm@freeResponseEnd\xm@freeResponseVisibleEnd
% REVIEW OLD:       \xm@beginStyledBlock{freeResponse}
% REVIEW OLD:       \item[\hskip \labelsep\xmFreeResponseLabelFormat]
% REVIEW OLD:       \xmFreeResponseBodyFormat
% REVIEW OLD:     \else
% REVIEW OLD:       \let\xm@freeResponseEnd\xm@freeResponseHiddenEnd
% REVIEW OLD:       \setbox0\vbox\bgroup
% REVIEW OLD:     \fi
% REVIEW OLD:   }%
% REVIEW OLD: }{\xm@freeResponseEnd}
% REVIEW OLD: 
% REVIEW OLD: 
%% BLOAT REVIEW B50 [SIMPLIFY]: See B31 for common verbatim setup. JavaScript and JavaScriptCode currently use identical defaults but are separate public styling hooks; share defaults without removing distinct overrides.
%% Proposed replacement:
\newenvironment{freeResponse}[1][false]{%
  \xm@excludeAnswerScope%
  \ifthenelse{\boolean{#1}}{%
    \ifxmDecorateGivenFreeResponses
      \xm@visibleAuxBlock{freeResponse}{\item[\hskip \labelsep\xmGivenFreeResponseLabelFormat]}{\xmFreeResponseBodyFormat}{}%
    \else
      \xm@visibleAuxBlock{freeResponse}{\item}{\xmFreeResponseBodyFormat}{}%
    \fi
  }{%
    \ifxmShowFreeResponses
      \xm@visibleAuxBlock{freeResponse}{\item[\hskip \labelsep\xmFreeResponseLabelFormat]}{\xmFreeResponseBodyFormat}{}%
    \else
      \xm@hiddenAuxBlock{}%
    \fi
  }%
}{\xm@auxEnd}

\newcommand{\xmCodeListingOptions}{numbers=left,frame=lines,label=Code,labelposition=topline}
\ifonline
\DefineVerbatimEnvironment{code}{Verbatim}{numbers=left,frame=lines,label=Code,labelposition=topline}
\else
\DefineVerbatimEnvironment{code}{Verbatim}{xmListingOptions=Code}
\fi
\newcommand{\xmPythonListingOptions}{numbers=left,frame=lines,label=Python,labelposition=topline}
\ifonline
\DefineVerbatimEnvironment{python}{Verbatim}{numbers=left,frame=lines,label=Python,labelposition=topline}
\else
\DefineVerbatimEnvironment{python}{Verbatim}{xmListingOptions=Python}
\fi
\newcommand{\xmJavaScriptCodeListingOptions}{numbers=left,frame=lines,label=JavaScript,labelposition=topline}
\ifonline
\DefineVerbatimEnvironment{javascriptCode}{Verbatim}{numbers=left,frame=lines,label=JavaScript,labelposition=topline}
\else
\DefineVerbatimEnvironment{javascriptCode}{Verbatim}{xmListingOptions=JavaScriptCode}
\fi
%% BLOAT REVIEW B51 [REMOVE?]: These are commented historical cfg/docstrip examples, not executable class content. Remove from the generated class if no longer useful; preserve relevant documentation in the dtx or docs.
%%% On the web, translate verbatim and lstlisting blocks into |<pre>|
%%% elements.
%%%    \begin{macrocode}
%%%<*cfgXimera>
%%\ConfigureEnv{verbatim}{\ifvmode\IgnorePar\fi\EndP\HCode{<pre style="white-space: pre; background-color: lightgray;" >}}{\ifvmode\IgnorePar\fi\EndP\HCode{</pre>}}{}{}
%%\ConfigureEnv{lstlisting}{\ifvmode\IgnorePar\fi\EndP\HCode{<pre>}}{\ifvmode\IgnorePar\fi\EndP\HCode{</pre>}}{}{}
%%%</cfgXimera>
%%%    \end{macrocode}
\newcommand{\xmDialogueLabelFormat}[1]{\hspace{\labelsep}\textbf{#1:}}
\newcommand{\xmDialogueBegin}{\begin{description}}
\newcommand{\xmDialogueEnd}{\end{description}}
\newenvironment{dialogue}{%
   \renewcommand\descriptionlabel[1]{\xmDialogueLabelFormat{##1}}
   \xmDialogueBegin%
}{%
   \xmDialogueEnd%
}

%% BLOAT REVIEW B52 [SIMPLIFY]: Instructor labels and blocks already share an internal begin routine. Further generalization should use the same helper as B47 only if the special hanging decoration and intro end whitespace remain unchanged.
\newcommand{\xmInstructorIntroLabelFormat}{\bfseries \GetTranslation{Instructor Introduction}:\hspace{2ex}}
\newcommand{\xmInstructorNotesLabelFormat}{\bfseries \GetTranslation{Instructor Notes}:\hspace{2ex}}
\newcommand{\xmInstructorBodyFormat}{}
\newcommand{\xmAfterInstructorBlock}{\par\addvspace{.5ex}\nobreak\noindent\hung}
%% REVIEW PROPOSAL C/D — Instructor blocks share aux mechanism; keep captured HTML visibility and hidden intro whitespace independently.
% REVIEW OLD: \newcommand{\xm@instructorVisibleEnd}{ \xm@endStyledBlock{instructor}\xmAfterInstructorBlock}
% REVIEW OLD: \newcommand{\xm@instructorHiddenEnd}{\egroup}
% REVIEW OLD: \newcommand{\xm@instructorHiddenIntroEnd}{\egroup\ignorespacesafterend}
% REVIEW OLD: \ifdefined\HCode
% REVIEW OLD:   \expandafter\@firstoftwo
% REVIEW OLD: \else
% REVIEW OLD:   \expandafter\@secondoftwo
% REVIEW OLD: \fi
% REVIEW OLD: {\let\xm@ifShowInstructorNotes\ifxmShowInstructorNotes}
% REVIEW OLD: {\def\xm@ifShowInstructorNotes{\ifxmShowInstructorNotes}}
% REVIEW OLD: \newcommand{\xm@instructorBegin}[2]{%
% REVIEW OLD:   \xm@excludeAnswerScope%
% REVIEW OLD:   \xm@ifShowInstructorNotes
% REVIEW OLD:     \let\xm@instructorEnd\xm@instructorVisibleEnd
% REVIEW OLD:     \xm@beginStyledBlock{instructor}
% REVIEW OLD:     \item[\hskip \labelsep#1]
% REVIEW OLD:     \xmInstructorBodyFormat
% REVIEW OLD:   \else
% REVIEW OLD:     \let\xm@instructorEnd#2%
% REVIEW OLD:     \setbox0\vbox\bgroup
% REVIEW OLD:   \fi
% REVIEW OLD: }
% REVIEW OLD: \newenvironment{instructorIntro}{%
% REVIEW OLD:   \ifhandout
% REVIEW OLD:     \let\xm@introHiddenEnd\xm@instructorHiddenIntroEnd
% REVIEW OLD:   \else
% REVIEW OLD:     \let\xm@introHiddenEnd\xm@instructorHiddenEnd
% REVIEW OLD:   \fi
% REVIEW OLD:   \xm@instructorBegin{\xmInstructorIntroLabelFormat}{\xm@introHiddenEnd}%
% REVIEW OLD: }{\xm@instructorEnd}
% REVIEW OLD: \newenvironment{instructorNotes}{%
% REVIEW OLD:   \xm@instructorBegin{\xmInstructorNotesLabelFormat}{\xm@instructorHiddenEnd}%
% REVIEW OLD: }{\xm@instructorEnd}
%% Proposed replacement:
\ifonline
  \expandafter\@firstoftwo
\else
  \expandafter\@secondoftwo
\fi
{\let\xm@ifShowInstructorNotes\ifxmShowInstructorNotes}
{\def\xm@ifShowInstructorNotes{\ifxmShowInstructorNotes}}
\newcommand{\xm@instructorBegin}[2]{%
  \xm@excludeAnswerScope%
  \xm@ifShowInstructorNotes
    \xm@visibleAuxBlock{instructor}{\item[\hskip \labelsep#1]}{\xmInstructorBodyFormat}{\xmAfterInstructorBlock}%
  \else
    \xm@hiddenAuxBlock{#2}%
  \fi
}
\newenvironment{instructorIntro}{%
  \ifxmIgnoreHiddenIntroSpace
    \xm@instructorBegin{\xmInstructorIntroLabelFormat}{\ignorespacesafterend}%
  \else
    \xm@instructorBegin{\xmInstructorIntroLabelFormat}{}%
  \fi
}{\xm@auxEnd}
\newenvironment{instructorNotes}{%
  \xm@instructorBegin{\xmInstructorNotesLabelFormat}{}%
}{\xm@auxEnd}

\newcommand{\xmXkcdFormat}[1]{#1}
\newcommand{\xkcd}[1]{\xmXkcdFormat{#1}}

%% BLOAT REVIEW B53 [DUPLICATE]: These two colorlet definitions are repeated verbatim after the MathJax export setup. No intervening class code explicitly consumes these colors; check package/adapter side effects before retaining just one pair.
\colorlet{textColor}{black} % since textColor is referenced below
\colorlet{background}{white} % since background is referenced below

%% pretty-foldable
\def\xmFoldableBegin{}
\def\xmFoldableEnd{}
\def\xmExpandableBegin{}
\def\xmExpandableEnd{}
\def\xmUnfoldableFormat#1{#1}
\newenvironment{foldable}{%
  \xmFoldableBegin%
}{%
  \xmFoldableEnd%
}

%% pretty-expandable
%% Overwritten in .4ht, but probably also in accordion!
\ifdefined\xmNotExpandableAsAccordion
\newenvironment{expandable}{\xmExpandableBegin}{\xmExpandableEnd}
\else
\newenvironment{expandable}[2]{\xmExpandableBegin}{\xmExpandableEnd}
\fi

\newcommand{\unfoldable}[1]{\xmUnfoldableFormat{#1}}


\def\xmLeashBegin#1{}
\def\xmLeashEnd{}
\newenvironment{leash}[1]{%
  \xmLeashBegin{#1}%
}{%
  \xmLeashEnd%
}


%% BLOAT REVIEW B54 [KEEP]: Optional SageTeX loading is an availability guard, not redundant: ordinary materials can compile without SageTeX. The HTML export and PDF cache logic must tolerate absence.
\IfFileExists{sagetex.sty}{\RequirePackage{sagetex}}{}

\newcommand{\xmSageCellListingOptions}{numbers=left,frame=lines,label=SAGE,labelposition=topline}
\ifonline
\DefineVerbatimEnvironment{sageCell}{Verbatim}{numbers=left,frame=lines,label=SAGE,labelposition=topline}
\else
\DefineVerbatimEnvironment{sageCell}{Verbatim}{xmListingOptions=SageCell}
\fi

\newcommand{\xmSageOutputListingOptions}{numbers=left,frame=lines,label=SAGE-Output,labelposition=topline}
\ifonline
\DefineVerbatimEnvironment{sageOutput}{Verbatim}{numbers=left,frame=lines,label=SAGE-Output,labelposition=topline}
\else
\DefineVerbatimEnvironment{sageOutput}{Verbatim}{xmListingOptions=SageOutput}
\fi



%% Pre-202412: .jax file written in non-\HCode, and in a next run inserted by ximera.cfg in .html file
%% Post-202501: .mjax file written only in \HCode, and in luaxake post-processing inserted in .html file
%%   ( used luaxake rather than sed ...)
%% BLOAT REVIEW B55 [SIMPLIFY]: myfile is allocated even in PDF, though the stream is only opened and used inside the HCode branch here. Move allocation inside that branch if external code does not reference the stream. Preserve MathJax export order and macro interception.
\newwrite\myfile
\ifonline
\immediate\openout\myfile=\jobname.xmjax

%% From |only.dtx| we must also create |prompt| on the MathJax side.
\immediate\write\myfile{\unexpanded{\newenvironment}{prompt}{}{}}

%% Write all newcommands to .xmjax file, that will be included in the .html via luaxake
\let\@oldargdef\@argdef
\long\def\@argdef#1[#2]#3{%
\immediate\write\myfile{\unexpanded{\newcommand}{\unexpanded{#1}}[\unexpanded{#2}]{\unexpanded{#3}}}%
\@oldargdef#1[#2]{#3}%
}

%% Same for \DeclareMathOperator
\let\@OldDeclareMathOperator\DeclareMathOperator
\renewcommand{\DeclareMathOperator}[2]{\@OldDeclareMathOperator{#1}{#2}\immediate\write\myfile{\unexpanded{\DeclareMathOperator}{\unexpanded{#1}}{\unexpanded{#2}}}}

\fi


%% BLOAT REVIEW B56 [DUPLICATE]: Second copy of the two default color definitions; see B53.
\colorlet{textColor}{black} % since textColor is referenced below
\colorlet{background}{white} % since background is referenced below

%% accordion container
\def\xmAccordionBegin{}
\def\xmAccordionEnd{}
\def\xmAccordionItemBegin{}
\def\xmAccordionItemEnd{}
%% BLOAT REVIEW B57 [KEEP]: The apparently redundant HTML accordion definition is explicitly required by the MathJax export hook's serialized begin macro. Do not unify it with the PDF hooks without baked HTML comparison.
%% Keep the original empty HTML definition: the MathJax export hook
%% serializes the begin macro before the real HTML adapter replaces it.
\ifonline
\newenvironment{accordion}{%
}{%
}
\else
\newenvironment{accordion}{%
  \xmAccordionBegin%
}{%
  \xmAccordionEnd%
}
\fi
%% pretty-accordion
\def\xmAccordionItemHeadingFormat#1{\paragraph{#1}}
\newenvironment{accordion-item}[1][]{%
  \ifxmShowAccordionHeadings\xmAccordionItemHeadingFormat{#1}\fi
  \xmAccordionItemBegin%
}{%
  \xmAccordionItemEnd%
}

\newenvironment{ungraded}{}{}
% clearEnv and hideEnv intentionally removed: unfinished/unsupported; source modules excluded from generation.
%%% This section builds the meta commands that support the various language implementations.
%%% Each new language is added by adding a new file named (languageName).sty in the localization folder.
%%%   e.g. to add french you would add a french.sty file in the localization folder.
%%% This file is a list of translations of the relevant environment words.
%%%   The best way to do add a new language is to:
%%%       1) copy the english.sty file contents
%%%       2) replace the second entry in each \addTranslation command
%%%           with the translation of the word in the first entry.
%% BLOAT REVIEW B59 [SIMPLIFY]: Initial dictionary lookup and selectlanguage wrapper repeat path and warning logic. A common dictionary loader can remove duplication; preserve babel detection, fallback translation and the distinction between requested language and localename until verified.
\AddToHook{begindocument/before}{\@ifpackageloaded{babel}{% Only load the translations package if babel is actually loaded.
\RequirePackage{translations}
%%% Now load the relevant dictionary file;
\IfFileExists{xmDictionary-\localename.trsl}{%
    % If it exists, load it on babel.
    \input{xmDictionary-\localename.trsl}
}{% If it doesn't exist, report a warning
    \PackageWarning{Localization}{I don't see a dictionary file anywhere for your language, it should be named: xmDictionary-\localename.trsl}
}

\let\selectlanguageOLD\selectlanguage
\renewcommand{\selectlanguage}[1]{
    \selectlanguageOLD{#1}
    \IfFileExists{xmDictionary-#1.trsl}{%
        % If it exists, load it on babel.
        \input{xmDictionary-\localename.trsl}
    }{% If it doesn't exist, report a warning
        \PackageWarning{Localization}{I don't see a dictionary file anywhere for your language, it should be named: xmDictionary-#1.trsl}
    }
}
}% End of 'if babel package loaded' section.
{% If babel package isn't loaded, we don't need any of the translation support, just make the '\GetTranslation' return the default.
\providecommand{\GetTranslation}[1]{#1}% A little hacky to make sure the theorem environments are actually capitalized correctly.
}
}% End of 'do this right before begin document' hook.
\def\input@path{{./}{../}{../../}{../../../}}    % Mmm, do we need to reset it to the previous value ?
%% BLOAT REVIEW B60 [SIMPLIFY]: Default preamble and printstyle loading repeat existence check, log, input and makeatletter. A shared loader with distinct labels and existing guards could reduce duplication. Keep load order and explicit opt-out.
\providecommand{\xmDefaultPreamble}{xmPreamble.tex}
    \IfFileExists{\xmDefaultPreamble}
    {
        \typeout{Loading Ximera defaultPreamble \xmDefaultPreamble}
        \input{\xmDefaultPreamble}
        \makeatletter
    }{
        \typeout{Info: No default preamble loaded (\xmDefaultPreamble)}
    }
\providecommand{\xmDefaultPrintstyle}{xmPrintstyle.sty}
%% REVIEW PROPOSAL C/B — PDF-only guard and independent printstyle feature replace tikzexport gate.
% REVIEW OLD: \iftikzexport\else   % only in PDF
% REVIEW OLD:   \ifxmLoadPrintstyle
% REVIEW OLD:     \IfFileExists{\xmDefaultPrintstyle}
% REVIEW OLD:     {
% REVIEW OLD:         \typeout{Loading Ximera defaultPrintstyle \xmDefaultPrintstyle}
% REVIEW OLD:         \input{\xmDefaultPrintstyle}
% REVIEW OLD:         \makeatletter
% REVIEW OLD:     }{
% REVIEW OLD:         \typeout{Info: No default printstyle loaded (\xmDefaultPrintstyle)}
% REVIEW OLD:     }
% REVIEW OLD:   \fi
% REVIEW OLD: \fi
% REVIEW OLD: 
%% BLOAT REVIEW B61 [KEEP]: This final author snapshot is deliberately after the default preamble and printstyle. It is not interchangeable with the earlier initialization (B24); check author regressions before changing either.
%% Proposed replacement:
\ifonline\else
  \ifxmLoadPrintstyle
    \IfFileExists{\xmDefaultPrintstyle}
    {
        \typeout{Loading Ximera defaultPrintstyle \xmDefaultPrintstyle}
        \input{\xmDefaultPrintstyle}
        \makeatletter
    }{
        \typeout{Info: No default printstyle loaded (\xmDefaultPrintstyle)}
    }
  \fi
\fi


% REVIEW OLD: \let\xm@defaultAuthor\@author

%% 
%% Copyright (C) 2024 by Bart Snapp <bart.snapp@gmail.com> and Jim Fowler <kisonecat@gmail.com>
%% 
%% This work may be distributed and/or modified under the
%% conditions of the LaTeX Project Public License (LPPL), either
%% version 1.3c of this license or (at your option) any later
%% version.  The latest version of this license is in the file:
%% 
%% http://www.latex-project.org/lppl.txt
%% 
%% This work is "maintained" (as per LPPL maintenance status) by
%% Bart Snapp. The source code can be found at:
%% 
%% https://github.com/XimeraProject/ximeraLatex
%% 
%% This work consists of the file ximera.dtx, the associated files
%% under src/, and a Makefile.
%% 
%% Running "make" generates the derived files README, ximera.pdf, ximera.cls, xourse.cls.
%% 
%% Running "make inst" installs the files in the user's TeX tree.
%% 
%% Running "make install" installs the files in the local TeX tree.
%% 
%%
%% End of file `ximera.cls'.
