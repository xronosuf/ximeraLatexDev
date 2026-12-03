# Regression testing plan
Status: proposed, not yet executed. Capture baseline before functional changes.

Create a broad representative activity fixture, shared preamble, child activities, practice tiles, and nested xourse fixture. Include all supported commands/environments discovered during module review (including recovered features), nested problems, optional arguments, labels, ToC, outcomes, mathematical answers, choice types, given answers, hints/solutions/feedback, instructor notes, images/TikZ, links/footnotes, interactive embeds, verbatim, Sage and JavaScript. Use deterministic values, local assets and stable dates; avoid requiring live network. Isolate cases needing incompatible options or special dependencies. A single omnibus document is valuable but not sufficient for initialization and nesting cases.

Pin baseline commit, container digest, TeX engine/version, packages/fonts, locale, jobname, random seed, environment variables and build flags. Ensure TEXINPUTS and recorder logs select intended repo files rather than installed classes. Regenerate classes in a separate clean directory; compare with tracked artifacts, document mismatches. Run sufficient LaTeX passes for references/ToC/outcomes; run Sage externally if needed. Preserve baseline logs and outputs, ideally via CI artifact or separate baseline store; do not commit large PDFs without agreement.

## Comparison
Aim for identical rendered pages under unchanged defaults. Raw PDF binary equality is not required when timestamps, trailer IDs, object order or metadata differ. Compare page count and dimensions, normalized text and coordinates, fixed-resolution raster pixels, and relevant links/labels/metadata. Investigate every visual difference; approved bug fixes need explicit expected-output updates. Check warnings, missing references, overflows, clipping and generated aux files. For HTML compare normalized DOM, math, correctness/data attributes, numbering, IDs/links, accessibility markup, embedded scripts and metadata; normalize only known nondeterministic fields. Exercise actual bake and direct compilation, not just generated HTML source inspection.

## Matrix
- Default activity, xourse, nested xourse; options individually and targeted combinations (handout+hints/newpage/instructornotes, numbers, noauthor, nooutcomes, wordchoicegiven, onlineProblemNumbers, notoc, nonewpage, xake, tikzexport, forwarded article options).
- HTML same matrix where relevant; confirm options actually received and backend resets. Verify onlineProblemNumbers on consolidated source.
- Explicit post-class feature setters, local scoping, paired environment state, hook argument contract.
- Default-off frames and opt-in breakable frames; nested overflow limitations.
- SageTeX .sage/.sout sequencing; hidden answers, suppressed feedback, no duplicate Sage calls in appendix, stale-cache detection, shared session setup, deterministic generation. Check .gitignore before tracking selected cache files.
- Regression for recovered features: HaLLMos, SagePlot inert HTML, expandable footnotes, hierarchical numbering, MathJax RGB export.
- Real course smoke tests: MAC2233 synchronized baseline and MAC1140 after reconciliation; compare online and PDF; user compiles full book as needed.

Record command, commit, environment, result, artifacts, approved deviations and unresolved blockers in REFACTORING_PROGRESS.md. No claim of passing tests without actual execution.

Initial smoke and docstrip verification complete in Codespace. Expanded compile-and-capture matrix and course bake instructions under tests/regression/; new cases not executed. Capture baseline outputs and compare using same toolchain/fixtures before changing package behavior. No full visual/DOM comparator implemented yet.

## Successful option matrix
2026-12-02: all 27 PDF and 27 direct HTML matrix cases passed in the Codespace after correcting the malformed abstract end tokens in both new fixtures (2fb0420). No package code changed. Baseline outputs /tmp/ximera-matrix.G1Y3JBOM retained in user's container; manifest and toolchain.txt are the run provenance. Conservative comparator added at 25fd46052e3bb1440938402e50b512b3443f57e5; it compares identical fixture inputs, rasterized PDF pages/text, HTML tokens and sidecars/assets, but still needs execution in the target environment. Compile success is not semantic verification of every option. Actual course bake, runtime video credit, visual baseline review and promotion remain pending. No functional feature refactoring yet.

## End-of-feature checkpoint (candidate)
Run check-generated.sh, all prior focused runners and check-remaining-switches.sh, then run the unchanged 27-case matrix and compare to /tmp/ximera-matrix.G1Y3JBOM. If comparisons differ, diagnose by artifact and affected case first; rerun only cases selected by XM_MATRIX_CASES for bisection or fix verification. The new fixture files are separate from the matrix inputs. See REFACTORING_PROGRESS.md for feature commit boundaries and the known setter repair. No promotion until the full comparison and independent real-course gates pass.

## Completed feature-control regression gate (2026-12-02)
Final verified revision c664d40: 27/27 PDF and 27/27 direct HTML builds PASS; comparator 27/27 matches, zero require review using the narrow --allow-feature-migration exception against original baseline 2fb0420. All other comparator checks remain strict. Three actual baked HTML fixture streams matched exactly at 9750463. All 29 extracted switches passed focused target-toolchain tests. Use the final corrected matrix as the next-phase behavior reference; retain the original baseline for historical comparison. No further matrix run is needed before structural work begins. Real-course, Sage, staging runtime and production promotion gates remain separate and incomplete.
