# A01 — Balance title paragraph hooks

This candidate changes only the six default activity, chapter and section
title/pretitle formatting hooks, in src/title.dtx and the generated class.
Replace the unpaired \flushleft environment-opening command with scoped
\raggedright. Preserve argument signatures, font, spacing, local groups,
paragraph endings, counters, title processors, anchors, ToC operations
and role dispatch. No heading semantics or authoring syntax change.

Evidence:
- Historical pre-#284 class and current class both failed tagged activity
  title compilation with the same paragraph-hook imbalance.
- Isolated activity title overrides of either pretitle or title removed
  one excess begin; both together compiled and passed UA-2, including
  author and abstract.
- Temporary six-hook replacement combined with titleps passed the core,
  theorem and styled theorem fixtures.
- The baseline collection default role fixture failed with automatic
  begin 11 and end 5. A fixture-local six-hook override compiled and
  passed UA-2. The titleps-only candidate had the same collection case
  outcomes as the baseline; role hierarchy still failed even with the
  local paragraph workaround.

The exact committed correction awaits tagged execution, existing PDF/HTML
functional tests, docstrip verification and visual spacing comparison.
The custom collection role titles still lack verified semantic heading
hierarchy (A09). Do not conflate that separate gap with this correction.
No upstream merge or release is authorized by this experiment.
