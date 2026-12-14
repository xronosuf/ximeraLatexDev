"""Resolve a source branch without changing any developer working tree."""
from contextlib import contextmanager
from pathlib import Path
import subprocess
import sys


def git(repo, *args):
    return subprocess.run(["git", "-C", str(repo), *args],
                          capture_output=True, text=True)


def repository(path):
    result = git(path, "rev-parse", "--show-toplevel")
    if result.returncode:
        raise ValueError(f"Not a Git checkout: {path}\n{result.stderr.strip()}")
    return Path(result.stdout.strip()).resolve()


def resolve_branch(repo, branch):
    """Prefer local branch, then explicit remote branch, then origin fallback."""
    if branch.startswith("refs/"):
        candidates = [branch]
    else:
        candidates = [f"refs/heads/{branch}", f"refs/remotes/{branch}",
                      f"refs/remotes/origin/{branch}"]
    for ref in candidates:
        result = git(repo, "rev-parse", "--verify", "--quiet", f"{ref}^{{commit}}")
        if result.returncode == 0:
            return ref, result.stdout.strip()
    raise ValueError(f"Branch {branch!r} not found in {repo}. "
                     "Fetch the desired branch or specify a local/remote branch explicitly.")


@contextmanager
def source_checkout(repo, branch, working_tree, out):
    """Use an isolated committed snapshot, or explicitly opt into current files."""
    if working_tree:
        yield repo, "working-tree"
        return
    ref, commit = resolve_branch(repo, branch)
    target = out / "source"
    result = git(repo, "worktree", "add", "--detach", str(target), commit)
    (out / "worktree-add.log").write_text(result.stdout + result.stderr)
    if result.returncode:
        raise ValueError(f"Could not create worktree for {ref}; see {out / 'worktree-add.log'}")
    try:
        print(f"Testing {ref} at {commit} in {target}", flush=True)
        yield target, ref
    finally:
        result = git(repo, "worktree", "remove", str(target))
        (out / "worktree-remove.log").write_text(result.stdout + result.stderr)
        if result.returncode:
            # Do not force removal: a failing test may have changed source files.
            raise ValueError(f"WARNING: worktree retained at {target}; "
                             f"inspect {out / 'worktree-remove.log'} before removing it.")
