#!/usr/bin/env python3
"""Summarize retained static accessibility evidence; never recompile."""
import argparse
from collections import Counter
import json
from pathlib import Path

PDF_REPORTS = {
    "tagged-pdf-build": "summary.json",
    "tagged-pdf-semantics": "semantics.json",
    "tagged-pdf-mathml": "mathml.json",
    "tagged-pdf-objects": "objects.json",
    "tagged-pdf-hidden": "hidden.json",
}
NORMAL = {"pass", "expected_nonconformant", "compiled"}


def details(item):
    reasons = []
    for key in ("reason", "error"):
        if item.get(key):
            reasons.append(str(item[key]))
    checks = item.get("checks", {})
    if isinstance(checks, dict):
        flagged = [name for name, value in checks.items()
                   if value is False or
                   (isinstance(value, dict) and value.get("status") != "pass")]
        if flagged:
            reasons.append("checks: " + ", ".join(flagged))
    errors = item.get("errors", [])
    if isinstance(errors, list) and errors:
        reasons.extend(str(e) for e in errors[:2])
        if len(errors) > 2:
            reasons.append(f"{len(errors) - 2} more errors in report")
    formulas = item.get("formulas", [])
    if isinstance(formulas, list):
        issues = [f"formula {f.get('index', '?')}: {error}"
                  for f in formulas if isinstance(f, dict)
                  for error in f.get("errors", [])]
        reasons.extend(issues[:3])
        if len(issues) > 3:
            reasons.append(f"{len(issues) - 3} more formula issues in report")
    if "left_status" in item and "right_status" in item:
        reasons.append(f"left={item['left_status']}, right={item['right_status']}")
        if "style_ignored_topology_equal" in item:
            reasons.append(f"style-ignored topology equal={item['style_ignored_topology_equal']}")
        if item.get("different_formula_indices"):
            reasons.append(f"different formulas: {item['different_formula_indices']}")
    if item.get("paragraph_hook_imbalance"):
        reasons.append(f"paragraph hooks: {item['paragraph_hook_imbalance']}")
    return "; ".join(reasons)


def summarize(out, results):
    """Preserve native statuses, including expected defects and unsupported."""
    lines = []
    for step in results:
        name = step["test"]
        if name in PDF_REPORTS:
            path = out / "tagged-pdf" / PDF_REPORTS[name]
            kind = "pdf"
        elif name.startswith("a11y-html-") and name.endswith("-inspect"):
            path = out / name.removesuffix("-inspect") / "html-semantics.json"
            kind = "html"
        else:
            continue
        try:
            raw = json.loads(path.read_text(encoding="utf-8"))
            if kind == "pdf":
                records = list(raw["cases"].items())
                records.extend(("pair " + key, value)
                               for key, value in raw.get("pairs", {}).items())
            else:
                records = [(backend, raw[backend]) for backend in ("direct", "baked")]
            counts = Counter(item["status"] for _, item in records)
            if not records:
                raise ValueError("report has no applicable records")
            lines.append(f"{name} (exit {step['exit']}): " +
                         ", ".join(f"{status}={n}" for status, n in sorted(counts.items())))
            for label, item in records:
                if item["status"] not in NORMAL:
                    why = details(item)
                    lines.append(f"  {label}: {item['status']}" +
                                 (f" — {why}" if why else ""))
        except (OSError, ValueError, KeyError, TypeError, AttributeError) as exc:
            lines.append(f"{name} (exit {step['exit']}): report unavailable ({exc})")
            if step.get("log"):
                lines.append("  Inspect " + step["log"])
    return lines


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("evidence", type=Path)
    args = parser.parse_args()
    try:
        results = json.loads((args.evidence / "results.json").read_text())
        lines = summarize(args.evidence, results)
    except (OSError, ValueError, KeyError, TypeError) as exc:
        parser.exit(2, f"Cannot read retained evidence: {exc}\n")
    print("\n".join(lines) or "No static accessibility reports selected.")
    print("Diagnostic summary only; use original exit codes and retained reports for review.")


if __name__ == "__main__":
    main()
