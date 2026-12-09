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
\newif\ifxmShowPracticePaths% Print practice file paths in PDF.
\xmShowPracticePathstrue% Default: show paths.
\newif\ifxmShowLearningOutcomes% Display learning outcome lists.
\xmShowLearningOutcomestrue% Default: show outcomes.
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

%%% Additional presentation switches and internal state
\newif\ifxmIgnoreHiddenIntroSpace% Discard trailing space after a hidden instructor introduction.
\xmIgnoreHiddenIntroSpacefalse% Default: preserve normal spacing.
% Temporary option-processing state only; not a second feature interface.
\newif\ifxm@handoutRequested% Remember handout selection during option processing.
\xm@handoutRequestedfalse% Default: not selected.
\newif\ifxm@useOnlinePresentationPreset% Apply online-oriented presentation, also for special PDF compilation.
\xm@useOnlinePresentationPresetfalse% Default: ordinary PDF presentation.
\let\xm@instructorNotesOverride\relax% No explicit override; follow the preset.
\newif\iffirstinlinechoice% Track the first inline word-choice item.
\firstinlinechoicetrue% Default: first item.

%%% Options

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
\DeclareOption{nooutcomes}{\xmShowLearningOutcomesfalse}% Hide learning outcome lists in PDF.
% Explicit visibility overrides the preset. Hide wins conflicting options.
\DeclareOption{instructornotes}{\let\xm@instructorNotesOverride\xmShowInstructorNotestrue}
\DeclareOption{instructornotes=show}{\let\xm@instructorNotesOverride\xmShowInstructorNotestrue}
\DeclareOption{instructornotes=hide}{\let\xm@instructorNotesOverride\xmShowInstructorNotesfalse}
\DeclareOption{noinstructornotes}{\let\xm@instructorNotesOverride\xmShowInstructorNotesfalse}% Legacy spelling for hide.
\DeclareOption{hints}{\xmShowHintstrue}% Show hints.
\DeclareOption{newpage}{\ifxm@handoutRequested\xmBreakAfterProblemtrue\fi}% Page break after each problem when using handout.
\DeclareOption{numbers}{\xmShowActivityNumberstrue\xmUseActivitySectionNumberstrue}% Number PDF activity titles and prefix internal section numbers.
\DeclareOption{wordchoicegiven}{\xmShowOnlyCorrectWordChoicetrue}% Replace word choices with their correct option (including the historical HTML class-option behavior).
% Obsolete Go-xake option: accept old source without changing presentation.
\DeclareOption{xake}{\ClassWarningNoLine{ximera}{Obsolete xake option ignored; use the normal PDF/HTML compilation workflow}}
% tikzexport is still used by the LuaXake pdfexport compiler as a preset,
% not as a request to run the obsolete TikZ externalization renderer.
\DeclareOption{tikzexport}{\xm@useOnlinePresentationPresettrue}% Select online presentation preset; not the obsolete externalizer.
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{article}}
% Process in declaration order so handout precedes hints/newpage.
\ProcessOptions\relax
\LoadClass{article}

% Preserve the existing online presentation preset. The author manual
% describes the print options as PDF-only; HTML must keep interactive data.
% Explicit online switches (e.g. onlineProblemNumbers) remain independent.
\ifonline
  \xm@useOnlinePresentationPresettrue% Export selected.
\fi
\ifxm@useOnlinePresentationPreset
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
  \xmBreakAfterProblemfalse% Keep continuous.
  \xmShowActivityNumbersfalse% Omit numbers.
  \xmUseActivitySectionNumbersfalse% Use ordinary numbers.
  \xmShowLearningOutcomestrue% Show outcomes.
  \xmIgnoreHiddenIntroSpacefalse% Preserve normal spacing.
\fi

% Apply explicit instructor visibility after all presets.
\xm@instructorNotesOverride

%%% Load Packages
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
\RequirePackage{listings}

\RequirePackage{xkeyval}

\RequirePackage{currfile}
\RequirePackage{comment}
\RequirePackage{gettitlestring}
\RequirePackage{nameref}
\RequirePackage{epstopdf}

% Page-label configuration is load-time only; preserve the explicit PDF option.
\ifonline\else
  \PassOptionsToPackage{pdfpagelabels}{hyperref}
\fi
\RequirePackage{hyperref}
\ifonline\else
  \hypersetup{colorlinks=true,allcolors=blue!30!black}
  \pdfstringdefDisableCommands{\def\hskip{}}% Quiet PDF-string warnings.
