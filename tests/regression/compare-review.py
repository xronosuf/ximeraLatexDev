#!/usr/bin/env python3
"""Compare retained review-suite builds across two central-runner invocations."""
import argparse
import importlib.util
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("matrix", HERE / "compare-matrix.py")
matrix = importlib.util.module_from_spec(spec)
spec.loader.exec_module(matrix)

SUITES = ("check-html-review", "check-online-footnotes")
MODES = ("inline", "popover", "none")
ASSET_SUFFIXES = {".xmjax", ".xmcss", ".css", ".svg", ".png", ".jpg",
                  ".jpeg", ".js", ".ids", ".oc"}


def suite_outputs(run, suite):
    results = json.loads((run / "results.json").read_text())
    selected = [r for r in results if r["test"] == suite]
    if len(selected) != 1 or selected[0]["exit"] != 0:
        raise ValueError(f"{suite} did not pass in {run}")
    lines = (run / f"{suite}.log").read_text().splitlines()
    prefix = "HTML review outputs: "
    paths = [Path(line[len(prefix):]) for line in lines if line.startswith(prefix)]
    if len(paths) != 1 or not paths[0].is_dir():
        raise ValueError(f"Missing retained build directory for {suite} in {run}")
    return paths[0]


def assets(folder):
    return {str(p.relative_to(folder)): matrix.digest(p)
            for p in folder.rglob("*")
            if p.is_file() and p.suffix.lower() in ASSET_SUFFIXES}


def compare_pdf(a, b):
    changed = matrix.report_diff(matrix.pdf_text(a), matrix.pdf_text(b),
                                 str(a.name) + " extracted PDF text")
    with tempfile.TemporaryDirectory(prefix="ximera-review-compare-") as temp:
        temp = Path(temp)
        if matrix.render(a, temp / "a", 144) != matrix.render(b, temp / "b", 144):
            print("  DIFFERENCE: PDF raster", a.name)
            changed = True
    return changed


def compare_case(a, b):
    changed = matrix.digest(a / "probe.tex") != matrix.digest(b / "probe.tex")
    if changed:
        print("  DIFFERENCE: authored input")
    changed |= compare_pdf(a / "probe.pdf", b / "probe.pdf")
    for backend in ("direct", "baked"):
        changed |= matrix.report_diff(matrix.markup(a / backend / "probe.html"),
                                      matrix.markup(b / backend / "probe.html"),
                                      backend + " HTML tokens")
    # Some bake versions retain a PDF in the backend directory; if either
    # run retained one, require both and compare them too.
    for backend in ("direct", "baked"):
        pa, pb = a / backend / "probe.pdf", b / backend / "probe.pdf"
        if pa.exists() or pb.exists():
            changed |= compare_pdf(pa, pb)
    aa, ab = assets(a), assets(b)
    different = sorted(k for k in aa.keys() | ab.keys() if aa.get(k) != ab.get(k))
    if different:
        print("  DIFFERENCE: generated sidecars/assets:", ", ".join(different))
        changed = True
    return changed


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("baseline", type=Path)
    parser.add_argument("candidate", type=Path)
    args = parser.parse_args()
    if not shutil.which("mutool"):
        parser.error("mutool is required")
    left, right = args.baseline.resolve(), args.candidate.resolve()
    try:
        provenance = [json.loads((p / "provenance.json").read_text())
                      for p in (left, right)]
        for p in provenance:
            if p["source"]["status"]:
                raise ValueError("Require clean committed source snapshots")
        if provenance[0]["source"]["commit"] != provenance[1]["source"]["commit"]:
            raise ValueError("Source revisions differ")
        if any(p["contract"] != "integration" for p in provenance):
            raise ValueError("Require integration contracts")
        roots = [(suite, suite_outputs(left, suite), suite_outputs(right, suite))
                 for suite in SUITES]
    except (OSError, ValueError, KeyError, TypeError) as exc:
        print("INVALID EVIDENCE:", exc, file=sys.stderr)
        return 2
    failures = 0
    for suite, a, b in roots:
        for mode in MODES:
            print(suite, mode)
            try:
                changed = compare_case(a / mode, b / mode)
            except (OSError, ValueError, subprocess.CalledProcessError) as exc:
                print("  ERROR:", exc)
                changed = True
            failures += int(changed)
            if not changed:
                print("  MATCH")
    print(f"{6-failures}/6 cases match; {failures} require review")
    return int(bool(failures))


if __name__ == "__main__":
    sys.exit(main())
