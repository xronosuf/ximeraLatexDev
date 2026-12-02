# Refactoring roadmap and progress
2026-12-02 — documentation and branch initialization only.

## Baseline correction / synchronization finding
New branch work/feature-and-styling-refactor initially created from development 820d6539f229b1174a0ab82ed5fc1955a3232ed9 (2025-07-03). Investigation found this is not the intended consolidated development state. Fast-forwarded new branch to work/ximera-consolidation-20261116 head 3d65f81cca3e28c546633da4804278f679cbf974 (2026-12-01), descendant 69 commits ahead of development, zero behind. No existing branch or course changed.
- 33c0c019c0c73149f5503dd44dc999a503050e9b: combined recovered HaLLMos, inert SagePlot, expandable footnotes, hierarchical numbering and PDF nesting features.
- 6a0187435a025a8917200d3173e57317a663a342: frames opt-in, default false, breakable outer frames.
- 3d65f81cca3e28c546633da4804278f679cbf974: MathJax RGB export.
- MAC1140 test commits c3fc108fb172833e42ffb6b1fea08102fab88497 and 6f1bf9e9c72a3eabc0711f6d529ace9df69b3e40 were never integrated into rewrite head 93c50ea175286562482946680435c2560e0b67e7 (compare diverged, test branch 2 commits not in rewrite). Current MAC1140 shares 101 package files, 68 identical to consolidated baseline; 94 identical to older development. Later local generated-file changes include chapter outcomes experiments (a3c240570164f64e599d624dc8af2a51cac10477, 375da992ad3eccf808c81f1d39f89877717f0d81) and RGB export. Reconcile all local-only changes; don't replace blindly.
- MAC2233 rewrite 7b1df9ffef5385bcb42abdcea6ed9e2dca188c55 matches all 106 shared package blobs at consolidated head. Its main has no .ximera_local tree. Other courses not yet checked.
- Original consolidation landed on work/test branches; central development promotion and MAC1140 rewrite integration did not happen. Exact reason not established. Consider promotion separately after verification and approval; avoid force pushes.
- Initial audit on older development is provisional for modules that differ; re-audit against consolidated baseline before implementation.

## Phases
| Phase | Work | Status |
|---|---|---|
| 0 | Record decisions, source inventory and baseline provenance | Initial docs written |
| 1 | Reconcile course snapshots; audit consolidated source, all options, public commands, booleans, generated guards, build paths | Partial source audit; no sync yet |
| 2 | Build omnibus + nested fixtures; capture baseline PDF/HTML and option behavior; verify generation | Planned |
| 3 | Feature declarations/preset mapping; checkmark proof of concept; incrementally migrate other features | Planned |
| 4 | Title/part/chapter/activity/practice semantic dispatch and style hooks; preserve refs, ToC, nesting | Planned |
| 5 | Problem/theorem/answer/hint/feedback/solution hooks; preserve recovered features | Planned |
| 6 | Remaining module hooks and backend review, API documentation | Planned |
| 7 | MAC1140 author-facing printstyle, static Sage and QR, optional answer appendix; exercise API gaps | Planned |
| 8 | MAC2233 and other course compatibility, production validation, eventual promotion | Planned |

Known issues: noinstructornotes sets same flag as instructornotes; legacy nooutcomes not modern outcomes; handout-dependent definitions fixed at class load; choice correctness reset entangled with marking; title redefinitions and counter references; onlyPdf grouping; dummy qrlink prevents later providecommand; raw code/paths in print; Sage cache and indexing; nested box limitations. Verify consolidated implementation before fixing; separate bug fixes from mechanical refactors.
No compilation/tests or functional edits performed in initial documentation pass. No guide claims public proposed hooks are implemented.

## Follow-up synchronization audit
See [SYNC_AUDIT.md](SYNC_AUDIT.md). Candidate baseline fixes and initial regression fixtures are isolated on `work/ximera-baseline-reconciliation-20261202`. User approved restoring Xronos DIV video markup. Compilation, author behavior reconciliation, course sync and promotion still pending. No functional refactoring started.

