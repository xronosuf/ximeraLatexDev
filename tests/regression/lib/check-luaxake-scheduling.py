#!/usr/bin/env python3
"""Verify real LuaXake scheduling, retries, failures and variant cleanup."""
import argparse
import json
from pathlib import Path
import re
import shlex
import subprocess


def check_events(records, expected, limit, required_peak, dependencies=()):
    """Assert balanced job lifetimes, exact statuses, limits and ordering."""
    active = set()
    starts, ends = {}, {}
    peak = 0
    previous = -1
    for ev in sorted(records, key=lambda ev: ev["time_ns"]):
        key = (ev["job"], ev["attempt"])
        t = ev["time_ns"]
        assert t > previous, ("ambiguous event timestamps", ev)
        previous = t
        if ev["event"] == "start":
            assert key not in starts and key not in active, ("duplicate start", ev)
            assert ev["status"] is None, ev
            starts[key] = t
            active.add(key)
            peak = max(peak, len(active))
            assert len(active) <= limit, ("over concurrency limit", limit, active)
        elif ev["event"] == "end":
            assert key in active, ("end without start", ev)
            active.remove(key)
            ends[key] = (t, ev["status"])
        else:
            raise AssertionError(("unknown event", ev))
    assert not active, ("unfinished worker", active)
    assert set(starts) == set(ends) == set(expected), (starts, ends, expected)
    actual = {key: value[1] for key, value in ends.items()}
    assert actual == expected, ("wrong worker statuses", actual, expected)
    assert peak >= required_peak, ("concurrency was not exercised", peak, required_peak)
    for before, after in dependencies:
        assert ends[before][0] < starts[after], ("dependency ordering violated", before, after)
    return peak


def actual_events(project):
    return [json.loads(line) for line in (project / "events.jsonl").read_text().splitlines()]


def check_publication(project, job, success=True):
    path = project / (job + ".html")
    if success:
        assert path.is_file() and ("Worker marker " + job) in path.read_text(), path
    else:
        assert not path.exists(), ("unexpected successful output", path)


