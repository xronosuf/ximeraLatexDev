# Functional cross-checkout baseline — 2026-12-14

Maintainer-reported real Linux workstation run, not rerun in the connector environment.

- Harness: a5705ee20367e6f9ed5652198bd25620f6f4c3f2 (work/regression-consolidation).
- Source: e49b49858fee2ce62131e99416ac557b7dfa1732 (Comprehensive-Integration,
  merge PR #299, theorem tagging integration).
- Expected contract: integration.
- The selected source is five commits ahead of the earlier book-only parity
  reference 6fe102b48d36f3a63808d0fdb9548ff737273472. Git tree inspection
  confirms no tests/ directory at e49b498; the comparison shows removal of
  all 67 previous tests/ files. Thus this run establishes routine functional
  execution without source-side fixtures or scripts.
- All 30 non-optional functional suites passed; overall exit 0.
- Worktree creation confirmed by console; cleanup is implied by the successful
  runner exit, but the physical absence of the worktree has not been checked.
- Wall time 709.68 s; user 585.76 s; sys 48.95 s.
- No deferred answer-collector, accessibility or browser tests were selected.
- Shared book preparation enabled by harness default; no independent full-run
  comparison was performed.
- Evidence reported at /tmp/ximera-regression-5hgzam_z on the maintainer's system.
  Per-suite logs and manifests are not attached here.

## Timing inventory

| Suite | Status | Wall seconds |
| --- | --- | ---: |
| test-compare-matrix | PASS | 0.05 |
| check-baseline-smoke | PASS | 5.98 |
| check-option-gates | PASS | 10.51 |
| check-generated | PASS | 0.35 |
| check-housekeeping-review | PASS | 42.38 |
| check-core-housekeeping | PASS | 5.37 |
| check-review-presentation | PASS | 5.96 |
| check-choice-marks | PASS | 10.41 |
| check-presentation-switches | PASS | 10.48 |
| check-block-visibility | PASS | 47.79 |
| check-response-switches | PASS | 11.10 |
| check-remaining-switches | PASS | 21.93 |
| check-structural-roles | PASS | 17.44 |
| check-numbering-style | PASS | 17.68 |
| check-styling-hooks | PASS | 12.05 |
| check-pdf-styling-core | PASS | 12.47 |
| check-foldable | PASS | 9.27 |
| check-localization | PASS | 11.63 |
| check-default-files | PASS | 45.59 |
| check-course-css-bake | PASS | 24.05 |
| check-html-review | PASS | 52.36 |
| check-online-footnotes | PASS | 52.09 |
| check-grouped-validator | PASS | 5.63 |
| check-hallmos | PASS | 10.39 |
| check-sageplot | PASS | 4.81 |
| check-youtube-api | PASS | 11.32 |
| check-mathjax-rgb | PASS | 0.04 |
| run-smoke | PASS | 72.74 |
| run-option-matrix | PASS | 152.63 |
| check-cfg-bake | PASS | 25.06 |

The seven longest suites account for approximately 65.6% of the measured total
wall time. Prioritize those for further consolidation, preserving standalone
fixtures, expected failure checks and interactions where they differ.
This is a single baseline, not a claim of repeatable timing or a full-spectrum
accessibility result.
