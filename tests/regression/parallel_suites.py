"""Opt-in parallel execution of audited independent functional suites."""
from concurrent.futures import ThreadPoolExecutor

# Longest first, based on FUNCTIONAL_BASELINE.md. Only suites reviewed for
# isolated build directories belong here. All other suites remain serial.
PARALLEL_ORDER = (
    "run-option-matrix",
    "run-smoke",
    "check-html-review",
    "check-online-footnotes",
    "check-block-visibility",
    "check-default-files",
    "check-housekeeping-review",
    "check-cfg-bake",
    "check-course-css-bake",
)
REVIEW_PAIR = ("check-html-review", "check-online-footnotes")


def batches(commands, share_review):
    """Each batch runs sequentially; independent batches may run together."""
    pending = dict(commands)
    groups = []
    for name in PARALLEL_ORDER:
        if name not in pending:
            continue
        group = [(name, pending.pop(name))]
        if share_review and name == REVIEW_PAIR[0] and REVIEW_PAIR[1] in pending:
            other = REVIEW_PAIR[1]
            group.append((other, pending.pop(other)))
        groups.append(group)
    if pending:
        raise ValueError("Unaudited parallel suites: " + ", ".join(pending))
    return groups


def run_batches(commands, share_review, jobs, execute):
    """Return every result, in planned order, even when a suite fails."""
    def run_group(group):
        return [execute(name, command) for name, command in group]

    groups = batches(commands, share_review)
    if not groups:
        return []
    with ThreadPoolExecutor(max_workers=jobs) as pool:
        return [result for group in pool.map(run_group, groups) for result in group]
