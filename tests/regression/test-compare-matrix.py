#!/usr/bin/env python3
"""Positive and negative tests for the narrow, opt-in xmjax migration allowance."""
import importlib.util
from pathlib import Path

spec = importlib.util.spec_from_file_location("matrix", Path(__file__).with_name("compare-matrix.py"))
matrix = importlib.util.module_from_spec(spec)
spec.loader.exec_module(matrix)
check = matrix.expected_feature_sidecar_change
problem = br"\newcommand {\ConfigureQuestionEnv }[2]{\stepcounter {problem@Depth} \ifnumberedProblems \noNumberedProblemsfalse \else \noNumberedProblemstrue \fi }" + b"\n"
title = br"\newcommand {\maketitle }[0]{\@title \ifnotoc \else \tableofcontents \clearpage \fi }" + b"\n"
unchanged = br"\newcommand {\courseMath }[1]{#1+1}" + b"\n"
new_problem = problem.replace(br"\ifnumberedProblems ", br"\ifxmShowOnlineProblemNumbers ")
new_title = title.replace(br"\ifnotoc \else \tableofcontents ", br"\ifxmShowBookTOC \tableofcontents ")
assert check(problem + unchanged, new_problem + unchanged) == (r"\ConfigureQuestionEnv",)
assert set(check(title + problem + unchanged, new_title + new_problem + unchanged)) == {r"\ConfigureQuestionEnv", r"\maketitle"}
assert not check(problem + unchanged, new_problem + unchanged.replace(b"+1", b"+2"))
assert not check(problem, new_problem.replace(b"false", b"true"))
assert not check(title, new_title.replace(br"\clearpage ", b""))
assert not check(problem, new_problem + b"\n")
assert not check(problem, b"")
assert not check(problem + problem, new_problem + new_problem)
assert not check(problem.replace(b"@", b""), new_problem.replace(b"@", b""))
assert not check(problem.replace(b"ConfigureQuestionEnv", b"courseMacro"), new_problem.replace(b"ConfigureQuestionEnv", b"courseMacro"))
print("PASS: reviewed substitutions accepted; unrelated or missing bytes rejected")