def inspect(source, output):
    worker = Path(__file__).resolve().parents[1] / "historical-fixtures/luaxake-worker.py"
    compiler = "python3 " + shlex.quote(str(worker)) + " @{filename}"
    errors = []

    def run(label, check):
        try:
            detail = check()
            print("PASS:", label, detail or "", flush=True)
        except (AssertionError, OSError, ValueError, subprocess.TimeoutExpired) as exc:
            errors.append(label)
            print("FAIL:", label, exc, flush=True)

    def project(name, jobs, invalid_jobs=False):
        folder = output / name
        folder.mkdir()
        for job, dependency in jobs.items():
            inclusion = "\\input{" + dependency + "}\n" if dependency else ""
            (folder / (job + ".tex")).write_text(
                "\\documentclass{ximera}\n\\title{Title " + job + "}\n"
                "\\begin{document}\n" + inclusion + "Fixture.\n\\end{document}\n")
        (folder / "settings.lua").write_text(
            "compilers = {html = {command = " + json.dumps(compiler) + ", check_log = false}}\n"
            + ('jobs = "invalid-jobs"\n' if invalid_jobs else ""))
        return folder

    def cli(folder, label, cmd, *args):
        command = ["texlua", str(source / "luaxake/luaxake"), cmd, "--debug",
                   "--compile", "html", "--settingsfile", str(folder / "settings.lua"),
                   "--configfile", str(source / "ximera.cfg"), *args]
        proc = subprocess.run(command, cwd=folder, capture_output=True, text=True,
                              encoding="utf-8", timeout=60)
        log = proc.stdout + "\n" + proc.stderr
        (folder / (label + ".log")).write_text(log, encoding="utf-8")
        return proc.returncode, re.sub(r"\x1b\[[0-9;]*m", "", log)

    def retry_and_parallel():
        p = project("parallel-retry", {"retry": None, "dependent": "retry",
                                       "independent": None, "spare": None})
        status, log = cli(p, "bake", "bake", "-j", "2", ".")
        expected = {("retry", 1): 0, ("retry", 2): 0, ("dependent", 1): 0,
                    ("independent", 1): 0, ("spare", 1): 0}
        peak = check_events(actual_events(p), expected, 2, 2,
                            [(("retry", 1), ("retry", 2)), (("retry", 2), ("dependent", 1))])
        assert status == 0, ("unexpected bake failure", status, log[-2000:])
        assert re.search(r"html\|retry\.tex scheduled for RETRY", log), "retry not requested"
        for job in ("retry", "dependent", "independent", "spare"):
            check_publication(p, job)
        assert "Final retry title" in (p / "retry.html").read_text()
        return "peak=%d, prerequisite completed and published after actual retry" % peak

    def failure_and_serial():
        p = project("failed-prerequisite", {"doomed": None, "blocked": "doomed",
                                            "independent": None, "spare": None})
        for job in ("independent", "spare"):
            for suffix in (".lg", ".handout.lg"):
                (p / (job + suffix)).write_text("Other variant evidence\n")
        status, log = cli(p, "bake", "bake", "-j", "1", ".")
        expected = {("doomed", 1): 7, ("independent", 1): 0, ("spare", 1): 0}
        check_events(actual_events(p), expected, 1, 1)
        assert status != 0 and "Bake succeeded" not in log, (status, log[-2000:])
        assert re.search(r"blocked\.tex: SKIPPED \(html\|doomed\.tex failed\)", log), log[-2500:]
        check_publication(p, "blocked", False)
        check_publication(p, "doomed", False)
        assert not (p / "doomed.online.html").exists(), "failed intermediate remained in place"
        assert (p / "doomed.online.html.failed").is_file(), "failed intermediate not retained"
        for job in ("independent", "spare"):
            check_publication(p, job)
            assert not (p / (job + ".online.lg")).exists(), ("own temporary survived", job)
            for suffix in (".lg", ".handout.lg"):
                assert (p / (job + suffix)).read_text() == "Other variant evidence\n", (job, suffix)
            assert (p / (job + ".tex")).is_file()
        return "failed prerequisite skipped dependent; independent jobs finished, peak=1"

    def invalid_jobs_fallback():
        p = project("invalid-jobs", {"one": None, "two": None, "three": None},
                    invalid_jobs=True)
        status, log = cli(p, "fallback", "bake", ".")
        assert status == 0 and "n_jobs was invalid. Setting to 2" in log, (status, log[-2000:])
        peak = check_events(actual_events(p), {(job, 1): 0 for job in ("one", "two", "three")}, 2, 2)
        for job in ("one", "two", "three"):
            check_publication(p, job)
        return "invalid configuration fell back to two concurrent workers, peak=%d" % peak

    def job_bounds():
        p = project("bounds", {"one": None})
        for n in (1, 1000, 0, 1001):
            status, log = cli(p, "jobs-" + str(n), "info", "-j", str(n), "one.tex")
            if n in (1, 1000):
                assert status == 0 and "1 file needs compiling: one.tex" in log, (n, status, log[-2000:])
            else:
                assert status != 0, ("out-of-range job count accepted", n, status, log[-2000:])
        assert not (p / "events.jsonl").exists()
        return "1 and 1000 accepted; 0 and 1001 rejected"

    def explicit_cleanup():
        p = project("cleanup", {"one": None})
        fixtures = {"one.online.lg": "Online temporary", "one.lg": "PDF temporary",
                    "one.handout.lg": "Handout temporary", "one.html": "Published HTML",
                    "one.pdf": "PDF artifact", "unrelated.online.lg": "Unrelated temporary"}
        for name, data in fixtures.items():
            (p / name).write_text(data)
        before = (p / "one.tex").read_bytes()
        status, log = cli(p, "dry-clean", "clean", "--check", "one.tex")
        assert status == 0, (status, log[-2000:])
        assert all((p / name).read_text() == data for name, data in fixtures.items())
        status, log = cli(p, "clean", "clean", "one.tex")
        assert status == 0 and not (p / "one.online.lg").exists(), (status, log[-2000:])
        for name, data in fixtures.items():
            if name != "one.online.lg":
                assert (p / name).read_text() == data, ("unexpected cleanup", name)
        assert (p / "one.tex").read_bytes() == before
        return "dry run retained all files; live clean removed only selected online temporary"

    def missing_source():
        p = project("missing-source", {})
        status, log = cli(p, "missing", "bake", "nonexistent.tex")
        assert "no such file or directory" in log.lower() and "nonexistent.tex" in log, log[-2000:]
        assert not (p / "events.jsonl").exists() and "Bake succeeded" not in log, log[-2000:]
        # An explicit missing input must propagate failure to the calling script.
        assert status != 0, ("explicit missing source reported with zero exit", status, log[-1200:])

    run("H42/H50 real concurrent scheduler, retry and prerequisite ordering", retry_and_parallel)
    run("H42/H47/H50 serial failure propagation, independent tasks and automatic cleanup", failure_and_serial)
    run("H50 invalid job-count fallback", invalid_jobs_fallback)
    run("H50 CLI job-count bounds", job_bounds)
    run("H47 infix-specific and dry-run cleanup", explicit_cleanup)
    run("H47 missing explicit source rejection", missing_source)
    if errors:
        raise SystemExit("Failed historical assertions: " + ", ".join(errors))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    inspect(args.source.resolve(), args.output.resolve())