\fi
\font\dummyft@=dummy \relax
\def\suppress{%
  \begingroup\par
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
% Create a counter if necessary, then reset it.
\newcommand{\MakeCounter}[1]{%
  \@ifundefined{c@#1}{\newcounter{#1}}{}%
  \setcounter{#1}{0}%
}

% Inherit article's page geometry and paragraph spacing; customize in printstyle.

% Metadata declarations do not produce typeset output.
\newcommand{\license}[1]{}
\newcommand{\acknowledgement}[1]{}

% Taxonomy metadata; leave amsmath's equation \tag unchanged.
\newcommand{\xmTag}[1]{}
% Inline math presentation; leave standard operators and nested styles intact.
% Style hook for inline mathematics.
\newcommand{\xmInlineMathStyle}{\displaystyle}
\everymath{\xmInlineMathStyle}
%% Preserve amsthm's definition-style semantics, including numbered and
%% unnumbered environments, optional notes, references and list handling.
%% Only the PDF style is changed; the HTML adapter retains definition style.
% All theorem hooks receive the environment role; number/title hooks also
% receive the corresponding number or optional title.
% Style hook for before theorem-like environments (including definitions) layout.
\newcommand{\xmBeforeTheoremStyle}[1]{}
% Style hook for theorem-like heading numbers (role, native number, counter name).
\newcommand{\xmTheoremNumberStyle}[3]{\@upn{#2}}% role, native number, counter name
% Style hook for optional theorem-like titles.
\newcommand{\xmTheoremTitleStyle}[2]{{\fontseries\mddefault\upshape(#2)}}
% Style hook for at the start of theorem-like environments (including definitions) body content.
\newcommand{\xmTheoremBodyBegin}[1]{\normalfont}
% Style hook for at the end of theorem-like environments (including definitions) body content.
\newcommand{\xmTheoremBodyEnd}[1]{}
% Style hook for after theorem-like environments (including definitions) layout.
\newcommand{\xmAfterTheoremStyle}[1]{}
\def\th@xmdefinition{\normalfont\thm@headfont{\bfseries}}
% Preserve amsthm's optional-argument parsing, counters, labels, deferred
% heading and list layout. Only the Ximera PDF theorem style runs the hooks.
\ifonline\else
  \let\xm@theoremRole\@empty
  \let\xm@amsthmStart\@thm
  \let\xm@amsthmHeading\@begintheorem
  \let\xm@amsthmEnd\@endtheorem
  \def\@thm#1#2#3{%
    \let\xm@theoremRole\@empty
    \in@{\th@xmdefinition}{#1}%
    \ifin@
      \edef\xm@theoremRole{\@currenvir}%
      \def\xm@theoremCounter{#2}%
      \xmBeforeTheoremStyle{\xm@theoremRole}%
    \fi
    \xm@amsthmStart{#1}{#2}{#3}%
  }
  \def\@begintheorem#1#2[#3]{%
    \ifx\xm@theoremRole\@empty
      \xm@amsthmHeading{#1}{#2}[#3]%
    \else
      % amsthm boxes the heading here; restore the native heading
      % definitions immediately so nested non-Ximera styles cannot inherit ours.
      \let\xm@savedThmHead\thmhead
      \let\xm@savedSwappedHead\swappedhead
      \def\thmhead##1##2##3{%
        \thmname{##1}\thmnumber{\@ifnotempty{##1}{ }\xmTheoremNumberStyle{\xm@theoremRole}{##2}{\xm@theoremCounter}}%
        \thmnote{ \xmTheoremTitleStyle{\xm@theoremRole}{##3}}%
      }%
      \def\swappedhead##1##2##3{%
        \thmnumber{\xmTheoremNumberStyle{\xm@theoremRole}{##2}{\xm@theoremCounter}}%
        \thmname{\@ifnotempty{##2}{~}##1}%
        \thmnote{ \xmTheoremTitleStyle{\xm@theoremRole}{##3}}%
      }%
      \xm@amsthmHeading{#1}{#2}[#3]%
      \let\thmhead\xm@savedThmHead
      \let\swappedhead\xm@savedSwappedHead
      \xmTheoremBodyBegin{\xm@theoremRole}%
    \fi
    \ignorespaces
  }
  \def\@endtheorem{%
    \ifx\xm@theoremRole\@empty\else
      \xmTheoremBodyEnd{\xm@theoremRole}%
    \fi
    \xm@amsthmEnd
    \ifx\xm@theoremRole\@empty\else
      \xmAfterTheoremStyle{\xm@theoremRole}%
    \fi
  }
\fi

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
% Style hook for before proof layout.
\newcommand{\xmBeforeProofStyle}{}
% Style hook for proof heading.
\newcommand{\xmProofTitleStyle}[1]{\itshape \bfseries #1{}\hspace{2ex}}
% Style hook for at the start of proof body content.
\newcommand{\xmProofBodyBegin}{}
% Style hook for at the end of proof body content.
\newcommand{\xmProofBodyEnd}{}
% Style hook for after proof layout.
\newcommand{\xmAfterProofStyle}{}
\ifonline\else
  \renewenvironment{proof}[1][\proofname]{%
    \xmBeforeProofStyle%
    \begin{trivlist}\item[\hskip \labelsep \xmProofTitleStyle{#1}]%
    \xmProofBodyBegin%
  }{%
    \qed\xmProofBodyEnd%
    \end{trivlist}\xmAfterProofStyle%
  }
\fi


% Style hook for before visible styled prompt layout.
\newcommand{\xmBeforePromptStyle}{}
% Style hook for at the start of visible styled prompt body content.
\newcommand{\xmPromptBodyBegin}{\color{gray!50!black}}
% Style hook for at the end of visible styled prompt body content.
\newcommand{\xmPromptBodyEnd}{}
% Style hook for after visible styled prompt layout.
\newcommand{\xmAfterPromptStyle}{}
% HTML prompts are transparent; the PDF renderer uses the ordinary feature switches.
\ifonline
  \newenvironment{prompt}{}{}
\else
  \newcommand{\xm@promptStyledBegin}{\xmBeforePromptStyle\bgroup\xmPromptBodyBegin}
  \newcommand{\xm@promptStyledEnd}{\xmPromptBodyEnd\egroup\xmAfterPromptStyle}
  \newcommand{\xm@promptHiddenBegin}{\Collect@Body\@gobble}
  \newenvironment{prompt}{%
    \ifxmShowPrompts
      \ifxmStylePrompts
        \let\xm@promptBegin\xm@promptStyledBegin
        \let\xm@promptEnd\xm@promptStyledEnd
      \else
        \let\xm@promptBegin\bgroup
        \let\xm@promptEnd\egroup
      \fi
    \else
      \let\xm@promptBegin\xm@promptHiddenBegin
      \let\xm@promptEnd\ignorespacesafterend
    \fi
    \xm@promptBegin
  }{\xm@promptEnd}
\fi
% Style hook for HTML-only content in diagnostic PDFs.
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
  % Finish branch selection before opening the group or hidden box.
  \newcommand{\xm@htmlOnlyEnvBegin}{%
    \ifxmShowHtmlOnlyInPdf
      \expandafter\@firstoftwo
    \else
      \expandafter\@secondoftwo
    \fi
    {\bgroup\xmHtmlOnlyBodyFormat}%
    {\setbox0\vbox\bgroup}%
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

\providecommand{\ifonlineTF}[2]{\htmlOnly{#1}\pdfOnly{#2}}
\newcommand{\preOutcomeLine}{\item }
\newcommand{\postOutcomeLine}{}
\newcommand{\preOutcomeBlock}{After completing this content, students should be able to: \begin{itemize}}
\newcommand{\postOutcomeBlock}{\end{itemize} So go forth and learn!}

\newcommand{\outcomeHeader}{Goals for this Section}
% ximera.4ht defines \xm@outcomeHtmlBegin and replaces the begin/end hooks.
% Keep the HTML outcomeBlock customization point available before the author
% preamble; its adapter implementation is installed before rendering.
\newcommand{\xm@outcomeBegin}{}
\newcommand{\xm@outcomeEnd}{}
\ifonline
  \providecommand{\outcomeBlock}{\xm@outcomeHtmlBegin}
\fi

\newwrite\outcomefile
\immediate\openout\outcomefile=\jobname.oc
% ximera.cfg replaces \outcome for HTML metadata/inline outcome markup.
\newcommand{\outcome}[1]{%
  \immediate\write\outcomefile{\expandafter\unexpanded\expandafter{\preOutcomeLine #1} \expandafter\unexpanded\expandafter{\postOutcomeLine}}
}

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


\MakeCounter{problem}
% Create the current depth counter if needed, without typesetting anything.
\def\xm@ensureProblemDepthCounter{%
  \ifcsname c@depth\Roman{problem@Depth}Count\endcsname
  \else
    \newcounter{depth\Roman{problem@Depth}Count}%
  \fi
}
\def\xm@leaveProblemDepth{%
  \edef\xm@childDepthCounter{depth\@Roman{\numexpr\value{problem@Depth}+1\relax}Count}%
  \ifcsname c@\xm@childDepthCounter\endcsname
    \ifnum\value{\xm@childDepthCounter}>0\relax
      \setcounter{\xm@childDepthCounter}{0}%
    \fi
  \fi
  \addtocounter{problem@Depth}{-1}%
}
% Select the displayed counter format at a particular nesting depth.
% Unconfigured depths use decimal numbers. Formats take a counter name.
\newcommand{\xmSetProblemNumberFormat}[2]{%
  \expandafter\def\csname xm@problemNumberFormat@\number\numexpr#1\relax\endcsname{#2}%
}
% Read the current number without advancing any counters.
\newcommand{\xmReadProblemNumber}{\xm@readProblemNumberAtDepth{1}}
\def\xm@readProblemNumberAtDepth#1{%
  \ifcsname xm@problemNumberFormat@#1\endcsname
    \csname xm@problemNumberFormat@#1\endcsname{depth\@Roman{#1}Count}%
  \else
    \arabic{depth\@Roman{#1}Count}%
  \fi
  \ifnum#1<\c@problem@Depth
    .\expandafter\xm@readProblemNumberAtDepth\expandafter{\number\numexpr#1+1\relax}%
  \fi
}
% Style hook for before problem-like environments layout.
\newcommand{\xmBeforeProblemStyle}{}
% Style hook for displayed hierarchical problem number.
\newcommand{\xmProblemNumberStyle}{\xmReadProblemNumber}
% Style hook for at the start of problem-like environments body content.
\newcommand{\xmProblemBodyBegin}{\slshape}
% Style hook for at the end of problem-like environments body content.
\newcommand{\xmProblemBodyEnd}{}
% Style hook for after problem-like environments layout.
\newcommand{\xmAfterProblemStyle}{}
%%%%%% Configure various problem environment commands
\MakeCounter{problem@Depth}

%%%% Configure environments start content
\newcommand{\problemEnvironmentStart}[2]{%
\stepcounter{problem@Depth}%
\xm@ensureProblemDepthCounter
\stepcounter{depth\Roman{problem@Depth}Count}%
\xmBeforeProblemStyle%
\begin{trivlist}%
\item[\hskip\labelsep\sffamily\bfseries\GetTranslation{#2} \xmProblemNumberStyle]%
\xmProblemBodyBegin
}
%%%%% Configure environments end content %%%%%%
\newcommand{\problemEnvironmentEnd}{%
\xmProblemBodyEnd%
\xm@leaveProblemDepth
\end{trivlist}%
\xmAfterProblemStyle%
\ifxmBreakAfterProblem
  \newpage
\fi
}
%% Add a simple command that handles all the problem creation aspects:
\newcommand{\createProblemEnv}[2]{% This is a nice command to define a new problem-like environment for a content-author.
% Historical optional spacing argument is accepted but has no layout effect.
\newenvironment{#1}[1][]%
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
% Visible auxiliary text blocks share a layout, but not styling or visibility.
% The enclosing environment group owns its end action, even when nested.
\newcommand{\xm@visibleAuxBlock}[5]{%
  \def\xm@auxEnd{#4\end{trivlist}#5}%
  #1%
  \begin{trivlist}%
  #2%
  #3%
}
\newcommand{\xm@hiddenAuxBlock}[1]{%
  \def\xm@auxEnd{\egroup#1}%
  \setbox0\vbox\bgroup
}

% Style hook for before visible hint layout.
\newcommand{\xmBeforeHintStyle}{}
% The current PDF hint heading has no numeric component.
% Style hook for translated hint heading (currently unnumbered).
\newcommand{\xmHintNumberStyle}[1]{\small\slshape\bfseries #1:\hspace{2ex}}
% Style hook for at the start of visible hint body content.
\newcommand{\xmHintBodyBegin}{\small\slshape}
% Style hook for at the end of visible hint body content.
\newcommand{\xmHintBodyEnd}{}
% Style hook for after visible hint layout.
\newcommand{\xmAfterHintStyle}{}
\newenvironment{hint}{%
  \ifxmShowHints
    \xm@visibleAuxBlock{\xmBeforeHintStyle}%
      {\item[\hskip \labelsep\xmHintNumberStyle{\GetTranslation{Hint}}]}%
      {\xmHintBodyBegin}{\xmHintBodyEnd}{\xmAfterHintStyle}%
  \else
    \xm@hiddenAuxBlock{\ignorespacesafterend}%
  \fi
}{\xm@auxEnd}

% Abstracts are optional. Ignore whitespace and empty paragraphs when
% deciding whether to render one; retain the actual body of nonempty abstracts.
\let\theabstract\@empty
\ExplSyntaxOn
\cs_new_protected:Npn \xm@abstractIfBlankTF #1
  {
    \group_begin:
      \tl_set:Nn \l_tmpa_tl {#1}
      \tl_remove_all:Nn \l_tmpa_tl {\par}
      \tl_if_blank:VTF \l_tmpa_tl
        { \group_end: \use_i:nn }
        { \group_end: \use_ii:nn }
  }
\ExplSyntaxOff
% Store the body for the PDF title renderer, even after the abstract
% environment's own group closes. Xourse resets/restores it per inclusion.
\RenewDocumentEnvironment{abstract}{+b}{%
  \xm@abstractIfBlankTF{#1}
    {\global\let\theabstract\@empty}
    {\protected@xdef\theabstract{#1}}%
}{}
% Author metadata defaults to empty. Xourse inherits it through grouped inclusion.
\let\@author\@empty
\def\author#1{\gdef\@author{#1}}

% Format only the printed author text, not the surrounding label or title.
% Style hook for author text within its local rendering group.
\newcommand{\xmAuthorTextStyle}{}
\newcommand{\xmRenderAuthorText}[1]{%
  \begingroup
  % LaTeX's standard \and opens a new author tabular; here it is plain text.
  \def\and{and }%
  \xmAuthorTextStyle
  #1%
  \endgroup
}
% Style hook for printed author attribution including its label.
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
          \noindent\rule\z@\footnotesep\xmAuthorAttributionFormat{\xmRenderAuthorText{\@author}}%
          \@finalstrut\strutbox\par
          \color@endgroup
        }%
      \fi
    \fi
  }%
}

\let\title\relax
\newcommand{\title}[1][]{{\protected@xdef\@pretitle{#1}}\protected@xdef\@title}

\title{}

\newcounter{titlenumber}
\renewcommand{\thetitlenumber}{\arabic{titlenumber}}
\setcounter{titlenumber}{0}

%% Page marks are evaluated at shipout, retaining the legacy numbering flag.
% Style hook for running page header title.
\newcommand{\xmRunningTitleFormat}[3]{\textsl{#1#2#3}}
% Style hook for running page number.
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
% Style hook for collection cover page.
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
% Style hook for spacing between activities in continuous layout.
\def\xmBetweenActivities{\par\vspace{\topsep}}
% Style hook for printed practice file path.
\def\xmPracticePathFormat#1{\texttt{\detokenize{#1}}}
%% Title renderers accept metadata and a number, not counter/ToC operations.
% Style hook for activity pretitle.
\newcommand{\xmActivityPretitleFormat}[1]{{\flushleft\large\bfseries #1\par\vspace{-1em}}}
% Style hook for activity title.
\newcommand{\xmActivityTitleFormat}[3]{{\flushleft\LARGE\bfseries {#1}{#2}#3 \par }}

% Style hook for chapter pretitle.
\newcommand{\xmChapterPretitleFormat}[1]{{\flushleft\small\sffamily\bfseries#1\par\vspace{-1.5em}}}
% Style hook for chapter title.
\newcommand{\xmChapterTitleFormat}[2]{{\flushleft\LARGE\sffamily\bfseries#1\hspace{1em}#2 \par }}
% Style hook for section pretitle.
\newcommand{\xmSectionPretitleFormat}[1]{{\flushleft\small\sffamily\bfseries#1\par\vspace{-1.5em}}}
% Style hook for section title.
\newcommand{\xmSectionTitleFormat}[2]{{\flushleft\Large\sffamily\bfseries#1\hspace{1em}#2 \par}}
% Style hook for printed title abstract.
\newcommand{\xmTitleAbstractFormat}[1]{\vskip .6em\noindent\textit#1}
% Style hook for spacing after the title abstract.
\newcommand{\xmAfterTitleAbstract}{\par\vspace{2em}}
% Style hook for activity table-of-contents entry.
\newcommand{\xmActivityToCFormat}[2]{\if\relax\detokenize{#1}\relax#2\else#1~#2\fi}
% Style hook for chapter table-of-contents entry.
\newcommand{\xmChapterToCFormat}[2]{\textbf{#1\hspace{1em}#2}}
% Style hook for section table-of-contents entry.
\newcommand{\xmSectionToCFormat}[2]{#1\hspace{1em}#2}

% Style hook for practice title rendering.
\newcommand{\xmPracticeTitleFormat}[4]{#4}
% Default title renderer; xourse locally selects practice rendering when needed.
\def\xm@renderRoleTitle#1#2#3#4{#4}

\def\xm@processActivityTitle{%
  \addtocounter{titlenumber}{1}%
  \xmActivityPretitleFormat{\@pretitle}\space
  \ifxmShowActivityNumbers
    \xm@renderRoleTitle{activity}{\thetitlenumber}{\@title}{\xmActivityTitleFormat{\thetitlenumber}{\hspace{1em}}{\@title}}%
    \space\phantomsection
    \addcontentsline{toc}{section}{\xmActivityToCFormat{\thetitlenumber}{\@title}}%
  \else
    \xm@renderRoleTitle{activity}{}{\@title}{\xmActivityTitleFormat{}{\hspace{0em}}{\@title}}%
    \space\phantomsection
    \addcontentsline{toc}{section}{\xmActivityToCFormat{}{\@title}}%
  \fi
  \ifx\theabstract\@empty\else
    {\xmTitleAbstractFormat{\theabstract}\par}%
  \fi
  \setcounter{problem}{0}\setcounter{section}{0}\setcounter{subsection}{0}%
  \ifx\theabstract\@empty\else\xmAfterTitleAbstract\fi
  \xm@printAuthorAttribution
}
\def\xm@processChapterTitle{%
  \addtocounter{titlenumber}{1}%
  \xmChapterPretitleFormat{\@pretitle}%
  \xm@renderRoleTitle{chapter}{\thetitlenumber}{\@title}{\xmChapterTitleFormat{\thetitlenumber}{\@title}}%
  \phantomsection\addcontentsline{toc}{section}{\xmChapterToCFormat{\thetitlenumber}{\@title}}%
  \ifx\theabstract\@empty\else
    {\xmTitleAbstractFormat{\theabstract}\par}%
  \fi
  \setcounter{problem}{0}\setcounter{section}{0}%
  \ifx\theabstract\@empty\else\xmAfterTitleAbstract\fi
}
%% Named heading implementations, installed at the historical section-title boundary.
% Style hook for internal section headings under the legacy section role.
\newcommand{\xmSectionRoleHeadingStyle}{\normalfont\large\bfseries}
% Style hook for internal subsection headings under the legacy section role.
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
  \xmSectionPretitleFormat{\@pretitle}%
  \xm@renderRoleTitle{section}{\thetitlenumber.\thesectiontitlenumber}{\@title}{\xmSectionTitleFormat{\thetitlenumber.\thesectiontitlenumber}{\@title}}%
  \phantomsection\addcontentsline{toc}{section}{\xmSectionToCFormat{\thetitlenumber.\thesectiontitlenumber}{\@title}}%
  \ifx\theabstract\@empty\else
    {\xmTitleAbstractFormat{\theabstract}\par}%
  \fi
  \setcounter{subsection}{0}%
  \ifx\theabstract\@empty\else\xmAfterTitleAbstract\fi
  \let\section\xm@sectionRoleSection
  \let\subsection\xm@sectionRoleSubsection
}
%% The public command dispatches to the selected role. A role selection also
%% restores the dispatcher if an author or the book cover replaced maketitle,
%% as the legacy chapterstyle/sectionstyle commands did.
% Keep the selected processor late-bound so later preamble customizations apply.
\def\xm@titleProcessor{\xm@processActivityTitle}
\def\xm@dispatchTitle{\xm@titleProcessor}
\let\maketitle\xm@dispatchTitle
%% BLOAT REVIEW B27 [REMOVE?]: The ifx check only avoids assigning maketitle to the dispatcher when it already has that meaning. An unconditional let is simpler and normally equivalent in the same scope; verify local/global grouping and legacy author overrides.
\def\xm@selectTitleProcessor#1{%
  \def\xm@titleProcessor{#1}%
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
% xourse.4ht consumes these role strings when emitting activity cards.
\ifxm@useOnlinePresentationPreset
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
% Style hook for default image width.
\newcommand{\xmDefaultImageWidth}{3in}
% Style hook for printed image layout.
\newcommand{\xmImageFormat}[2]{\begin{center}\resizebox{#1}{!}{#2}\end{center}}
\NewEnviron{image}[1][\xmDefaultImageWidth]{%
  \xmImageFormat{#1}{\BODY}%
}
\newcommand{\alt}[1]{}       %% Deprecated

%% BLOAT REVIEW B30 [POLICY]: Legacy xmaltprint existence and xmShowPrintedAltText are two gates for the same output. Consolidate only after deciding whether undefining xmaltprint must remain supported; similar issue for link footnotes below.
\providecommand\xmaltprint{}
%% use \undef\xmaltprint to NOT have \xmalt output in the PDF
% Style hook for printed image alternative text.
\newcommand{\xmPrintedAltTextFormat}[1]{{\footnotesize\color{gray}Alt text: #1}}
% ximera.4ht replaces this PDF alt-text presentation for HTML.
\newcommand{\xmalt}[1]{%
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
% Style hook for JavaScript listings.
\newcommand{\xmJavaScriptListingOptions}{numbers=left,frame=lines,label=JavaScript,labelposition=topline}
\ifonline
\DefineVerbatimEnvironment{javascript}{Verbatim}{numbers=left,frame=lines,label=JavaScript,labelposition=topline}
\else
\DefineVerbatimEnvironment{javascript}{Verbatim}{xmListingOptions=JavaScript}
\fi


% Style hook for inline JavaScript fallback.
\newcommand{\xmInlineJavaScriptFormat}[1]{\mbox{\texttt{\detokenize{#1}}}}
\def\js#1{\xmInlineJavaScriptFormat{#1}}


\define@key{interactive}{id}{\def\interactive@id{#1}}
\setkeys{interactive}{id=}
%% Generic printed web-resource presentation receives the resource role,
%% literal destination and legacy renderer. The third argument executes once
%% by default, preserving URL token handling and line breaking.
% Style hook for printed interactive resource links.
\newcommand{\xmResourceLinkFormat}[3]{#3}
% Style hook for generic interactive fallback.
\newcommand{\xmInteractiveFormat}[2]{Interactive}
\newcommand{\includeinteractive}[2][]{
\setkeys*{interactive}{#1}%
\ifthenelse{\equal{\interactive@id}{}}{}{\recordvariable{\interactive@id}}
\xmInteractiveFormat{#1}{#2}
}

%% BLOAT REVIEW B32 [SIMPLIFY]: Resource renderers repeat destination literals in the generic hook and the legacy URL renderer. A helper taking role, label and destination once may reduce duplication; preserve detokenization and URL catcodes, especially googleSheet and URL line breaking.
% Style hook for GeoGebra fallback.
\newcommand{\xmGeoGebraFormat}[3]{\xmResourceLinkFormat{geogebra}{https://www.geogebra.org/m/#1}{GeoGebra link: \url{https://www.geogebra.org/m/#1}}}
\newcommand{\geogebra}[3]{\xmGeoGebraFormat{#1}{#2}{#3}}
% Style hook for Doenet fallback.
\newcommand{\xmDoenetFormat}[3]{\xmResourceLinkFormat{doenet}{https://beta.doenet.org/activityViewer/#1}{Doenet link: \url{https://beta.doenet.org/activityViewer/#1}}}
\newcommand{\doenet}[3]{\xmDoenetFormat{#1}{#2}{#3}}%
% Style hook for Desmos fallback.
\newcommand{\xmDesmosFormat}[3]{\xmResourceLinkFormat{desmos}{https://www.desmos.com/calculator/#1}{Desmos link: \url{https://www.desmos.com/calculator/#1}}}
\newcommand{\desmos}[3]{\xmDesmosFormat{#1}{#2}{#3}}
% Style hook for Desmos 3D fallback.
\newcommand{\xmDesmosThreeDFormat}[3]{\xmResourceLinkFormat{desmosThreeD}{https://www.desmos.com/3d/#1}{Desmos3D link: \url{https://www.desmos.com/3d/#1}}}
\newcommand{\desmosThreeD}[3]{\xmDesmosThreeDFormat{#1}{#2}{#3}}
% Style hook for Google Sheets fallback.
\newcommand{\xmGoogleSheetFormat}[5]{%
  \xmResourceLinkFormat{googleSheet}{https://docs.google.com/spreadsheets/d/#1}{Google Spreadsheet link: \expandafter\url{\detokenize{https://docs.google.com/spreadsheets/d/#1}}}%
}
\newcommand{\googleSheet}[5]{\xmGoogleSheetFormat{#1}{#2}{#3}{#4}{#5}}


% Style hook for graph fallback.
\newcommand{\xmGraphFormat}[2]{\text{Graph of $#2$}}
\newcommand{\graph}[2][]{\xmGraphFormat{#1}{#2}}


% Style hook for before Hallmos text fallback layout.
\newcommand{\xmBeforeHallmosStyle}{}
% Style hook for at the start of Hallmos text fallback body content.
\newcommand{\xmHallmosBodyBegin}{\par\noindent}
% Style hook for at the end of Hallmos text fallback body content.
\newcommand{\xmHallmosBodyEnd}{\par}
% Style hook for after Hallmos text fallback layout.
\newcommand{\xmAfterHallmosStyle}{}
% Style hook for Hallmos fallback rendering.
\newcommand{\xmHallmosFormat}[2]{\xmBeforeHallmosStyle\xmHallmosBodyBegin #2\xmHallmosBodyEnd\xmAfterHallmosStyle}
\newcommand{\hallmos}[2][]{\xmHallmosFormat{#1}{#2}}
\newenvironment{hallmosEnv}[1][]{\xmBeforeHallmosStyle\xmHallmosBodyBegin}{\xmHallmosBodyEnd\xmAfterHallmosStyle}
%% \link[name]{url}   (opens in new tab)
%% \link*[name]{url}   (opens in *same* tab)  (this was default behaviour for \link till 2025/06))
%%  In PDF  \link[name]{url} uses \href but adds a Footnote with the url
%%  The footnote is not added after  \let\xmLinkHasFootnote\undefined
\def\xmLinkHasFootnote{1}
% Style hook for link footnote text.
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


% Style hook for YouTube fallback.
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

% Style hook for fixed answer-line width.
\newcommand{\answerFormatLength}{2cm}
%% Presentation values; existing named answer renderers remain the public
%% selection interface. These are evaluated at each use.
% Style hook for answer-line thickness.
\newcommand{\xmAnswerRuleThickness}{0.4pt}
% Style hook for flexible answer-box scale.
\newcommand{\xmAnswerFlexibleScale}{2}
% Style hook for visible answer color.
\newcommand{\xmAnswerColor}{blue}
% Style hook for given-answer annotation.
\newcommand{\xmGivenAnswerAnnotation}{\scriptstyle\mathrm{given}}
% Style hook for dotted answer placeholder.
\newcommand{\xmAnswerDots}{\ldots\ldots}

% Style hook for dotted answer renderer.
\newcommand{\answerFormatDots}[1]{\xmAnswerDots}
% Style hook for fixed-width answer-line renderer.
\newcommand{\answerFormatLine}[1]{\protect\rule{\answerFormatLength}{\xmAnswerRuleThickness}}
% Style hook for content-width answer-line renderer.
\newcommand{\answerFormatFlexibleLine}[1]{\protect\rule{\widthof{$#1$}*\xmAnswerFlexibleScale}{\xmAnswerRuleThickness}}
% Style hook for content-width blank answer box.
\newcommand{\answerFormatFlexibleBox}[1]{\fbox{\scalebox{\xmAnswerFlexibleScale}{\phantom{$#1$}}}}

% Style hook for plain answer renderer.
\newcommand{\answerFormatPlain}[1]{\ensuremath{#1}}
% Style hook for colored answer renderer.
\newcommand{\answerFormatBlue}[1]{\color{\xmAnswerColor}\ensuremath{#1}}
% Style hook for boxed answer renderer.
\newcommand{\answerFormatBoxed}[1]{\fbox{\ensuremath{#1}}}
% Style hook for boxed given-answer renderer.
\newcommand{\answerFormatBoxedGiven}[1]{\underset{\xmGivenAnswerAnnotation}{\fbox{\ensuremath{#1}}}}

% Style hook for handout answer renderer selection.
\let\handoutAnswerFormat\answerFormatDots
% Style hook for default answer renderer selection.
\let\defaultAnswerFormat\answerFormatBlue
% Style hook for given-answer renderer selection.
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
% Style hook for correct-choice symbol.
\newcommand{\xmCorrectChoiceMark}{\checkmark}
% Style hook for correct-choice mark in lists.
\newcommand{\xmChoiceListMarkFormat}{\,\xmCorrectChoiceMark\,}
% Style hook for correct-choice mark inline.
\newcommand{\xmChoiceInlineMarkFormat}{\xmCorrectChoiceMark\ignorespaces}
% Style hook for choice item content.
\newcommand{\xmChoiceItemFormat}[1]{#1}
% Style hook for before multiple choice layout.
\newcommand{\xmBeforeMultipleChoiceStyle}{}
% Style hook for at the start of multiple choice body content.
\newcommand{\xmMultipleChoiceBodyBegin}{}
% Style hook for at the end of multiple choice body content.
\newcommand{\xmMultipleChoiceBodyEnd}{}
% Style hook for after multiple choice layout.
\newcommand{\xmAfterMultipleChoiceStyle}{}
% Style hook for before select-all layout.
\newcommand{\xmBeforeSelectAllStyle}{}
% Style hook for at the start of select-all body content.
\newcommand{\xmSelectAllBodyBegin}{}
% Style hook for at the end of select-all body content.
\newcommand{\xmSelectAllBodyEnd}{}
% Style hook for after select-all layout.
\newcommand{\xmAfterSelectAllStyle}{}
% Style hook for opening word-choice delimiter.
\newcommand{\xmWordChoiceOpen}{(\hspace{-.25em} }
% Style hook for separator between word choices.
\newcommand{\xmWordChoiceSeparator}{/ }
% Style hook for spacing after a word-choice item.
\newcommand{\xmWordChoiceAfterItem}{\hspace{-.25em}\ignorespaces}
% Style hook for closing word-choice delimiter.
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
\xmBeforeMultipleChoiceStyle%
\begin{trivlist}
\item[\hskip \labelsep\small\bfseries \GetTranslation{Multiple Choice}:]\hfil
\xmMultipleChoiceBodyBegin%
\begin{enumerate}
}{%
\end{enumerate}%
\xmMultipleChoiceBodyEnd%
\end{trivlist}%
\xmAfterMultipleChoiceStyle%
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


\newenvironment{selectAll}[1][]{%
  \xmBeforeSelectAllStyle%
  \begin{trivlist}\item[\hskip \labelsep\small\bfseries \GetTranslation{Select All Correct Answers}:]\hfil
  \xmSelectAllBodyBegin%
  \begin{enumerate}%
}{%
  \end{enumerate}%
  \xmSelectAllBodyEnd%
  \end{trivlist}%
  \xmAfterSelectAllStyle%
}



% Style hook for before visible solution layout.
\newcommand{\xmBeforeSolutionStyle}{}
% Style hook for at the start of visible solution body content.
\newcommand{\xmSolutionBodyBegin}{}
% Style hook for at the end of visible solution body content.
\newcommand{\xmSolutionBodyEnd}{}
% Style hook for after visible solution layout.
\newcommand{\xmAfterSolutionStyle}{}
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
  \xm@ifShowSolutions
    \ifonline
      \xm@visibleAuxBlock{}{\item[\hskip \labelsep\bfseries \GetTranslation{Solution}:\hspace{2ex}]}{}{}{}%
    \else
      \xm@visibleAuxBlock{\xmBeforeSolutionStyle}%
        {\item[\hskip \labelsep\bfseries \GetTranslation{Solution}:\hspace{2ex}]}%
        {\xmSolutionBodyBegin}{\xmSolutionBodyEnd}{\xmAfterSolutionStyle}%
    \fi
  \else
    \xm@hiddenAuxBlock{}%
  \fi
}{\xm@auxEnd}

\newcommand{\PH@Command}{}
% Style hook for printed validator text.
\newcommand{\xmValidatorFormat}[1]{\mbox{\texttt{\detokenize\expandafter{#1}}}}
\newenvironment{validator}[1][]{
\def\PH@Command{#1}% Use PH@Command to hold the content and be a target for "\expandafter" to expand once.
\xmValidatorFormat{\PH@Command}% Now expand PH@Command once and then detokenize.
}{}
% Style hook for before visible feedback layout.
\newcommand{\xmBeforeFeedbackStyle}{}
% Style hook for displayed feedback condition.
\newcommand{\xmFeedbackTitleStyle}[1]{(\expandafter\texttt{#1}):\hspace{2ex}}
% Style hook for at the start of visible feedback body content.
\newcommand{\xmFeedbackBodyBegin}{\small\slshape}
% Style hook for at the end of visible feedback body content.
\newcommand{\xmFeedbackBodyEnd}{}
% Style hook for after visible feedback layout.
\newcommand{\xmAfterFeedbackStyle}{}
%% BLOAT REVIEW B47 [SIMPLIFY]: Hint, solution, feedback, freeResponse and instructor blocks share visible/hidden end dispatch and boxed hidden bodies. A small common internal block helper could replace repeated mechanics. Preserve each environment's label/body styling, end-space handling, depth counter and excluded-answer scopes.
%% REVIEW PROPOSAL D — Feedback uses common helper; retain translated condition and the separate .4ht feedback adapter.
% REVIEW OLD: \newcommand{\xm@feedbackVisibleEnd}{\xm@endStyledBlock{feedback}}
% REVIEW OLD: \newcommand{\xm@feedbackHiddenEnd}{\egroup}
% REVIEW OLD: \newenvironment{feedback}[1][attempt]{%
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
  \ifxmShowFeedback
    \edef\PH@Command{\GetTranslation{#1}}%
    \xm@visibleAuxBlock{\xmBeforeFeedbackStyle}%
      {\item[\hskip \labelsep\small\slshape\bfseries \GetTranslation{Feedback}\xmFeedbackTitleStyle{\PH@Command}]}%
      {\xmFeedbackBodyBegin}{\xmFeedbackBodyEnd}{\xmAfterFeedbackStyle}%
  \else
    \xm@hiddenAuxBlock{}%
  \fi
}{\xm@auxEnd}

% REVIEW G: freeResponse tests \boolean{#1}; [given] therefore refers to this
% named boolean. It is not the answer key ans@given, which defaults false.
% Preserve [given] until author syntax and the online counterpart are reviewed.
\newboolean{given} %% required for freeResponse
\setboolean{given}{true} %% could be replaced by a key=value pair later if needed

% Style hook for before visible free response layout.
\newcommand{\xmBeforeFreeResponseStyle}{}
% Style hook for at the start of visible free response body content.
\newcommand{\xmFreeResponseBodyBegin}{}
% Style hook for at the end of visible free response body content.
\newcommand{\xmFreeResponseBodyEnd}{}
% Style hook for after visible free response layout.
\newcommand{\xmAfterFreeResponseStyle}{}
%% REVIEW PROPOSAL D — Free response uses shared helper; preserve bare item for undecorated given responses.
% REVIEW OLD: \newcommand{\xm@freeResponseVisibleEnd}{\xm@endStyledBlock{freeResponse}}
% REVIEW OLD: \newcommand{\xm@freeResponseHiddenEnd}{\egroup}
%% BLOAT REVIEW B49 [SIMPLIFY]: FreeResponse repeats visible begin and body formatting in its given/non-given branches. Compute visibility and label once or share a visible helper, preserving bare item for undecorated given content and hidden-body behavior.
% REVIEW OLD: \newenvironment{freeResponse}[1][false]{%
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
  \ifthenelse{\boolean{#1}}{%
    \ifxmDecorateGivenFreeResponses
      \xm@visibleAuxBlock{\xmBeforeFreeResponseStyle}%
        {\item[\hskip \labelsep\bfseries \GetTranslation{Free Response (Given)}:\hspace{2ex}]}%
        {\xmFreeResponseBodyBegin}{\xmFreeResponseBodyEnd}{\xmAfterFreeResponseStyle}%
    \else
      \xm@visibleAuxBlock{\xmBeforeFreeResponseStyle}{\item}%
        {\xmFreeResponseBodyBegin}{\xmFreeResponseBodyEnd}{\xmAfterFreeResponseStyle}%
    \fi
  }{%
    \ifxmShowFreeResponses
      \xm@visibleAuxBlock{\xmBeforeFreeResponseStyle}%
        {\item[\hskip \labelsep\bfseries \GetTranslation{Free Response}:\hspace{2ex}]}%
        {\xmFreeResponseBodyBegin}{\xmFreeResponseBodyEnd}{\xmAfterFreeResponseStyle}%
    \else
      \xm@hiddenAuxBlock{}%
    \fi
  }%
}{\xm@auxEnd}

% Style hook for code listings.
\newcommand{\xmCodeListingOptions}{numbers=left,frame=lines,label=Code,labelposition=topline}
\ifonline
\DefineVerbatimEnvironment{code}{Verbatim}{numbers=left,frame=lines,label=Code,labelposition=topline}
\else
\DefineVerbatimEnvironment{code}{Verbatim}{xmListingOptions=Code}
\fi
% Style hook for Python listings.
\newcommand{\xmPythonListingOptions}{numbers=left,frame=lines,label=Python,labelposition=topline}
\ifonline
\DefineVerbatimEnvironment{python}{Verbatim}{numbers=left,frame=lines,label=Python,labelposition=topline}
\else
\DefineVerbatimEnvironment{python}{Verbatim}{xmListingOptions=Python}
\fi
% Style hook for JavaScript code listings.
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
% Style hook for dialogue speaker labels.
\newcommand{\xmDialogueLabelFormat}[1]{\hspace{\labelsep}\textbf{#1:}}
% Style hook for before dialogue layout.
\newcommand{\xmBeforeDialogueStyle}{}
% Style hook for at the start of dialogue body content.
\newcommand{\xmDialogueBodyBegin}{}
% Style hook for at the end of dialogue body content.
\newcommand{\xmDialogueBodyEnd}{}
% Style hook for after dialogue layout.
\newcommand{\xmAfterDialogueStyle}{}
\newenvironment{dialogue}{%
   \xmBeforeDialogueStyle%
   \renewcommand\descriptionlabel[1]{\xmDialogueLabelFormat{##1}}
   \xmDialogueBodyBegin%
   \begin{description}%
}{%
   \end{description}%
   \xmDialogueBodyEnd%
   \xmAfterDialogueStyle%
}

%% BLOAT REVIEW B52 [SIMPLIFY]: Instructor labels and blocks already share an internal begin routine. Further generalization should use the same helper as B47 only if the special hanging decoration and intro end whitespace remain unchanged.
% Style hook for before visible instructor introduction layout.
\newcommand{\xmBeforeInstructorIntroStyle}{}
% Style hook for at the start of visible instructor introduction body content.
\newcommand{\xmInstructorIntroBodyBegin}{}
% Style hook for at the end of visible instructor introduction body content.
\newcommand{\xmInstructorIntroBodyEnd}{}
% Style hook for after visible instructor introduction layout.
\newcommand{\xmAfterInstructorIntroStyle}{\par\addvspace{.5ex}\nobreak\noindent\hung}
% Style hook for before visible instructor notes layout.
\newcommand{\xmBeforeInstructorNotesStyle}{}
% Style hook for at the start of visible instructor notes body content.
\newcommand{\xmInstructorNotesBodyBegin}{}
% Style hook for at the end of visible instructor notes body content.
\newcommand{\xmInstructorNotesBodyEnd}{}
% Style hook for after visible instructor notes layout.
\let\xmAfterInstructorNotesStyle\xmAfterInstructorIntroStyle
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
\newcommand{\xm@instructorBegin}[6]{%
  \xm@ifShowInstructorNotes
    \ifonline
      \xm@visibleAuxBlock{}{\item[\hskip \labelsep\bfseries \GetTranslation{#1}:\hspace{2ex}]}%
        {}{}{\par\addvspace{.5ex}\nobreak\noindent\hung}%
    \else
      \xm@visibleAuxBlock{#3}{\item[\hskip \labelsep\bfseries \GetTranslation{#1}:\hspace{2ex}]}%
        {#4}{#5}{#6}%
    \fi
  \else
    \xm@hiddenAuxBlock{#2}%
  \fi
}
\newenvironment{instructorIntro}{%
  \ifxmIgnoreHiddenIntroSpace
    \let\xm@introHiddenEnd\ignorespacesafterend
  \else
    \let\xm@introHiddenEnd\relax
  \fi
  \xm@instructorBegin{Instructor Introduction}{\xm@introHiddenEnd}%
    {\xmBeforeInstructorIntroStyle}{\xmInstructorIntroBodyBegin}{\xmInstructorIntroBodyEnd}{\xmAfterInstructorIntroStyle}%
}{\xm@auxEnd}
\newenvironment{instructorNotes}{%
  \xm@instructorBegin{Instructor Notes}{}%
    {\xmBeforeInstructorNotesStyle}{\xmInstructorNotesBodyBegin}{\xmInstructorNotesBodyEnd}{\xmAfterInstructorNotesStyle}%
}{\xm@auxEnd}

% Style hook for XKCD fallback content.
\newcommand{\xmXkcdFormat}[1]{#1}
\newcommand{\xkcd}[1]{\xmXkcdFormat{#1}}

%% BLOAT REVIEW B53 [DUPLICATE]: These two colorlet definitions are repeated verbatim after the MathJax export setup. No intervening class code explicitly consumes these colors; check package/adapter side effects before retaining just one pair.
\colorlet{textColor}{black} % since textColor is referenced below
\colorlet{background}{white} % since background is referenced below

%% pretty-foldable
% Style hook for before foldable layout.
\newcommand{\xmBeforeFoldableStyle}{}
% Style hook for at the start of foldable body content.
\newcommand{\xmFoldableBodyBegin}{}
% Style hook for at the end of foldable body content.
\newcommand{\xmFoldableBodyEnd}{}
% Style hook for after foldable layout.
\newcommand{\xmAfterFoldableStyle}{}
% Style hook for before expandable layout.
\newcommand{\xmBeforeExpandableStyle}{}
% Style hook for expandable title (omitted by default in PDF).
\newcommand{\xmExpandableTitleStyle}[1]{}% PDF historically omits this title.
% Style hook for at the start of expandable body content.
\newcommand{\xmExpandableBodyBegin}{}
% Style hook for at the end of expandable body content.
\newcommand{\xmExpandableBodyEnd}{}
% Style hook for after expandable layout.
\newcommand{\xmAfterExpandableStyle}{}
% Style hook for unfoldable content.
\def\xmUnfoldableFormat#1{#1}
\newenvironment{foldable}{%
  \xmBeforeFoldableStyle\xmFoldableBodyBegin%
}{%
  \xmFoldableBodyEnd\xmAfterFoldableStyle%
}

%% pretty-expandable
% ximera.4ht supplies the HTML expandable renderer.
\ifdefined\xmNotExpandableAsAccordion
\newenvironment{expandable}{\xmBeforeExpandableStyle\xmExpandableBodyBegin}{\xmExpandableBodyEnd\xmAfterExpandableStyle}
\else
\newenvironment{expandable}[2]{\xmBeforeExpandableStyle\xmExpandableTitleStyle{#2}\xmExpandableBodyBegin}{\xmExpandableBodyEnd\xmAfterExpandableStyle}
\fi

\newcommand{\unfoldable}[1]{\xmUnfoldableFormat{#1}}


% Style hook for before leash layout.
\newcommand{\xmBeforeLeashStyle}{}
% Style hook for at the start of leash body content.
\newcommand{\xmLeashBodyBegin}[1]{}
% Style hook for at the end of leash body content.
\newcommand{\xmLeashBodyEnd}{}
% Style hook for after leash layout.
\newcommand{\xmAfterLeashStyle}{}
\newenvironment{leash}[1]{%
  \xmBeforeLeashStyle\xmLeashBodyBegin{#1}%
}{%
  \xmLeashBodyEnd\xmAfterLeashStyle%
}


%% BLOAT REVIEW B54 [KEEP]: Optional SageTeX loading is an availability guard, not redundant: ordinary materials can compile without SageTeX. The HTML export and PDF cache logic must tolerate absence.
\IfFileExists{sagetex.sty}{\RequirePackage{sagetex}}{}

% Style hook for Sage input listings.
\newcommand{\xmSageCellListingOptions}{numbers=left,frame=lines,label=SAGE,labelposition=topline}
\ifonline
\DefineVerbatimEnvironment{sageCell}{Verbatim}{numbers=left,frame=lines,label=SAGE,labelposition=topline}
\else
\DefineVerbatimEnvironment{sageCell}{Verbatim}{xmListingOptions=SageCell}
\fi

% Style hook for Sage output listings.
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
% Style hook for before accordion layout.
\newcommand{\xmBeforeAccordionStyle}{}
% Style hook for at the start of accordion body content.
\newcommand{\xmAccordionBodyBegin}{}
% Style hook for at the end of accordion body content.
\newcommand{\xmAccordionBodyEnd}{}
% Style hook for after accordion layout.
\newcommand{\xmAfterAccordionStyle}{}
% Style hook for before accordion item layout.
\newcommand{\xmBeforeAccordionItemStyle}{}
% Style hook for at the start of accordion item body content.
\newcommand{\xmAccordionItemBodyBegin}{}
% Style hook for at the end of accordion item body content.
\newcommand{\xmAccordionItemBodyEnd}{}
% Style hook for after accordion item layout.
\newcommand{\xmAfterAccordionItemStyle}{}
%% BLOAT REVIEW B57 [KEEP]: The apparently redundant HTML accordion definition is explicitly required by the MathJax export hook's serialized begin macro. Do not unify it with the PDF hooks without baked HTML comparison.
%% Keep the original empty HTML definition: the MathJax export hook
%% serializes the begin macro before the real HTML adapter replaces it.
\ifonline
\newenvironment{accordion}{%
}{%
}
\else
\newenvironment{accordion}{%
  \xmBeforeAccordionStyle\xmAccordionBodyBegin%
}{%
  \xmAccordionBodyEnd\xmAfterAccordionStyle%
}
\fi
%% pretty-accordion
% Style hook for accordion item headings.
\newcommand{\xmAccordionItemTitleStyle}[1]{\paragraph{#1}}
\newenvironment{accordion-item}[1][]{%
  \xmBeforeAccordionItemStyle%
  \ifxmShowAccordionHeadings\xmAccordionItemTitleStyle{#1}\fi
  \xmAccordionItemBodyBegin%
}{%
  \xmAccordionItemBodyEnd\xmAfterAccordionItemStyle%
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
