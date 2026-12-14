# Regression profile runner

## Selecting the implementation branch

Run from any directory inside the local implementation repository, or supply
--checkout explicitly. By default, the source is the committed **development**
branch, not the branch containing the harness and not necessarily the branch
currently checked out. The runner creates a temporary detached worktree at the
resolved commit, records its identity, and removes that worktree after testing
without forcing removal if it contains changes. Your active working tree is
never switched, reset or stashed. Branch selection uses local Git refs; it does
not fetch or pull. Local branches take priority over remote-tracking branches;
if no local branch exists, origin/<branch> is a fallback. Specify e.g.
--branch upstream/development to choose that remote explicitly.

Set XM_TEST_BRANCH or XM_TEST_REPO to configure defaults. Explicit command-line
options override the environment. Use --working-tree instead of --branch to test
current files, including uncommitted changes (the accessibility builders still
require a clean checkout; their failure is reported, not bypassed).

Examples:
```sh
/path/to/harness/tests/scripts/test-basic.sh --checkout /path/to/source
/path/to/harness/tests/scripts/test-pdf-styling.sh --branch feature-styling
/path/to/harness/tests/scripts/test-html-styling.sh --branch upstream/development
/path/to/harness/tests/scripts/test-styling.sh --working-tree
/path/to/harness/tests/scripts/test-custom.sh --checkout /path/to/source
/path/to/harness/tests/scripts/test-all.sh --checkout /path/to/source
python3 /path/to/harness/tests/regression/run-regression.py styling problems --dry-run
```
## Profiles

- basic: ordinary compilation and basic consistency checks (formerly smoke;
  the old test-smoke.sh and smoke profile are compatibility aliases).
- pdf-styling: PDF presentation, numbering, style hooks, related accessibility
  checks, and shared default-file contracts.
- html-styling: existing CSS loading/preservation, configuration bake, and
  MathJax color transformation checks. This is limited compiler/bake coverage,
  not actual visual browser CSS testing or a finished online styling suite.
- styling: union of pdf-styling and html-styling, with duplicate tests removed.

Use --dry-run to view selected tests and requested source without building or
creating a worktree; --list prints registered individual tests.

The registry is the single inventory for this new runner. Existing shell entry points
retain their historical defaults. Custom configuration is local and ignored by Git;
uncomment individual include lines. Unknown names warn, valid selections continue,
and the exit is nonzero. Multiple custom files may be added later if desired.

This first checkpoint deduplicates suite names and unions tagged PDF cases in one
build (full selection supersedes subsets). It does not yet merge overlapping
functional fixture compilations. Timings are per step, not per TeX invocation.
No persistent cache or automatic parallelism. Existing assertions are preserved.
The full profile currently includes candidate and deferred answer-collector tests:
it is intentionally not a green master-compatible gate. The preserved master
variants are not yet routed by the new runner. Browser/MathJax/axe checks,
historical comparisons, authored smoke gates, actual Sage opt-in and baseline
comparisons are not yet integrated into the full profile. Existing entry points
remain available; see accessibility/README.md and regression/README.md.
The complete external-source migration and profile execution need verification.
The 30 routine functional shell runners now distinguish fixture/harness and
source paths; the historical two-checkout check-baked-fixtures.sh and preserved
master-specific variants still require migration. The new runner's Git and
selection self-tests can be executed with python3 tests/regression/test-regression-runner.py.
Tagged PDF and HTML accessibility runners require clean source checkouts.
A failing check or unsupported feature must be inspected, not counted as a pass.
