# Observed PDF accessibility findings — 2026-12-10

Environment: user-executed tests on TeX Live 2026 (LuaHBTeX 1.24.0),
veraPDF 1.30.4 and Poppler 26.01.0, LuaLaTeX with UA-2 tagging and mathml-SE.

- Initial corpus: native article and native amsthm passed; deliberately
  untagged article was rejected as expected. Minimal Ximera failed only
  ISO 14289-2:2024 8.11.1 test 1 (missing dc:title); supplying explicit
  metadata made the minimal case pass.
- A01: both comprehensive documents failed with two excess paragraph
  begin hooks, before styling PR #284 (c2ee200) and on the current baseline
  (12bfeb0). Title-only isolation reproduced the failure; replacing
  either unpaired flushleft declaration with raggedright reduced the
  imbalance to one, replacing both eliminated it and passed UA-2,
  including author/abstract. This confirms an inherited title defect.
- A02: article with titlesec and both historical and current Ximera
  produced P instead of H1/H2; all passed veraPDF. Native article,
  article with titleps, and temporary Ximera using titleps all produced
  nested Sect and H1/H2/H1. Dependency-only correction is committed
  separately at 7729097436d766d237522f92dd286489b4ad0f2d.
- Combined temporary class substitutions (six flushleft occurrences
  and titleps) compiled the core, theorem and styled theorem fixtures.
  All passed UA-2, with title and author metadata populated automatically,
  native H1 tags, and matching visible theorem structure for default and
  tested style. This is evidence for the experimental combination,
  not a test of the dependency-only commit or arbitrary styles.
- Isolated definition/theorem trees contained Sect, Caption, Lbl, and
  paragraph content. Proof and nested problems exposed list structures
  and labels. Poppler reported MathML element type and ListNumbering
  warnings; cause and assistive-technology impact remain unverified.
- Native article title was a P, not a Title structure element, with
  correct XMP title and creator. Do not mandate a Title tag by itself.

The permanent isolation fixtures reproduce the key heading and title
experiments without temporarily patching the class. This commit changes
tests and documentation only. The expanded corpus and new semantic unit
tests have not yet been executed in the user's environment. Remaining:
Xourse hierarchy, starred/role-specific headings, MathML, alt text,
links/tables, broader styles and HTML/keyboard/accessibility checks.
