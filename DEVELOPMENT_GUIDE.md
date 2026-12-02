# Ximera feature and styling architecture
Agreed direction, 2026-12-02. See [feature inventory](FEATURE_REFERENCE.md), [styling inventory](STYLING_REFERENCE.md), [roadmap](REFACTORING_PROGRESS.md), and [regression plan](REGRESSION_TEST_PLAN.md).

## Goals
Refactor Ximera generally, not merely for MAC1140. Preserve existing default visible output, public syntax, HTML behavior, math, accessibility semantics, IDs and metadata. Deliberate bug fixes must be identifiable separately. MAC1140 will test the author experience using only the public styling API; MAC2233 provides an independent integration test. Do not introduce course-specific hacks in core.

## Architecture
Distinguish individual feature booleans, configuration values (lengths, strings, formats), presentation hooks, and internal state (counters, nesting, flags). Class options are named presets, not competing implementations.
Proposed src/features.dtx declares feature defaults; options.dtx and optionsxourse.dtx map presets to features. Keep functional implementations and their presentation hooks in the owning modules; add configuration.dtx only if useful. Declare defaults before option mappings; forward article options before LoadClass. If a setting must be applied late, record intent early and apply at the latest safe initialization point. Never reset a feature in a downstream functional module. Preserve existing precedence including backend policy, and permit later author overrides where supported. Runtime gates are preferred; use explicit paired begin/end helpers for substantially different implementations and snapshot selected behavior at environment entry. Document initialization-only exceptions. Keep legacy flags during migration; audit direct legacy setters and document compatibility rather than assume it.

## Naming (approved, subject to concrete reasons to revisit)
| Category | Example |
|---|---|
| Public boolean | \ifxmShowCorrectChoiceMarks |
| Public setters | \xmShowCorrectChoiceMarkstrue / \xmShowCorrectChoiceMarksfalse |
| Public value | \xmDefaultImageWidth |
| Public formatting macro | \xmActivityTitleFormat |
| Before/after hook | \xmBeforeActivityTitle |
| Internal implementation | \xm@processActivityTitle |
| Internal state | \ifxm@insidePractice |
| Named LaTeX hook | ximera/activity/before |

Use positive descriptive feature names. Public interface is compatibility-sensitive: document signatures, defaults, timing, scope, backend and examples. Follow existing pre/post outcome hooks as a model. Keep counters, correctness state, labels, metadata, and nesting outside visual hooks. Define commands once where practical; backend adapters can legitimately differ. Do not replace entire commands to alter fonts or decoration.

## Structural processing
Book, part, chapter, activity, practice and internal headings have separate semantic roles. chapterstyle and sectionstyle select role/default hook set rather than redefining maketitle, section and subsection repeatedly. A dispatcher owns counters, reference anchors, ToC, metadata, inclusion, running marks and page-break policy. Rendering receives already determined information. Preserve existing standalone/nested xourse syntax and HTML activity classes. Extract common problem start/end presentation without disturbing nesting or advancing counters twice. Use simple flow or breakable decoration; preserve default-off PDF frames.

## Suppression
Distinguish discarding input from executing without visible output. Test suppress.dtx, discarded boxes and verbatim behavior in text, math and nested contexts. Never assume suppressed content is side-effect-free. SageTeX sequential indexing, writes, counters and labels need tests. Capture already-instantiated results or stable references for answer collection; never replay Sage just to print the appendix. Avoid arbitrary expansion of math tokens during serialization.

## Workflow
Baseline tests before functional refactoring. One reviewable module or feature per commit; regenerate derived outputs from authoritative .dtx sources and ximera.dtx extraction driver; review extraction guards and documentation inclusion. Do not edit only generated .cls/.4ht/.cfg/.ins. Use pinned toolchain and isolated builds. Record actual tests and known failures. Reconcile local course differences before integration; don't overwrite local fixes blindly. Historical MAC1140 preamble styling and Ximera Manual are inspiration, not authoritative designs.

Testing cadence: use narrowly focused checks when batches are ready, and reserve the full 27-case matrix and output comparison for architectural milestones and before promotion. Keep prior baseline directory intact; do not treat a successful focused test as full compatibility. User explicitly requested minimizing expensive full runs after the first feature passed.
