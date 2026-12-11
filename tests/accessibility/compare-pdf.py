#!/usr/bin/env python3
"""Compare detailed veraPDF results; explicitly distinguish inherited failures."""
import argparse
from collections import Counter
import json
from pathlib import Path
import sys


def index_rules(validation):
    return {r["id"]: r for r in validation["rules"]}


def compare(left, right):
    result = {"baseline_commit": left.get("commit"),
              "candidate_commit": right.get("commit"), "cases": {},
              "incomparable": []}
    if left.get("fixtures_revision") != right.get("fixtures_revision"):
        result["incomparable"].append("fixture corpus checksum differs")
    if left.get("tool_versions") != right.get("tool_versions"):
        result["incomparable"].append("toolchain versions differ")
    names = sorted(set(left["cases"]) | set(right["cases"]))
    for name in names:
        a, b = left["cases"].get(name), right["cases"].get(name)
        item = {"status": "incomparable", "reasons": []}
        result["cases"][name] = item
        if not a or not b:
            item["reasons"].append("missing case")
            continue
        if a.get("source_sha256") != b.get("source_sha256") or a.get("styled") != b.get("styled"):
            item["reasons"].append("different fixture input")
        if result["incomparable"]:
            item["reasons"].extend(result["incomparable"])
        for side, case in (("baseline", a), ("candidate", b)):
            if case["status"] not in ("pass", "nonconformant") or not case.get("validation"):
                item["reasons"].append(side + " not validated: " + case["status"])
        if item["reasons"]:
            continue
        x, y = index_rules(a["validation"]), index_rules(b["validation"])
        common = sorted(x.keys() & y.keys())
        item.update({
            "status": "compared",
            "baseline_conformant": a["validation"]["is_compliant"],
            "candidate_conformant": b["validation"]["is_compliant"],
            "inherited_failures": [x[k] for k in common],
            "introduced_failures": [y[k] for k in sorted(y.keys() - x.keys())],
            "resolved_failures": [x[k] for k in sorted(x.keys() - y.keys())],
            "changed_failure_counts": [
                {"id": k, "before": x[k]["failed_checks"],
                 "after": y[k]["failed_checks"]}
                for k in common if x[k]["failed_checks"] != y[k]["failed_checks"]],
        })
    return result


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("baseline", type=Path)
    ap.add_argument("candidate", type=Path)
    ap.add_argument("--output", type=Path, help="Optional detailed JSON diff")
    args = ap.parse_args()
    result = compare(json.loads(args.baseline.read_text()),
                     json.loads(args.candidate.read_text()))
    if args.output:
        args.output.write_text(json.dumps(result, indent=2) + "\n")
    if result["incomparable"]:
        print("GLOBAL COMPARABILITY WARNING:", "; ".join(result["incomparable"]))
    different = False
    for name, case in result["cases"].items():
        if case["status"] == "incomparable":
            different = True
            print(name + ": INCOMPARABLE (" + "; ".join(case["reasons"]) + ")")
            continue
        added, resolved, changed = (
            len(case[k]) for k in ("introduced_failures", "resolved_failures",
                                   "changed_failure_counts"))
        print("%s: inherited=%d introduced=%d resolved=%d count-changed=%d" %
              (name, len(case["inherited_failures"]), added, resolved, changed))
        for k in ("introduced_failures", "resolved_failures"):
            for rule in case[k]:
                print("  %s: %s (%s checks)" % (k, rule["id"], rule["failed_checks"]))
        for change in case["changed_failure_counts"]:
            print("  changed count: %(id)s %(before)s -> %(after)s" % change)
        if added or resolved or changed:
            different = True
    # Exit 2 for incomplete comparisons, 1 for detected differences, 0 for identical rules.
    if any(c["status"] == "incomparable" for c in result["cases"].values()):
        return 2
    return 1 if different else 0


if __name__ == "__main__":
    sys.exit(main())
