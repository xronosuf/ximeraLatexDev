# First profile-runner checkpoint

Run from the implementation checkout (or supply --checkout explicitly):
```sh
/path/to/harness/tests/scripts/test-styling.sh --checkout /path/to/source
/path/to/harness/tests/scripts/test-custom.sh --checkout /path/to/source
/path/to/harness/tests/scripts/test-all.sh --checkout /path/to/source
python3 /path/to/harness/tests/regression/run-regression.py styling problems --dry-run
```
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
Tagged PDF and HTML accessibility runners require clean source checkouts.
A failing check or unsupported feature must be inspected, not counted as a pass.
