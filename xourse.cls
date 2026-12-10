%%
%% This is file `xourse.cls',
%% generated with the docstrip utility.
%%
%% The original source files were:
%%
%% ximera.dtx  (with options: `classXourse')
%% src/optionsxourse.dtx  (with options: `classXourse')
%% src/activity.dtx  (with options: `classXourse')
%% src/sectioning.dtx  (with options: `classXourse')
%% src/logo.dtx  (with options: `classXourse')
%% src/graded.dtx  (with options: `classXourse')
%% ------------:| ------------------------------------------------------------
%%       ximera:| Simultaneously writing print and online interactive materials
%%       Author:| Jim Fowler and Oscar Levin and Jason Nowell and Wim Obbels and Hans Parshall and Bart Snapp
%%       E-mail:| bart.snapp@gmail.com
%%      License:| Released under the LaTeX Project Public License v1.3c or later
%%          See:| http://www.latex-project.org/lppl.txt
%% 
\NeedsTeXFormat{LaTeX2e}[1999/12/01]
\ProvidesClass{xourse}
 [2024/05/12 v1.5.1
 Combining Ximera activities into Xourses]


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% UPSTREAM REVIEW GUIDE: baseline XimeraProject/ximeraLatex master 52cf7ce; candidate d2ed267.
%% UPSTREAM REVIEW Only marked regions contain active-code differences (or nearby removed code).
%% UPSTREAM REVIEW Unmarked code matches upstream after ignoring comments and outer whitespace.
%% UPSTREAM REVIEW These are temporary manual-review annotations; remove after review, before docstrip sync.
%% UPSTREAM REVIEW BEGIN XC01 -- Collection options and forwarding
%% UPSTREAM REVIEW XC01: Upstream used negative flags ifnotoc and ifnonewpage. The current positive feature
%% UPSTREAM REVIEW XC01: flags belong to xourse, default to a ToC and activity page breaks, and keep the
%% UPSTREAM REVIEW XC01: original option spellings. Other options still pass to ximera. The older REVIEW OLD
%% UPSTREAM REVIEW XC01: lines below describe an intermediate compatibility bridge, not live upstream code.
%% UPSTREAM REVIEW XC01: Review the ownership, naming and option timing; don't restore the bridge merely
%% UPSTREAM REVIEW XC01: because it is commented here.
%% REVIEW PROPOSAL C — Pass documented xourse options to ximera; feature defaults and options live in one place.
% REVIEW OLD: \newif\ifnotoc
% REVIEW OLD: \notocfalse
% REVIEW OLD: \let\xm@legacyNoTocTrue\notoctrue
% REVIEW OLD: \let\xm@legacyNoTocFalse\notocfalse
% REVIEW OLD: \def\notoctrue{\xm@legacyNoTocTrue\ifdefined\xmShowBookTOCfalse\xmShowBookTOCfalse\fi}
% REVIEW OLD: \def\notocfalse{\xm@legacyNoTocFalse\ifdefined\xmShowBookTOCtrue\xmShowBookTOCtrue\fi}
% REVIEW OLD: \DeclareOption{notoc}{\notoctrue}
% REVIEW OLD: \newif\ifnonewpage
% REVIEW OLD: \nonewpagefalse
% REVIEW OLD: \let\xm@legacyNoNewPageTrue\nonewpagetrue
% REVIEW OLD: \let\xm@legacyNoNewPageFalse\nonewpagefalse
% REVIEW OLD: \def\nonewpagetrue{\xm@legacyNoNewPageTrue\ifdefined\xmBreakAfterActivityfalse\xmBreakAfterActivityfalse\fi}
% REVIEW OLD: \def\nonewpagefalse{\xm@legacyNoNewPageFalse\ifdefined\xmBreakAfterActivitytrue\xmBreakAfterActivitytrue\fi}
% REVIEW OLD: \DeclareOption{nonewpage}{\nonewpagetrue}
%% Proposed replacement:
%% MANUAL REVIEW PENDING: Review xourse.cls after the ximera.cls housekeeping pass.
%% Collection-only options belong here.
\newif\ifxmShowXourseTOC
\xmShowXourseTOCtrue% Automatically print a table of contents after the xourse title page. Default: include ToC.
\DeclareOption{notoc}{\xmShowXourseTOCfalse}
\newif\ifxmBreakAfterActivity% Start a new PDF page after an included activity.
\xmBreakAfterActivitytrue% Default: break pages.
\DeclareOption{nonewpage}{\xmBreakAfterActivityfalse}
% Remaining shared options are forwarded to ximera below.
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{ximera}}
\ProcessOptions\relax
\LoadClass{ximera}
%% UPSTREAM REVIEW END XC01

%% UPSTREAM REVIEW BEGIN XC02 -- Included author scope and preamble suppression
%% UPSTREAM REVIEW XC02: Upstream only neutralized document/documentclass and restored input at the included
%% UPSTREAM REVIEW XC02: document boundary. Current code also replaces author locally so included files inherit
%% UPSTREAM REVIEW XC02: the collection's live author unless they explicitly supply one. The captured input and
%% UPSTREAM REVIEW XC02: maketitle aliases remain as before. Review group scope and the assumption that the
%% UPSTREAM REVIEW XC02: included source has its own document environment.
%% Inclusion is already grouped. Inherit the live collection author and
%% make any explicit activity author assignment local to that group.
\newcommand{\xm@setIncludedAuthor}[1]{\def\@author{#1}}
\newcommand{\skip@preamble}{%
    % REVIEW OLD: \xm@beginActivityAuthor
    \let\author\xm@setIncludedAuthor%
    \let\document\relax\let\enddocument\relax%
    \newenvironment{document}{\let\input\otherinput}{}%
    \renewcommand{\documentclass}[2][subfiles]{}}
\let\otherinput\input
\let\othermaketitle\maketitle
%% UPSTREAM REVIEW END XC02
%% UPSTREAM REVIEW BEGIN XC03 -- Book title processor
%% UPSTREAM REVIEW XC03: Upstream typeset the cover inline in maketitle; now xmBookTitleFormat in ximera.cls
%% UPSTREAM REVIEW XC03: renders the same default cover, with xmRenderAuthorText scoping author separators.
%% UPSTREAM REVIEW XC03: Page style, clearpage, optional ToC and restoring the captured activity maketitle stay
%% UPSTREAM REVIEW XC03: here. The positive ToC flag replaces ifnotoc. Review the two successive clearpage
%% UPSTREAM REVIEW XC03: commands and the one-shot maketitle restoration; these are inherited behavior, not new
%% UPSTREAM REVIEW XC03: formatting.
%% The cover renderer owns only visible title-page content. The processor
%% retains page style, page transitions, ToC policy and the one-shot legacy
%% restoration of the captured activity title command.
\def\xm@processBookTitle{ %
\pagestyle{empty}
\xmBookTitleFormat{\@title}{\xmRenderAuthorText{\@author}}{\@date}%
\clearpage
% REVIEW OLD: \ifxmShowBookTOC
\ifxmShowXourseTOC
  \tableofcontents\clearpage
  \clearpage
\fi
\pagestyle{main}
\let\maketitle\othermaketitle
}
\renewcommand{\maketitle}{\xm@processBookTitle}
\relax
%% UPSTREAM REVIEW END XC03

%% UPSTREAM REVIEW BEGIN XC04 -- Shared activity/practice inclusion and pagination
%% UPSTREAM REVIEW XC04: Upstream had separate activity definitions for nonewpage and separate practice
%% UPSTREAM REVIEW XC04: definitions for handout; xake replaced both with no-ops. Current code shares input
%% UPSTREAM REVIEW XC04: processing and chooses the role renderer locally. It saves, clears and restores the
%% UPSTREAM REVIEW XC04: globally stored abstract, while the local author setter prevents metadata leakage.
%% UPSTREAM REVIEW XC04: Activity pagination uses the feature flag and xmBetweenActivities; practice path
%% UPSTREAM REVIEW XC04: display is independent of handout and uses xmPracticePathFormat. Practice keeps the
%% UPSTREAM REVIEW XC04: historical lack of an automatic final page break. The obsolete xake no-ops are gone.
%% UPSTREAM REVIEW XC04: Review input suppression/restoration boundaries, key application, nested input
%% UPSTREAM REVIEW XC04: handling and grouped role/metadata state. Cross-check title dispatch and hooks in
%% UPSTREAM REVIEW XC04: ximera.cls, plus card-only behavior in xourse.4ht.
%% Select the renderer locally instead of tracking a parallel practice Boolean.
\let\xm@ordinaryRoleTitle\xm@renderRoleTitle
\def\xm@practiceRoleTitle#1#2#3#4{\xmPracticeTitleFormat{#1}{#2}{#3}{#4}}
%% Shared inclusion processor. Keep key application and input restoration
%% at their historical caller boundaries (including pagination).
\def\xm@inputActivityFile#1#2{%
  \renewcommand{\input}[1]{}%
  \begingroup
    #1\skip@preamble
    % Abstracts belong to the included file, not to the collection or
    % a preceding activity. Restore the surrounding value after the input.
    \let\xm@savedAbstract\theabstract
    \global\let\theabstract\@empty
    \otherinput{#2}%
    \global\let\theabstract\xm@savedAbstract
  \endgroup
}
\def\xm@finishActivityInclusion{%
  \ifxmBreakAfterActivity\clearpage\else\xmBetweenActivities\fi
}
\newcommand{\activity}[2][]{%
  \setkeys{activity}{#1}
  \xm@inputActivityFile{\let\xm@renderRoleTitle\xm@ordinaryRoleTitle}{#2}%
  \xm@finishActivityInclusion
  \let\input\otherinput}
\relax

\newcommand{\practice}[2][]{\ifxmShowPracticePaths\xmPracticePathFormat{#2}\else\space\fi%
  \setkeys{practice}{#1}%!!!!!
  \xm@inputActivityFile{\let\xm@renderRoleTitle\xm@practiceRoleTitle}{#2}%
  \let\input\otherinput}
\relax
%% UPSTREAM REVIEW END XC04

%% UPSTREAM REVIEW NOTE: The remaining ToC entry layout, logo command and graded environment match upstream
%% UPSTREAM REVIEW NOTE: active code.
\renewcommand*\l@section{\@dottedtocline{1}{1.5em}{4.2em}}
\renewcommand*\l@subsection{\@dottedtocline{2}{3.8em}{4.2em}}
\newcommand*{\logo}[1]{%
  \ifx\@onlypreamble\@notprerr
    \ClassError{xourse}{logo can only be used in the preamble}
      {Move your logo command to the preamble}
  \else %
    \IfFileExists{#1}%
      {\gdef\xourse@logo{#1}}%
      {\ClassError{xourse}{logo file does not exist}
        {To use logo, make sure that the referenced image file exists}}%
  \fi%
}


\newenvironment{graded}[1]{}{}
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
%% End of file `xourse.cls'.
