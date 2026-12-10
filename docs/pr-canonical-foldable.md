# Canonical foldable disclosure

Depends on the foundational gateway and PDF styling PRs. This is the deliberate public migration from several overlapping interfaces to one canonical environment.

\begin{foldable}[title={Worked example},initial=closed]
  The body is always printed in PDF.
\end{foldable}

The title may also be bare, e.g. [Worked example]; use explicit braced title= for commas or equals. Initial state is open by default, configurable with \xmFoldableDefaultOpenfalse. Empty title gives no PDF heading and uses the HTML label Additional content. HTML uses native details/summary with unique IDs and distinct classes. Invalid, duplicate and unknown keys are rejected; there is no class= option.

Retired author interfaces: expandable, accordion, accordion-item, unfoldable, leash, and their generic disclosure switches. Replace each independent accordion item by a foldable with its title. A group of foldables does not guarantee that only one is open. A scrollable leash is not equivalent to disclosure; use an appropriate document structure rather than silently changing its semantics. Keep specialized hints and their legacy server markup separate. This candidate preserves hint-depth tracking and the old named colors until their own cleanup.

Review upstream and representative external author use before merging. Browser keyboard/assistive-technology and server compatibility checks are still needed. The integrated implementation passed the foldable acceptance fixture; this isolated candidate needs its own exact regeneration, default batch, and browser checks. Do not merge on the integrated test evidence alone.