## Author attribution and staged sync
See updated SYNC_AUDIT.md. Candidate author fix 4abd4a6, test-only follow-up 990c7619. Local PDF targeted tests passed; full candidate docstrip and PDF/HTML regression pending. Both course test branches have 106/106 matching package blobs and modes, active branches untouched. Phase 1 staged sync complete for MAC1140/MAC2233, acceptance and phase 2 blocked on candidate toolchain checks. No functional feature refactor begun.

## Codespace initial smoke result (2026-12-02)
Actual course Codespace (v2.7.2-full) ran 12 PDF fixtures, extra shared-default PDF, 12 HTML fixtures and video markup check without reported failures at 275e618. First HTML run failed due to test harness omitting .ids sidecars; copying them fixed the minimal video case and all subsequent HTML compiles. Old runner returned 1 only because pdftotext was absent; no system upgrade performed. 24a999e added mutool fallback, user reran all author assertions against /tmp/ximera-smoke.m7Yzoj9l and reported PASS. Nonfatal MuPDF ICC warnings. First docstrip check showed only blank-line/comment differences, corrected from reported diff in central a3b4796fa53732f48cbba31ad6fdac28bc44acfa; exact match rerun pending. Both course trial branches updated to this snapshot: MAC1140 0163631ad21f6e66b95319a603925bad877bcd84 and MAC2233 c42ba45e690a622cfc10c4572cc6562c29f18be6. Rechecked all 106 blobs and modes match on each. No active course or development branch advanced. Initial compile/author gate passed; remaining exact docstrip verification, actual course PDF/bake checks and staging video-credit validation (markup is not a runtime credit check). Full option matrix and baseline artifact comparisons remain to be implemented before feature refactors.

## Docstrip verification and expanded baseline
User ran check-generated.sh at a3b4796: all five generated files exact MATCH, exit 0. Initial 12 PDF/12 HTML smoke and author assertions already passed in the actual Codespace. New baseline commit 3e1d0e786e91c16920178ceaa1ebe56853393db6 adds 27-case option matrix, recovered-feature fixture and course-check instructions, no functional package changes. Both course test branches remain 106/106 matching. This merge integrates tested reconciliation code and new fixtures with refactoring documentation, without changing development/master or active course branches. Pending: matrix execution, real course bake/PDF check and staging video-credit check; capture baseline artifacts before first feature migration. Known existing wrapper mutates container TEXMF symlink; use explicit local Lua/TeX paths or disposable container, never publish during checks.

## Successful option matrix
2026-12-02: all 27 PDF and 27 direct HTML matrix cases passed in the Codespace after correcting the malformed abstract end tokens in both new fixtures (2fb0420). No package code changed. Baseline outputs /tmp/ximera-matrix.G1Y3JBOM retained in user's container; manifest and toolchain.txt are the run provenance. Conservative comparator added at 25fd46052e3bb1440938402e50b512b3443f57e5; it compares identical fixture inputs, rasterized PDF pages/text, HTML tokens and sidecars/assets, but still needs execution in the target environment. Compile success is not semantic verification of every option. Actual course bake, runtime video credit, visual baseline review and promotion remain pending. No functional feature refactoring yet.

## First feature migration (candidate)
User confirmed comparator self-check 27/27. Introduced src/features.dtx before options; source/driver/installer and generated class updated together. First feature is independent correct-choice mark visibility, with backwards-compatible legacy handout setter mapping, shared rendering helper and public mark symbol hook. Choice correctness state is reset independently of whether printed; this is an intentional internal fix to prevent stale state after local toggles. HTML choice implementation unchanged. No other feature migrated. Exact docstrip and candidate-vs-baseline visual/HTML comparison pending. No active course or development changes. Real course bake/runtime video tests remain outstanding.

First feature commits 9f898d8 (implementation), 9b2a8fd and 0f70197 (focused tests and explicit scope setup). Isolated local article+TeX macro reproduction of the changed feature/choice code passed all mark-count assertions in default and simulated handout modes; representative legacy/new list/inline choice output at 144 dpi was byte-identical as raster PNG in each mode. This is not compilation of the exact full candidate Ximera package: local environment has an older installed Ximera and the tests used the extracted macro code with simplified choice environments. Full target environment check-generated.sh, check-choice-marks.sh and matrix comparison remain pending. No changes to active course branches. The feature is deliberately PDF-presentation-only for normal choices; legacy direct handout setters update the feature to retain compatibility.

