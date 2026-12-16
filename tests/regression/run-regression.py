#!/usr/bin/env python3
"""Select and run existing Ximera tests; share tagged PDF builds per invocation."""
import argparse
from collections import deque
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time

from source_checkout import repository, source_checkout
from parallel_suites import PARALLEL_ORDER, run_batches
from report_accessibility import summarize

HERE = Path(__file__).resolve().parent
HARNESS = HERE.parents[1]
A11Y = HARNESS / "tests/accessibility"
REGISTRY = json.loads((HERE / "registry.json").read_text())
TESTS = {test["id"]: test for test in REGISTRY}
CONFIG = HERE / "custom-tests.conf"


def custom_selection():
    if not CONFIG.exists():
        CONFIG.write_text((HERE / "custom-tests.example.conf").read_text())
        print(f"Created {CONFIG}; uncomment the desired tests.")
    names = []
    invalid = False
    for number, line in enumerate(CONFIG.read_text().splitlines(), 1):
        words = line.split("#", 1)[0].split()
        if not words:
            continue
        if len(words) != 2 or words[0] != "include":
            print(f"WARNING: {CONFIG}:{number}: expected include TEST", file=sys.stderr)
            invalid = True
        else:
            names.append(words[1])
    return names, invalid


def select(names):
    selected = set()
    invalid = False
    for name in names:
        if name == "smoke":  # Compatibility with the original profile name.
            name = "basic"
        if name == "styling":
            selected.update(t["id"] for t in REGISTRY
                            if {"pdf-styling", "html-styling"} & set(t["tags"]))
        elif name == "all":
            selected.update(t["id"] for t in REGISTRY if not t.get("optional"))
        elif name == "functional":
            selected.update(t["id"] for t in REGISTRY
                            if t["kind"] == "functional" and not t.get("optional"))
        elif name in TESTS:
            selected.add(name)
        else:
            matches = [t["id"] for t in REGISTRY
                       if name in t["tags"] and not t.get("optional")]
            if matches:
                selected.update(matches)
            else:
                print(f"WARNING: unknown test or profile: {name}", file=sys.stderr)
                invalid = True
    # Runtime inspectors reuse the static HTML fixture builds. Dependencies
    # here are individual HTML tests, never another runtime inspector.
    for name in tuple(selected):
        selected.update(TESTS[name].get("requires", []))
    return [t for t in REGISTRY if t["id"] in selected], invalid


def pdf_cases(tests):
    groups = [t["cases"] for t in tests if t["kind"] == "pdf"]
    if not groups:
        return None
    if any(not group for group in groups):
        return []
    return list(dict.fromkeys(case for group in groups for case in group))


def default_jobs(contract, working_tree):
    """Use the verified two-job schedule only for eligible snapshots."""
    if working_tree or contract != "integration":
        return 1
    return min(2, os.cpu_count() or 1)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("selection", nargs="*", help="test names or profile names")
    parser.add_argument("--checkout", type=Path,
                        default=Path(os.environ.get("XM_TEST_REPO", str(Path.cwd()))),
                        help="local source repository or worktree (default: current directory)")
    branch_options = parser.add_mutually_exclusive_group()
    branch_options.add_argument("--branch", help="source branch (default: XM_TEST_BRANCH or development)")
    branch_options.add_argument("--working-tree", action="store_true",
                                help="test current source files, including uncommitted changes")
    parser.add_argument("--contract", choices=("integration", "master"),
                        default=os.environ.get("XM_TEST_CONTRACT", "integration"),
                        help="select expected historical API contract, independent of branch name")
    parser.add_argument("--mathjax", type=Path,
                        default=os.environ.get("XM_TEST_MATHJAX"),
                        help="pinned mathjax npm directory (or XM_TEST_MATHJAX)")
    parser.add_argument("--axe", type=Path,
                        default=os.environ.get("XM_TEST_AXE"),
                        help="pinned axe-core npm directory (or XM_TEST_AXE)")
    parser.add_argument("--real-sage", action="store_true",
                        help="require actual Sage execution in the answer collector test")
    parser.add_argument("--jobs", type=int,
                        help="maximum independent functional suites in parallel "
                             "(default: up to 2 for committed integration snapshots, otherwise 1)")
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--list", action="store_true")
    args = parser.parse_args()
    if args.jobs is None:
        args.jobs = default_jobs(args.contract, args.working_tree)
    if args.jobs < 1:
        parser.error("--jobs must be at least 1")
    if args.jobs > 1 and args.working_tree:
        parser.error("parallel testing requires a committed branch snapshot")
    if args.list:
        for test in REGISTRY:
            print(f'{test["id"]:34} {test["description"]}')
        return 0
    names = args.selection
    invalid = False
    if "custom" in names:
        custom, invalid = custom_selection()
        names = [name for name in names if name != "custom"] + custom
    tests, bad = select(names)
    invalid |= bad
    if not tests:
        print("WARNING: no tests selected", file=sys.stderr)
        return 2
    print("Selected:", ", ".join(t["id"] for t in tests))
    deferred = [t["id"] for t in REGISTRY if t.get("optional") and t not in tests]
    if deferred:
        print("Deferred (explicit selection only):", ", ".join(deferred))
    selected_ids = {t["id"] for t in tests}
    print("Not selected:", ", ".join(t["id"] for t in REGISTRY
                                    if t["id"] not in selected_ids and not t.get("optional")) or "none")
    cases = pdf_cases(tests)
    if cases is not None:
        print("Shared tagged PDF build:", ", ".join(cases) if cases else "all cases")
    branch = args.branch or os.environ.get("XM_TEST_BRANCH") or "development"
    print("Expected contract:", args.contract)
    print("Functional parallel jobs:", args.jobs)
    print("Requested source:", args.checkout,
          "(current working tree)" if args.working_tree else f"(branch: {branch})")
    if args.dry_run:
        return 2 if invalid else 0
    try:
        repo = repository(args.checkout.resolve())
        out = Path(tempfile.mkdtemp(prefix="ximera-regression-"))
        print("Evidence:", out, flush=True)
        with source_checkout(repo, branch, args.working_tree, out) as (source, ref):
            if not (source / "ximera.cls").is_file():
                raise ValueError(f"Not a Ximera source checkout: {source}")
            return execute(source, out, tests, cases, invalid, ref, repo, args)
    except (OSError, ValueError) as exc:
        print(f"WARNING: {exc}", file=sys.stderr)
        return 2


