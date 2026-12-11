#!/usr/bin/env python3
"""Run the fixed historical accessibility matrix without switching source branches."""
import argparse
import json
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
REVISIONS = {
    "pre-styling": "c2ee20000f5ce1ca5dea2f12505fbeb54c6cd9c1",
    "post-styling": "0456d986d5563f53964eed89c9c2a70838075521",
    "integration": "1b3da4c87b536873d834086e483ebb484121a09f",
}
OLDER = "52cf7ceef6093c9d442d0084f8f2e29da7796db9"


def run(command, cwd=ROOT):
    print("+", " ".join(map(str, command)), flush=True)
    return subprocess.run(list(map(str, command)), cwd=cwd, check=False).returncode


def resolve(ref):
    p = subprocess.run(["git", "rev-parse", "--verify", ref + "^{commit}"],
                       cwd=ROOT, capture_output=True, text=True)
    return p.stdout.strip() if p.returncode == 0 else None


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--output", type=Path, required=True,
                    help="New/empty directory outside checkout; detached worktrees are retained")
    ap.add_argument("--include-older", action="store_true")
    ap.add_argument("--master-ref", help="Optional fetched master ref or SHA, e.g. upstream/master")
    ap.add_argument("--verapdf", default="verapdf", help="CLI executable or absolute path")
    ap.add_argument("--compile-only", action="store_true")
    args = ap.parse_args()
    out = args.output.resolve()
    if out.is_relative_to(ROOT) or (out.exists() and any(out.iterdir())):
        ap.error("Choose a new or empty output directory outside the repository")
    refs = dict(REVISIONS)
    if args.include_older:
        refs = {"older-baseline": OLDER, **refs}
    if args.master_ref:
        refs["upstream-master"] = args.master_ref
    revisions = {name: resolve(ref) for name, ref in refs.items()}
    missing = [f"{name}: {refs[name]}" for name, sha in revisions.items() if not sha]
    if missing:
        ap.error("Missing commits; fetch upstream and origin first: " + ", ".join(missing))
    out.mkdir(parents=True, exist_ok=True)
    manifest = {"revisions": revisions, "runs": {}, "comparisons": {}}
    manifest_path = out / "matrix.json"

    def save():
        manifest_path.write_text(json.dumps(manifest, indent=2) + "\n")

    save()
    for name, sha in revisions.items():
        wt = out / "worktrees" / name
        results = out / "results" / name
        wt.parent.mkdir(parents=True, exist_ok=True)
        code = run(["git", "worktree", "add", "--detach", wt, sha])
        entry = {"worktree": str(wt), "results": str(results), "worktree_exit": code}
        manifest["runs"][name] = entry
        if code == 0:
            cmd = [sys.executable, HERE / "run-pdf.py", "--checkout", wt,
                   "--output", results, "--verapdf", args.verapdf]
            if args.compile_only:
                cmd.append("--compile-only")
            entry["runner_exit"] = run(cmd)
        save()
    if not args.compile_only:
        pairs = [("pre-styling", "post-styling", False),
                 ("post-styling", "integration", False),
                 ("post-styling", "post-styling", True),
                 ("integration", "integration", True)]
        if args.include_older:
            pairs.insert(0, ("older-baseline", "pre-styling", False))
        if args.master_ref:
            pairs.append(("upstream-master", "integration", False))
        (out / "comparisons").mkdir()
        for a, b, style in pairs:
            name = a + ("-style-pair" if style else "-to-" + b)
            left = out / "results" / a / "summary.json"
            right = out / "results" / b / "summary.json"
            if not left.is_file() or not right.is_file():
                manifest["comparisons"][name] = {"status": "incomplete", "exit": 2}
                save()
                continue
            cmd = [sys.executable, HERE / "compare-pdf.py", left, right,
                   "--output", out / "comparisons" / (name + ".json")]
            if style:
                cmd.append("--style-pair")
            code = run(cmd)
            manifest["comparisons"][name] = {"exit": code}
            save()
    print("Matrix summary:", manifest_path)
    print("Retained detached worktrees; remove with git worktree remove <path> when finished.")
    if any(r["worktree_exit"] or "runner_exit" not in r for r in manifest["runs"].values()):
        return 2
    if any(c["exit"] == 2 for c in manifest["comparisons"].values()):
        return 2
    return int(any(r["runner_exit"] for r in manifest["runs"].values()) or
               any(c["exit"] for c in manifest["comparisons"].values()))


if __name__ == "__main__":
    sys.exit(main())
