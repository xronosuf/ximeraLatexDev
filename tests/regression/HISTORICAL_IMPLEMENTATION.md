# Historical regression implementation — maintainer-approved scope

Approved 2026-12-15: H01, H02, H03, H04, H06, H07, H08, H09, H12, H13, H14, H15, H23, H25, H29, H30, H33, H37, H40, H41, H42, H43, H46, H47, H50, H51, H53, H54, H58, H64 (30 logical groups).
Pending clarification: H05, H24, H44, H60.
Excluded by maintainer: H16, H17, H18, H31; preserve rationale in ledger.
H45: known undesirable dependency scanning after end document; protect when
fixed. H46: article and PDF companion only, Beamer deferred. No #272/#265
deliverable requirements. Answer collector remains deferred.

## Modular architecture

| Module | Approved IDs | Initial implementation direction |
| --- | --- | --- |
| Math and HTML transformation | H01 H02 H03 H04 H06 | shared math/export and JavaScript fixtures; inspect direct and baked outputs, avoid live server execution |
| Text, CSS, and collection bake | H07 H08 H09 H23 H25 H29 | extend existing bake variants for independent cases; use distinct directories for basename collisions |
| Graphics and asset integrity | H12 H13 H14 H15 | common authored graphics fixture; share source-resolution and actual asset checks; use separate SVG/PNG contexts only when required |
| PDF and authoring semantics | H30 H33 H37 H58 | reuse ordinary PDF/HTML outputs; local metadata/DOM assertions; report current defects without changing production |
| LuaXake local tooling | H40 H41 H42 H43 H46 H47 H50 H64 | disposable project and instrumented commands for dependency, cache and scheduler scenarios; confirm selected real outputs; no network publishing |
| Developer build | H51 | separately selectable manual build, not ordinary fast profile |
| Existing accessibility | H53 H54 | extend existing localized hints and list/bibliography fixtures without new unfinished heading contract |

The unit of coverage is an assertion, not a new build. Independent
compilation contexts stay independent. Use existing registry profiles,
source checkout isolation, retained diagnostics and bounded concurrency;
create new selectable modules only when existing contexts cannot exercise
the contract. No global production change in the harness branch.

## Batch 1 — reuse existing CSS bake builds

Implemented initial H07, H09 and H23 assertions in lib/cfg-bake.sh:
the no-video branch now exercises literal Unicode and TeX accents in PDF and
baked HTML, two separately associated minipage widths, and a noncanonical
activity path with .tex and parent-directory components. The original video
branch remains unchanged as the simple baseline. Both existing scripts still
invoke the same number of bake commands. H07 metadata coverage and H23 other
path forms remain partial; H08 has not been implemented. Existing output
expectations remain in place. No actual TeX execution in this environment;
run the two existing CSS suites on the maintainer toolchain to verify this
batch. If the stricter assertions expose a real issue, retain the evidence,
distinguish fixture defects from implementation defects, and do not silently
weaken the intended contract.

No additional provider-specific embed assertions are added. Existing Doenet
smoke assertion from 15c9ace remains pending execution.
