# Consolidated baseline synchronization audit (2026-12-02)
 
Compared tracked Git blobs with central consolidated commit 3d65f81cca3e28c546633da4804278f679cbf974. This is not runtime certification.

| Course/branch | Head | Local files | Matching |
|---|---|---:|---:|
| MAC1140 rewrite | 93c50ea175286562482946680435c2560e0b67e7 | 101 | 68 |
| MAC2233 rewrite | 7b1df9ffef5385bcb42abdcea6ed9e2dca188c55 | 106 | 106 |
| MAC2311 main | efa19aca4ca139a25d8a5dd9d796aba1b7141f88 | 101 | 68 |
| MAC2312 main | d034492ffef2e2ba07bf6eb6a238f01f8bf6222f | 101 | 68 |
| MAC2234 main | 8ddf287c857caf01460af33ef6a64bde2bf1c8af | 0 | — |
| MAC2313 main | 0a568509b65fc78d3e78a30d7a3451c2a2645e9c | 0 | — |
| MAC1114 main | fbab68af0fca8324ee038ee8ebbde49ca843e172 | 0 | — |

MAC1140 main has legacy ximera_local-BAK, not active .ximera_local; MAC2233 main has no .ximera_local. MAC1105, MAC1147 and MAA4102 each have 101 files (68 match); informational only. MAP2302, map2302text, Precalc, calculus and interactiveLinearAlgebra default branches lack tracked .ximera_local. No claim about installed packages or untracked files. MAC2311 and MAC2312 have identical older package blobs. Do not alter production branches before smoke tests; leave repositories outside the agreed scope untouched. The five extra package files in the synchronized MAC2233 snapshot are luaxake/luaxake-domobject.lua, src/css.dtx, src/interactives/doenet.dtx, src/interactives/hallmos.dtx, src/pdfstyling.dtx. Central CI/devcontainer files, reference docs and generated documentation PDF are not in the 106-file course snapshot.

## Local differences and resolution
MAC1140 compared against old development 820d6539f229b1174a0ab82ed5fc1955a3232ed9 has seven differing file blobs: README.md (branch capitalization), luaxake/luaxake-transform-html.lua (RGB export, already consolidated), src/title.dtx (older explicit-author guard/numbered author footnote), ximera.4ht (Xronos video placeholder), ximera.cfg (disabled preamble replay of .oc containing item tokens), ximera.cls (author and outcome changes), xmScripts/xmlatex (key file comment wording). One executable mode difference for xmScripts/xmlatex.base. Other differences from consolidated head represent missing consolidation changes. Preserve course-specific postOutcomeBlock customization in xmPreamble.tex. Manual chapter goals use displayOutcomes and a scoped outcomeHeader; unfinished displayChapterOutcomes experiment is a separate future feature, not safe to activate blindly. Keep it available in local history and reconcile any active uses before sync. Verify authorless/explicit-author behavior and ordinary footnote numbering; central source has a later unnumbered author footnote fix, local source conditionally calls a numbered footnote. This needs testing before choosing the final default.

## Candidate corrections
Branch work/ximera-baseline-reconciliation-20261202 based on consolidated head:
- aab1d61e838fc49d37f7d6645aa3fc7f6abddb1a restores DIV youtube-player data-youtube renderer in source and derived .4ht, disables orphaned .oc replay in outcomes.dtx and .cfg. Server activity.js initializes .youtube-player; progress-bar.js calculates fractionViewed credit from that class (server commit f262d26a90f7f625bfd06e1862fa2d980ae0cccc). User explicitly confirmed DIV renderer should remain Xronos default and iframe alternative deferred. No live video-credit test yet.
- 8e43d918e46d41508c8a9df2b570db4bb841bc64 adds initial direct PDF/HTML smoke fixtures and runner. No compilation performed yet. Expand option combinations and full omnibus/actual bake coverage per regression plan. Derived outputs edited in lockstep with simple source changes, not yet regenerated with docstrip.

No existing development or course branch advanced. Promotion gate: compile candidate under actual course toolchain, confirm no orphan items, author behavior, nested xourse, video tracking; resolve local chapter outcome/preamble differences; then promote without force, integrate with refactor documentation branch and sync course snapshots with explicit smoke checks. Do not claim actual baseline captures or regression passes until performed.