def failure_log_excerpts(results, max_lines=40, max_chars=2000):
    """Return bounded tails of nonzero step logs; never change test status."""
    excerpts = []
    for result in results:
        if result["exit"] == 0 or not result.get("log"):
            continue
        path = Path(result["log"])
        lines = [f"--- {result['test']} (exit {result['exit']}) ---",
                 f"Full log: {path}"]
        try:
            tail = deque(maxlen=max_lines)
            count = 0
            with path.open(encoding="utf-8", errors="replace") as stream:
                for line in stream:
                    count += 1
                    line = line.rstrip("\r\n")
                    if len(line) > max_chars:
                        line = "[... long line truncated ...] " + line[-max_chars:]
                    tail.append(line)
            if count > max_lines:
                lines.append(f"[Showing last {max_lines} of {count} lines]")
            lines.extend(tail or ["[Empty log]"])
        except OSError as exc:
            lines.append(f"[Log unavailable: {exc}]")
        excerpts.append("\n".join(lines))
    return excerpts


def execute(source, out, tests, cases, invalid, ref, repo, args):
    env = dict(os.environ, XM_TEST_CHECKOUT=str(source), PYTHONDONTWRITEBYTECODE="1")
    env.pop("XM_MATRIX_CASES", None)
    env["XM_MATRIX_KEEP_GOING"] = "1"
    # Only this run may share the exact no-feature HTML review control.
    env.pop("XM_TEST_SHARED_REVIEW_CONTROL", None)
    selected_ids = {t["id"] for t in tests}
    if (args.contract == "integration"
            and os.environ.get("XM_TEST_REUSE_REVIEW_CONTROL", "1") == "1"
            and {"check-html-review", "check-online-footnotes"} <= selected_ids):
        env["XM_TEST_SHARED_REVIEW_CONTROL"] = str(out / "shared-review-control")
    if args.real_sage:
        env["XM_TEST_REAL_SAGE"] = "1"
    print("Evidence:", out, flush=True)
    provenance = {"requested_source": {"repository": str(repo), "ref": ref},
                  "contract": args.contract,
                  "selection_valid": not invalid,
                  "jobs": args.jobs,
                  "shared_review_control": bool(env.get("XM_TEST_SHARED_REVIEW_CONTROL")),
                  "real_sage": env.get("XM_TEST_REAL_SAGE") == "1",
                  "selected_tests": [t["id"] for t in tests]}
    for name, path in (("harness", HARNESS), ("source", source)):
        provenance[name] = {"path": str(path)}
        for key, command in (("commit", ["rev-parse", "HEAD"]), ("status", ["status", "--porcelain"])):
            proc = subprocess.run(["git", "-C", str(path), *command], capture_output=True, text=True)
            if proc.returncode:
                print(f"WARNING: cannot establish {name} {key}", file=sys.stderr)
                return 2
            provenance[name][key] = proc.stdout.strip()
    (out / "provenance.json").write_text(json.dumps(provenance, indent=2))
    results = []

    def run_step(name, command):
        start = time.monotonic()
        log = out / (name + ".log")
        print(f"Running {name} ...", flush=True)
        with log.open("w") as stream:
            try:
                code = subprocess.run([str(c) for c in command], cwd=source, env=env,
                                      stdout=stream, stderr=subprocess.STDOUT).returncode
            except OSError as exc:
                print(exc, file=stream)
                code = 2
        result = {"test": name, "exit": code,
                  "seconds": round(time.monotonic()-start, 2), "log": str(log)}
        # A diagnostic may return zero while retaining an expected defect.
        label = ("EXIT 0" if name.startswith(("a11y-", "tagged-pdf-")) else "PASS") if code == 0 else "NONZERO"
        print(f"{name}: {label} ({result['seconds']}s)", flush=True)
        return result

    def run(name, command):
        result = run_step(name, command)
        results.append(result)
        return result["exit"]

    def unavailable(name, reason):
        print(f"{name}: UNAVAILABLE ({reason})", file=sys.stderr)
        results.append({"test": name, "exit": 2, "status": "unavailable", "reason": reason})

    py = sys.executable
    parallel_commands = []
    for test in tests:
        name, kind = test["id"], test["kind"]
        if kind == "functional":
            if name == "test-compare-matrix":
                cmd = [py, HERE / (name + ".py")]
            else:
                script = HERE / (name + ".sh")
                if args.contract == "master" and name in ("check-foldable", "check-html-review"):
                    script = HERE / "contracts/master" / (name + ".sh")
                cmd = ["bash", script]
                if name == "run-option-matrix":
                    cmd.append(out / "matrix")
            if args.jobs > 1 and name in PARALLEL_ORDER and args.contract == "integration":
                parallel_commands.append((name, cmd))
            else:
                run(name, cmd)
        elif kind == "runner-unit":
            run(name, [py, HERE / "test-regression-runner.py"])
        elif kind == "unit":
            run(name, [py, A11Y / test["file"]])
        elif kind == "html":
            profile = test["profile"]
            target = out / name
            run(name + "-build", ["bash", A11Y / "run-html.sh", source, target, profile])
            if (target / "builds.tsv").exists():
                run(name + "-inspect", [py, A11Y / "check-html-semantics.py", target, "--profile", profile])
            else:
                unavailable(name + "-inspect", "missing HTML build manifest")
    if parallel_commands:
        print(f"Running {len(parallel_commands)} audited suites with up to {args.jobs} jobs", flush=True)
        results.extend(run_batches(parallel_commands,
                                   bool(env.get("XM_TEST_SHARED_REVIEW_CONTROL")),
                                   args.jobs, run_step))
    for test in tests:
        if test["kind"] != "runtime":
            continue
        name = test["id"]
        targets = [out / dependency for dependency in test["requires"]]
        if any(not (target / "html-semantics.json").is_file() for target in targets):
            unavailable(name, "missing retained static HTML evidence")
            continue
        tool, asset, flag = {
            "a11y-browser": ("browser", None, None),
            "a11y-mathjax": ("mathjax", args.mathjax, "--mathjax"),
            "a11y-axe": ("axe", args.axe, "--axe"),
        }[name]
        cmd = [py, A11Y / f"check-html-{tool}.py", *targets,
               "--output", out / f"{name}.json"]
        if flag:
            if not asset:
                unavailable(name, f"configure {flag} or XM_TEST_{tool.upper()}")
                continue
            cmd.extend([flag, Path(asset).expanduser().resolve()])
        run(name, cmd)
    if cases is not None:
        target = out / "tagged-pdf"
        cmd = [py, A11Y / "run-pdf.py", "--checkout", source, "--output", target]
        for case in cases:
            cmd.extend(["--case", case])
        run("tagged-pdf-build", cmd)
        # Partial targeted groups only use the inspectors with relevant assertions.
        layers = ["semantics", "mathml", "objects", "hidden"] if not cases else ["semantics", "mathml"]
        for layer in layers:
            name = "tagged-pdf-" + layer
            if (target / "summary.json").exists():
                run(name, [py, A11Y / f"check-pdf-{layer}.py", target / "summary.json", "--output", target / f"{layer}.json"])
            else:
                unavailable(name, "missing tagged PDF summary")
    (out / "results.json").write_text(json.dumps(results, indent=2))
    diagnostics = summarize(out, results)
    if diagnostics:
        print("Static accessibility evidence (native case statuses):")
        print("\n".join(diagnostics))
    # Emit complete, grouped excerpts after all parallel workers finish.
    # Keep successful logs quiet and preserve all original logs on disk.
    excerpts = failure_log_excerpts(results)
    if excerpts:
        print("\nFailure log excerpts:")
        print("\n\n".join(excerpts))
    print("Evidence:", out)
    print(f"{sum(r['exit']==0 for r in results)} zero-exit steps; {sum(r['exit']!=0 for r in results)} nonzero")
    if invalid:
        print("WARNING: requested selection was incomplete; overall exit 2", file=sys.stderr)
    return 2 if invalid else int(any(r["exit"] for r in results))


if __name__ == "__main__":
    sys.exit(main())
