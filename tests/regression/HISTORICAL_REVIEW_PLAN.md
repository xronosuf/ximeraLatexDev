# Historical regression expansion — approved discovery framework

Status: Initial discovery and targeted relevance audit complete for maintainer
review; maintainer approved 33 candidate groups with scope adjustments. See HISTORICAL_IMPLEMENTATION.md for the staged implementation and outstanding decisions.
Cutoff: 2024-07-26 (First Steps VS Code compile/bake/serve commit
[f86fac4dc](https://github.com/XimeraProject/ximeraFirstSteps/commit/f86fac4dc)).
End: 2026-12-15 for this snapshot. The date is the requested migration marker,
not a claim that all legacy Xake workflows ceased on that day.

**Maintainer scope clarification (2026-12-15):** historical coverage ends
before the unfinished Jeff PR #272 deliverable; exclude it and the
same incoming theorem-heading work in #265 until the complete change
is available. Preserve those references for later review, but do not
write tests requiring its advertised or partial behavior. Keep unrelated
verified integration work and existing accessibility regression coverage.

## Scope and source priorities

- Primary implementation: ximeraLatex, including class/DTX, TeX4ht adapters,
  configuration, bundled LuaXake/compiler tooling and their interfaces.
- Separate lightweight deferred notes for server, deployment and authoring
  environment projects; no implementation or deep audit of those projects now.
- Review commits/diffs, PR descriptions, issues and comments, release notes,
  migration/developer documentation. Include features and changed defaults
  as well as bug fixes.
- Pay particular attention to Wim (wiobber; older commit author Wim3000), Jim (kisonecat), Bart (bartsnapp),
  Jeff (Jeffrey-Kuan), Jason (xronosuf; personal account Zengez if encountered).
  Prioritize their reports and clarifying comments, without dismissing
  reproducible reports from other authors. Treat feature requests and vague
  reports as hypotheses until confirmed.
- Compare branch-specific contracts, rather than assume every proposed
  change was merged or is present in every branch. Review master
  71a3f1eee0d58413ac524aa6dd142c11f2068e2b, development
  013d09f1a6e1ae2fcaf15fb66c2ac655f6101c39, and Comprehensive-Integration
  e49b49858fee2ce62131e99416ac557b7dfa1732 as distinct reference snapshots.
  The integration contract has the verified functional baseline.
  For historical comparison before the deferred deliverable, master
  first parent acd360a935dd1af5b74f51c296d0c6a5fb89026c and development
  first parent 4517cdbd452b1f35f62f0e9450770c08dea6a766 are recorded.
  Both #265 and #272 merged incoming head
  24daf31fbd6d5c28180fc5d2d391625407ec804b. The later minor class
  correction does not establish completion of the deliverable.

## Phases and decision gates

1. Broad discovery: stable candidate IDs, source references, intended behavior
   and evidence strength. No runtime-based exclusions; no new test code.
2. Relevance/coverage audit against current implementation and actual
   assertions: classify retain, already covered, obsolete, unresolved or
   belongs to another subsystem. Record exclusions with one or two sentences
   of rationale, more only for nuanced cases.
3. Maintainer review: present the filtered list; Jason approves or excludes
   candidates. Keep rejected entries discoverable with reason.
4. Only after approval, design efficient modular fixture groups and profiles.
   Prefer assertions on already-compiled output where contexts match; separate
   incompatible authoring/engine/option contexts. Preserve targeted execution.
5. Implement and verify in batches; test negative controls where feasible,
   measure additional runtime and retain independent evidence.

## Discovery records

[Issue and PR metadata index](HISTORICAL_ISSUE_INDEX.md): initial listing
complete for the returned updated-since pages; the indexed issue/PR
conversation-comment review is complete. Existing [historical coverage notes](HISTORICAL_COVERAGE.md) are
preliminary, not the approved final candidate list.

Illustrative source clusters to investigate (not accepted tests):
- Title/abstract/TOC/numbering: #120, #200, #207–208, #216, #221, #228–229,
  #239–240, #255–256, #274.
- Answers and visibility: #154, #156, #175, #178, #185, #187, #195, #211,
  #217, #241–244, #249, #253.
- HTML/MathJax/sidecars: #124, #126–127, #146, #152, #177, #220, #224–226,
  #233–236, #246, #252.
- Interactives: #125, #128, #132–133, #163, #167, #186, #203, #227,
  #245, #261–263, #271.
- Accessibility: #204, #213, #222, #238, #257–258, #265, #272, #291–292,
  #297–303.
- Local compiler/dependency behavior: #142–144, #160, #166, #215,
  #223, #225, #231–232, #259.
These are navigational clusters only; titles alone do not establish
the requested or implemented behavior.

## Separate deferred subsystem leads

Record lightweight leads while reading primary sources: GPG/key generation
and publishing configuration (#138–141, #190–191, #198–199, #202);
dev environment and version compatibility (#176, #196, #212);
server-side serving/interaction behavior (#214, #260, #276). The actual
ownership and relevance of each require later review. Do not implement
other-system tests during the ximeraLatex expansion.

## Separate dependency-history investigation

The A04 indexed radical fragmentation in ACCESSIBILITY_REPORT.md has a
verified narrow mitigation using either unicode-math or lua-unicode-math,
not both. PR #292 contains A01/A02 fixes only. Check historical dependency
claims independently of the July 2024 cutoff. Initial inspection found no
explicit Unicode mathematics package load in the generated ximera.cls
snapshots at the ends of 2015, 2016, 2017, May 2018, May 2024, June 2025,
or the current master/development branches, nor in the examined
src/packages.dtx history from May 2018 through June 2025. This does not
exclude short-lived revisions, other branches, distribution dependencies,
or course preambles. No evidence yet that restoring such a required class
dependency is simply reinstating prior behavior. The commit-search API
was unavailable through the connector; no exhaustive git pickaxe search
has been performed. A04 is a candidate for an engine-specific dependency
experiment, not an approved change to production defaults. Test ordinary
PDF, tagged PDF, HTML and font/layout compatibility before proposing a
default.