## First migration accepted in Codespace
User reports exact docstrip 5/5, focused default and handout PDF assertions + HTML correctness PASS, full 27/27 PDF and HTML matrix compile and 27/27 saved-output comparator matches against /tmp/ximera-matrix.G1Y3JBOM (candidate /tmp/ximera-matrix.9YwuoPYr, de8abda). This verifies equivalent captured artifacts for the tested configurations, not complete real-course or server runtime behavior. User requests running the full matrix as infrequently as practical; use local focused checks and group related migrations, full suite at major gates before promotion. Second batch adds independent ordinary-answer visibility, given-answer decoration, print activity author attribution, break-after-problem, and online problem numbering. Generated output updated from matching edits, exact target docstrip and runtime tests pending. No active course/development changes.

## Third migration candidate
Added hint, solution, feedback and instructor block switches with runtime PDF gates, matched end dispatch and small label/body hooks. Kept legacy option mappings and hidden-box execution; intentional changes are runtime application of previously initialization-only PDF visibility and proper parsing of optional hidden feedback argument. Legacy hintLevel tracking policy retained. HTML overrides unchanged, solution/instructor initial HTML visibility preserved. No active course branches changed. Full compile/regression not yet run. User wants grouped checkpoints; new focused tests will cover these and the previous presentation batch.

Local isolated article+TeX test using the new environment macros and simple translations compiled and passed PDF extracted-text checks for visible/hidden content, nesting, mid-environment changes and hint depth. No actual candidate class/HTML compile yet. Added block-visibility.tex and targeted runner (four PDF and two HTML cases) to verify real toolchain semantics. Combine with previous presentation checks; full matrix deferred per user preference.

Follow-up local raster comparison of old/new isolated article block implementations across seven legacy preset combinations (default, handout, hints, handout+hints, instructornotes, handout+instructornotes, handout+hints+instructornotes) identified an 8.85pt horizontal shift after hidden hints in the handout-only sample. Restored legacy space tokens in hint begin/end around depth updates; all seven samples then rendered identically at 144 dpi. Nested visibility/text assertions still passed. This is isolated macro testing using simplified translations and a stub bottom decoration, not the full candidate Ximera class or full course test. Intentional whitespace tokens documented in source. Next gate: check-generated, check-presentation-switches, check-block-visibility in Codespace. No full matrix requested yet.

## Fourth migration candidate
Added prompts, ordinary free responses, given-free-response decoration, correct-only word choice presentation and normal activity numbers. Explicit prompt/free response runtime dispatch preserves collecting vs executed hidden body distinction; matched closing implementations. Legacy wordchoicegiven HTML behavior deliberately unchanged, chapter/section title numbering and section counter representation deferred. Source/generated pair edits; exact docstrip and target runtime tests pending. Batch targeted testing with the previous two batches at user's request. No promotion or course changes.

Fourth migration targeted gate: `bash tests/regression/check-response-switches.sh` (two PDF cases, one HTML case). Local isolated article using the candidate prompt/freeResponse macros and word-choice backend conditional compiled and verified nested suppression, hidden prompts in math, non-execution of hidden prompt body, execution of hidden free-response body exactly once, given responses remaining visible, and independent word-choice flag. This is not full Ximera/HTML or title output verification. New target fixture checks all those distinctions plus normal title numbering and HTML response/choice markup. Exact docstrip pending. Combine with check-presentation-switches.sh and check-block-visibility.sh; no full matrix at this checkpoint.

## Targeted checkpoint passed — 2026-12-02
User's actual Codespace run at 5cc0182 reported 5/5 exact docstrip matches and all three focused runners passed: presentation-switches (default and legacy-presets PDF/HTML, /tmp/ximera-presentation-switches.ZPqh0XWH), block-visibility (four PDF presets and two HTML configurations, /tmp/ximera-visibility.amsKyLg1), response-switches (two PDF and one HTML, /tmp/ximera-response-switches.8MbulIih). Total 8 PDF and 5 HTML compilations, all semantic assertions passed. Nonfatal MuPDF ICC warnings only. Together with prior first-feature verification, all 15 implemented switches have focused target-toolchain verification. Full original 27-case matrix comparison has passed only through de8abda, not the cumulative batches 2–4. Keep saved original /tmp/ximera-matrix.G1Y3JBOM and reserve full comparison for end of feature-control migration. Real-course bake, runtime video credit and promotion still pending. Next audit remaining class options and legacy switches, especially xourse ToC/inclusion page breaks/practice path labels and backend mode vs presentation. Keep structural title/sectioning migration separate.

