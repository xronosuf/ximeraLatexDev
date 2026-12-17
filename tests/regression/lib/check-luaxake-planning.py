#!/usr/bin/env python3
"""Check the real LuaXake CLI discovery/compile plan on disposable sources."""
import argparse
import os
from pathlib import Path
import re
import subprocess
import time

PARENT = "parent.tex"
CHILD = "child/first.tex"
EXERCISE = "exercises/second.tex"
INDEPENDENT = "independent.tex"
DOCUMENTS = {PARENT, CHILD, EXERCISE, INDEPENDENT}
FRAGMENTS = {"fragment.tex", "leaf.tex", "decoy.tex"}
ALL_FILES = DOCUMENTS | FRAGMENTS

SOURCES = {
    PARENT: r"""\documentclass [handout] {xourse}
\title{Planning parent}
\begin{document}
\activity{child/first}
\input{fragment.tex}
\exerciseCollection{exercises/}{second}
\newcommand{\fakeInput}[1]{\input{#1}}
\input{\dynamicFile}
% \activity{comment-missing}
\begin{verbatim}
\activity{verbatim-missing}
\end{verbatim}
\end{document}
""",
    CHILD: r"""\documentclass
 [handout]
 {ximera}
\title{Planning child}
\begin{document}
\input{../leaf}
\end{document}
""",
    EXERCISE: r"""\documentclass{ximera}
\xmtitle{Planning exercise}
\begin{document}
Exercise content.
\end{document}
""",
    INDEPENDENT: r"""\documentclass{article}
\title{Independent article}
\begin{document}
Independent content.
\end{document}
""",
    "fragment.tex": r"""% \documentclass{ximera} \title{Fake fragment title}
Ordinary input fragment.
""",
    "leaf.tex": "Leaf content.\n",
    "decoy.tex": r"""% \documentclass{article} \title{Comment title}
\begin{verbatim}
\documentclass{ximera}
\title{Verbatim title}
\end{verbatim}
""",
}


def parse_info(raw):
    """Read actual selected compilation order and involved-file manifest."""
    raw = re.sub(r"\x1b\[[0-9;]*m", "", raw)
    lines = raw.splitlines()
    status = [i for i, line in enumerate(lines)
              if re.fullmatch(r"\[STATUS\s*\]\s+main\s*:\s+\d+ files? needs? compiling(?:: .+)?", line)]
    empty = [i for i, line in enumerate(lines)
             if re.fullmatch(r"\[INFO\s*\]\s+main\s*:\s+No files need compiling", line)]
    assert len(status) + len(empty) == 1, ("missing/ambiguous compile plan", status, empty)
    plan = []
    if status:
        i = status[0]
        match = re.search(r"(\d+) files? needs? compiling(?:: (.+))?$", lines[i])
        count, single = int(match.group(1)), match.group(2)
        if count == 1:
            assert single, lines[i]
            plan = [single]
        else:
            for n, line in enumerate(lines[i+1:i+1+count], 1):
                m = re.fullmatch(r"\[INFO\s*\]\s+main\s*:\s+(\d+)\s+(.+)", line)
                assert m and int(m.group(1)) == n, ("invalid plan item", line)
                plan.append(m.group(2))
            assert len(plan) == count, (plan, count)
    manifests = [(i, int(m.group(1))) for i, line in enumerate(lines)
                 if (m := re.fullmatch(r"\[INFO\s*\]\s+main\s*:\s+Got (\d+) tex files:", line))]
    assert len(manifests) == 1, ("missing/ambiguous involved file manifest", manifests)
    i, count = manifests[0]
    involved = lines[i+1:i+1+count]
    assert len(involved) == count and len(set(involved)) == count, involved
    assert len(plan) == len(set(plan)) and set(plan) <= set(involved), (plan, involved)
    classes = dict(re.findall(r"(?m)^\[DEBUG\s*\]\s+files\s*:\s+(\S+)\s+has documentclass (\S+)\s*$", raw))
    titled = set(re.findall(r"(?m)^\[DEBUG\s*\]\s+files\s*:\s+(\S+)\s+has title .+$", raw))
    return plan, set(involved), classes, titled


def check_plan(plan, expected, dependencies=()):
    assert set(plan) == set(expected) and len(plan) == len(expected), (plan, expected)
    for before, after in dependencies:
        assert plan.index(before) < plan.index(after), ("dependency planned after dependent", plan, before, after)


def inspect(source, output):
    project = output / "project"
    project.mkdir()
    base = int(time.time()) - 300
    for rel, content in SOURCES.items():
        p = project / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(content, encoding="utf-8")
        os.utime(p, (base, base))

    def info(label, *args):
        command = ["texlua", str(source / "luaxake/luaxake"), "info", "--debug",
                   "--compile", "html", "--configfile", str(source / "ximera.cfg"), *args]
        proc = subprocess.run(command, cwd=project, capture_output=True, text=True,
                              encoding="utf-8", timeout=45)
        (output / (label + ".log")).write_text(proc.stdout + "\n" + proc.stderr, encoding="utf-8")
        assert proc.returncode == 0, (label, proc.returncode, proc.stderr, proc.stdout[-3000:])
        return parse_info(proc.stdout)

    order = ((CHILD, PARENT), (EXERCISE, PARENT))
    plan, involved, classes, titled = info("01-classification", ".")
    check_plan(plan, DOCUMENTS, order)
    assert involved == ALL_FILES, ("H40/H41 involved files", involved)
    assert classes == {PARENT: "xourse", CHILD: "ximera", EXERCISE: "ximera", INDEPENDENT: "article"}, classes
    assert titled == DOCUMENTS, ("H40 title classification", titled)
    print("PASS: H40 options, whitespace, ordinary article, comments and verbatim classification", flush=True)

    plan, involved, _, _ = info("02-parent-dependencies", PARENT)
    check_plan(plan, DOCUMENTS - {INDEPENDENT}, order)
    assert involved == ALL_FILES - {INDEPENDENT, "decoy.tex"}, ("H41 direct/transitive dependencies", involved)
    print("PASS: H41 activity/input/exerciseCollection paths, placeholders and dependency order", flush=True)

    plan, involved, _, _ = info("03-no-dependencies", "--nodependencies", PARENT)
    check_plan(plan, {PARENT})
    assert involved == {PARENT}, ("H44 unselected dependency leaked into selection", involved)
    print("PASS: H44 explicit no-dependencies selection", flush=True)

    def fresh(rel):
        p = (project / rel).with_suffix(".html")
        p.write_text("Synthetic fresh planning artifact.\n", encoding="utf-8")
        os.utime(p, (base + 100, base + 100))
        return p

    for rel in DOCUMENTS:
        fresh(rel)
    check_plan(info("04-fresh", ".")[0], set())
    (project / CHILD).with_suffix(".html").unlink()
    check_plan(info("05-missing", ".")[0], {CHILD})
    fresh(CHILD)
    os.utime(project / "leaf.tex", (base + 200, base + 200))
    check_plan(info("06-transitive", ".")[0], {CHILD, PARENT}, ((CHILD, PARENT),))
    os.utime(project / "leaf.tex", (base, base))
    os.utime(project / INDEPENDENT, (base + 200, base + 200))
    check_plan(info("07-direct-source", ".")[0], {INDEPENDENT})
    print("PASS: H43 fresh/missing output and direct/transitive mtime invalidation", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    inspect(args.source.resolve(), args.output.resolve())