## Candidate: xourse ToC and activity break controls
Central defaults and early xourse option mapping, legacy setters, runtime activity break and ToC gates. No structural title rewrite; original page-break and spacing branches retained. Source and generated counterparts updated together by exact guarded replacements. Full docstrip and target compilation not yet executed. This is the first small post-3bba01c feature batch; retain it as an independent bisection boundary.

## Candidate: practice paths
Central visibility switch and path formatter; common inclusion retained. Also suppress the newly introduced source newline immediately before the activity pagination gate to retain the previous token adjacency. Guarded source/generated replacements performed, target compilation pending.

## Candidate: modern outcome list display
Separate outcome collection and renderer gate; retain obsolete nooutcomes option behavior. Source/generated pair updated; target PDF and HTML tests pending.

## Candidate: nesting frame controls
Retain original tcolorbox setup, default-off behavior and grayscale/color selection; legacy setters mapped centrally declared switches. No changes to frame geometry or nested page breaking. Target frame fixture and docstrip pending.

## Candidate: link footnotes and print alt text
New scoped print switches and small text renderers. Legacy presence-based opt-outs remain live for compatibility. Target PDF and HTML tests pending.

## Source audit correction: xourse legacy setters
A literal template placeholder in the 77262dd legacy setter definitions was detected by inspection before the consolidated checkpoint. Replace all eight affected control-sequence names in source and generated class with the intended notoc/nonewpage setter names. No behavioral design change; the earlier commit alone is not a usable compile checkpoint. Subsequent bisection of the ToC/pagination feature must account for this repair. No full target compile yet.

## Candidate: prompt decoration and accordion headings
Separate two small presentation decisions; preserve backend prompt transparency and HTML accordion adapter. Define new hooks after jax initialization with def instead of newcommand, and adjust the practice filename hook likewise to avoid adding presentation-only macros to exported MathJax assets. No target compile yet.

## Candidate: automatic printstyle load policy
Introduce independent opt-out for normal PDF compilation; keep backend guard and original loading order. Source/generated pair updated, target compile pending.

## Candidate: HTML-only content PDF review
Independent review flag, preserve macro skipping vs environment execution, original legacy marker timing, and review color. Separate internal outcome HCode from author-facing review controls (necessary to support runtime review); restore trailing outcome-list whitespace token. No default output change intended; target tests pending.

## Candidate: ordinary section-number prefixes
Remaining numbers-option presentation split into its own scoped representation switch, preserving the base article numbering and the former activity-prefixed representations. No role/counter restructuring. Reference output and HTML compilation require the consolidated checkpoint.

## Candidate: HTML hint adapter selection
One positive initialization-time switch for the existing two hint renderers; legacy marker honored. The expandable argument-dialect switch remains unchanged. Target HTML tests pending.

## Remaining switch fixture checkpoint (candidate)
The 14 post-batch-4 switches bring the central inventory to 29. Commit boundaries: 77262dd (ToC and activity break; corrected by bcadafc), 6b0be48 (practice paths), 70cbf12 (outcomes), 23f15f5 (nesting frames), 99f2a50 (link/alt), 786c5a6 (prompt style and accordion headings, practice hook export correction), 507a277 (printstyle load), 8666aef (HTML-only PDF review), 17d499d (ordinary section prefix), da39643 (HTML hint adapter). Source audit at da39643 projected all 13 changed source modules into their 21 nonempty extraction targets and matched the tracked generated code ignoring blank-only lines; no literal setter placeholder remains. This is source-level inspection, not an actual docstrip run or full TeX compile. Local clone attempt failed because the execution environment could not resolve github.com; connected GitHub reads/writes succeeded. New check-remaining-switches.sh covers three book PDF cases, three activity PDF cases and four HTML cases, including legacy aliases and shared printstyle precedence. It has not yet run in the course Codespace. Keep the original 27 matrix inputs intact and run the full comparator against the original baseline. Do not bisect through the known incomplete setter-placeholder interval without applying the repair or using the fixed checkpoint.
