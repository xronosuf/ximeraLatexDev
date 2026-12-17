#!/usr/bin/env python3
"""Small, standard-library tests; no TeX installation required."""
import contextlib
import importlib.util
import io
import json
from pathlib import Path
import subprocess
import tempfile
import unittest

from source_checkout import resolve_branch, source_checkout
from parallel_suites import batches, run_batches
from report_accessibility import summarize, details

spec = importlib.util.spec_from_file_location(
    "runner", Path(__file__).with_name("run-regression.py"))
runner = importlib.util.module_from_spec(spec)
spec.loader.exec_module(runner)

theorem_spec = importlib.util.spec_from_file_location(
    "theorem_html", Path(__file__).with_name("check-theorem-html.py"))
theorem_html = importlib.util.module_from_spec(theorem_spec)
theorem_spec.loader.exec_module(theorem_html)


class SelectionTests(unittest.TestCase):
    def test_styling_is_union(self):
        def ids(*names):
            tests, invalid = runner.select(names)
            self.assertFalse(invalid)
            return {t["id"] for t in tests}
        self.assertEqual(ids("styling"), ids("pdf-styling", "html-styling"))
        self.assertEqual(ids("basic"), ids("smoke"))
        self.assertNotIn("check-course-css-bake", ids("pdf-styling"))
        self.assertIn("check-course-css-bake", ids("html-styling"))
        self.assertIn("check-pdf-styling-core", ids("pdf-styling"))
        self.assertEqual(ids("all"), {t["id"] for t in runner.REGISTRY if not t.get("optional")})
        self.assertNotIn("check-answer-collection", ids("sage"))
        self.assertNotIn("check-answer-collection", ids("grading"))
        self.assertIn("check-answer-collection", ids("check-answer-collection"))
        self.assertNotIn("check-developer-manual", ids("all"))
        self.assertNotIn("check-developer-manual", ids("build"))
        self.assertIn("check-developer-manual", ids("check-developer-manual"))
        self.assertIn("check-luaxake-companion", ids("build"))

    def test_functional_profile_excludes_deferred_and_accessibility(self):
        tests, invalid = runner.select(["functional"])
        self.assertFalse(invalid)
        self.assertEqual([t["id"] for t in tests],
                         [t["id"] for t in runner.REGISTRY
                          if t["kind"] == "functional" and not t.get("optional")])

    def test_default_jobs_respect_contract_and_working_tree(self):
        from unittest.mock import patch
        with patch.object(runner.os, "cpu_count", return_value=8):
            self.assertEqual(runner.default_jobs("integration", False), 2)
            self.assertEqual(runner.default_jobs("integration", True), 1)
            self.assertEqual(runner.default_jobs("master", False), 1)
        for count in (1, None):
            with patch.object(runner.os, "cpu_count", return_value=count):
                self.assertEqual(runner.default_jobs("integration", False), 1)

    def test_unknown_warns_and_preserves_valid(self):
        with contextlib.redirect_stderr(io.StringIO()) as stderr:
            tests, invalid = runner.select(["check-generated", "bad-name", "check-generated"])
        self.assertTrue(invalid)
        self.assertIn("WARNING", stderr.getvalue())
        self.assertEqual([t["id"] for t in tests], ["check-generated"])

    def test_runtime_dependencies_are_selected_once(self):
        tests, invalid = runner.select(["a11y-mathjax", "a11y-html-math-responses"])
        self.assertFalse(invalid)
        self.assertEqual([t["id"] for t in tests],
                         ["a11y-html-math-responses", "a11y-mathjax"])
        tests, invalid = runner.select(["a11y-browser", "a11y-axe"])
        self.assertFalse(invalid)
        self.assertEqual(sum(t["kind"] == "html" for t in tests), 4)

    def test_pdf_case_union(self):
        tests, _ = runner.select(["a11y-theorems", "a11y-problems"])
        cases = runner.pdf_cases(tests)
        self.assertEqual(cases.count("article-control"), 1)
        self.assertIn("ximera-theorem-styled", cases)
        self.assertIn("ximera-problem-math-answer-traditional", cases)
        tests, _ = runner.select(["a11y-theorems", "a11y-pdf"])
        self.assertEqual(runner.pdf_cases(tests), [])

    def test_template_matches_registry(self):
        lines = (runner.HERE / "custom-tests.example.conf").read_text().splitlines()
        names = [line.split()[2] for line in lines if line.startswith("# include ")]
        self.assertEqual(names, list(runner.TESTS))
        self.assertEqual(len(names), len(set(names)))


class FailureLogTests(unittest.TestCase):
    def test_failed_tails_are_bounded_and_passes_are_quiet(self):
        with tempfile.TemporaryDirectory() as tmp:
            failed = Path(tmp) / "failed.log"
            passed = Path(tmp) / "passed.log"
            failed.write_text("".join(f"line {i:03d}\n" for i in range(50))
                              + "x" * 3000 + "END\n")
            passed.write_text("SUCCESS LOG MUST STAY QUIET\n")
            results = [
                {"test": "passed", "exit": 0, "log": str(passed)},
                {"test": "failed", "exit": 1, "log": str(failed)},
                {"test": "unavailable", "exit": 2, "reason": "no build"},
            ]
            excerpts = runner.failure_log_excerpts(results)
            self.assertEqual(len(excerpts), 1)
            output = excerpts[0]
            self.assertIn("failed (exit 1)", output)
            self.assertIn(str(failed), output)
            self.assertIn("last 40 of 51 lines", output)
            self.assertNotIn("line 010", output)
            self.assertIn("line 011", output)
            self.assertIn("line 049", output)
            self.assertIn("long line truncated", output)
            self.assertTrue(output.endswith("END"))
            self.assertNotIn("x" * 2001, output)
            self.assertNotIn("SUCCESS LOG MUST STAY QUIET", output)

    def test_short_empty_and_missing_logs(self):
        with tempfile.TemporaryDirectory() as tmp:
            short = Path(tmp) / "short.log"
            empty = Path(tmp) / "empty.log"
            missing = Path(tmp) / "missing.log"
            short.write_bytes(b"first\nlast\xff\n")
            empty.touch()
            results = [{"test": p.stem, "exit": 2, "log": str(p)}
                       for p in (short, empty, missing)]
            excerpts = runner.failure_log_excerpts(results)
            self.assertEqual(len(excerpts), 3)
            self.assertIn("first\nlast\ufffd", excerpts[0])
            self.assertNotIn("Showing last", excerpts[0])
            self.assertIn("[Empty log]", excerpts[1])
            self.assertIn("[Log unavailable:", excerpts[2])


class TheoremContractTests(unittest.TestCase):
    def test_independent_tokens_and_unique_ids(self):
        theorem_html.check(
            '<div id="problem1" class="theorem-like problem-environment definition"></div>'
            '<div id="problem2" class="problem-environment theorem-like"><section></section></div>'
        )

    def test_fused_class_missing_token_and_duplicate_id_fail(self):
        for bad in (
            '<div id="problem1" class="theorem-like-problem-environment"></div>',
            '<div id="problem1" class="theorem-like"></div>',
            '<div id="problem1" class="theorem-like problem-environment"></div>'
            '<span id="problem1"></span>',
        ):
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                theorem_html.check(bad, expected=1)


class HistoricalMathInspectorTests(unittest.TestCase):
    def test_exports_preserve_literals_and_reject_escaped_comparisons(self):
        spec = importlib.util.spec_from_file_location(
            "math_html", runner.HERE / "lib/inspect-math-html.py")
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        expected = r"""
\newcommand {\historicalLess}[2]{#1<#2}
\newcommand {\historicalGreater}[2]{#1>#2}
\newcommand {\historicalTwice}[1]{2#1}
\DeclareMathOperator{\historicalRank}{rank}
\newenvironment{prompt}{}{}
"""
        source = expected.replace("#", "##") + r"\newcommand{\historicalLabelOnly}{\label{historical:unused}}"
        mod.check_exports(source, expected)
        for bad in (expected.replace("<", "&lt;"),
                    expected.replace("#1", "##1"),
                    expected + r"\newcommand{\historicalLabelOnly}{\label{x}}"):
            with self.subTest(bad=bad), self.assertRaises(AssertionError):
                mod.check_exports(source, bad)

    def test_page_rejects_lost_content_or_corrupted_script(self):
        spec = importlib.util.spec_from_file_location(
            "math_html", runner.HERE / "lib/inspect-math-html.py")
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        raw = r"""<html><body>HistoricalMathBeforeMarker
<script type="math/tex">\historicalLess{1}{2}\historicalGreater{4}{3}
\historicalRank(A)\historicalTwice{2}
\mathrm{AlignFirstMarker}\mathrm{AlignSecondMarker}</script>
HistoricalAlignmentAfterMarker
<script>function historicalValidator(student, instructor) {
const message = "a'b"; return message.length < 5 && student === instructor;
}</script>
HistoricalValidatorPromptMarker
<script type="math/tex">\answer[validator=historicalValidator]{7}</script>
<div data-feedback="script" id="feedback2">
<script>function feedback2() { return 3<4; }</script>
HistoricalFeedbackMarker</div>HistoricalMathAfterMarker</body></html>"""
        mod.check_page(raw)
        for bad in (raw.replace("AlignSecondMarker", ""),
                    raw.replace("3<4", "3&lt;4"),
                    raw.replace("validator=historicalValidator", "validator=wrong"),
                    raw.replace("a'b", "ab")):
            with self.subTest(bad=bad), self.assertRaises(AssertionError):
                mod.check_page(bad)


class HistoricalCSSInspectorTests(unittest.TestCase):
    def test_minipage_css_wrappers_not_native_inner_elements(self):
        spec = importlib.util.spec_from_file_location(
            "cfg_bake", runner.HERE / "lib/inspect-cfg-bake.py")
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        p = mod.Styles(False)
        p.feed('<div class="minipage" id="minipage0">'
               '<div class="minipage">First</div></div>'
               '<div class="minipage" id="minipage1">'
               '<div class="minipage">Second</div></div>')
        self.assertEqual(p.minipages, ["minipage0", "minipage1"])


    def test_pdf_accents_distinguish_composite_and_lost_accent(self):
        spec = importlib.util.spec_from_file_location(
            "cfg_bake", runner.HERE / "lib/inspect-cfg-bake.py")
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        self.assertIsNone(mod.check_pdf_accents("Café naïve Résumé"))
        diagnostic = mod.check_pdf_accents("Café na\u0131\u0308ve Résumé")
        self.assertIn("not Unicode-equivalent", diagnostic)
        for bad in ("Café naive Résumé", "Café na\u0131ve Résumé",
                    "Cafe naïve Résumé", "Café naïve Resume"):
            with self.subTest(bad=bad), self.assertRaises(AssertionError):
                mod.check_pdf_accents(bad)


    def test_card_metadata_rejects_wrong_title_abstract_and_body(self):
        spec = importlib.util.spec_from_file_location(
            "cfg_bake", runner.HERE / "lib/inspect-cfg-bake.py")
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        raw = """<a class="activity card" href="child/probe">
<h3>CFG bake abstract.</h3><h2>CFG bake title Café</h2>child/probe</a>
<a class="activity card" href="absent/probe"><h2>Absent abstract activity</h2></a>
<a class="activity card" href="empty/blank"><h2>Empty abstract activity</h2></a>"""
        mod.check_cards(raw)
        for bad in (
            raw.replace("Absent abstract activity", "Empty abstract activity"),
            raw.replace("<h2>Absent", "<h3>CFG bake abstract.</h3><h2>Absent"),
            raw.replace("<h2>Empty", "<h3></h3><h2>Empty"),
            raw.replace("child/probe", "absent/probe"),
            raw.replace("<h3>CFG bake abstract.</h3>", ""),
            raw + "<div>CFG bake abstract.</div>",
            raw + "<div>Absent abstract body marker.</div>",
        ):
            with self.subTest(bad=bad), self.assertRaises(AssertionError):
                mod.check_cards(bad)

    def test_outcomes_rejects_wrong_order_leak_and_fallback(self):
        spec = importlib.util.spec_from_file_location(
            "cfg_bake", runner.HERE / "lib/inspect-cfg-bake.py")
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        raw = """CFG bake abstract.
Primary outcome list begins.
Primary outcome alpha. Primary outcome beta.
Primary outcome list ends.
Absent abstract body marker.
Secondary outcome list begins.
Secondary outcome gamma. Secondary outcome delta.
Secondary outcome list ends.
Empty abstract body marker."""
        mod.check_collection_pdf(raw)
        for bad in (
            raw.replace("Primary outcome alpha. Primary outcome beta.",
                        "Primary outcome beta. Primary outcome alpha."),
            raw.replace("Secondary outcome gamma.", "Primary outcome alpha."),
            raw.replace("Secondary outcome gamma.", "Fallback decoy outcome."),
            raw.replace("Primary outcome list ends.", ""),
            raw.replace("CFG bake abstract.", "CFG bake abstract. CFG bake abstract."),
        ):
            with self.subTest(bad=bad), self.assertRaises(AssertionError):
                mod.check_collection_pdf(bad)
        page = mod.CollectionMarkup(
            '<div class="outcomeContent"><div><p>Primary outcome alpha.</p></div>'
            '<ul><li>Primary outcome beta.</li></ul></div>'
            '<div>Secondary outcome gamma.</div>')
        lists = page.region_text("outcomeContent")
        self.assertEqual(len(lists), 1)
        mod.check_outcome_list(lists[0], "Primary")



class HistoricalGraphicsInspectorTests(unittest.TestCase):
    def test_image_identity_order_and_missing_assets(self):
        spec = importlib.util.spec_from_file_location(
            "graphics", runner.HERE / "lib/inspect-graphics-assets.py")
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            mod.prepare(root)
            activity = root / "north/unit"
            picture = activity / "picture.svg"
            picture.write_text('<svg xmlns="http://www.w3.org/2000/svg"><path d="M0 0 L1 1"/></svg>')
            html = activity / "probe.html"
            raw = r"""<html><body><img src="local.png"><img src="../../xmPictures/shared.png">
\[\mathrm{GraphicsBeforeMarker}+x=17\]<img src="picture.svg">
\[\mathrm{GraphicsAfterMarker}+y=29\]Graphics tail marker.</body></html>"""
            html.write_text(raw)
            mod.inspect_html(root, "north")
            for bad in (
                raw.replace('src="local.png"', 'src="../../south/unit/local.png"'),
                raw.replace('src="local.png"', 'src="../../xmPictures/local.png"'),
                raw.replace('src="picture.svg"', 'src="missing.svg"'),
                raw.replace("GraphicsAfterMarker", "WrongMarker"),
                raw.replace(r"\mathrm{GraphicsBeforeMarker}+x=17", "missing"),
                raw.replace('<img src="picture.svg">', "") + '<img src="picture.svg">',
            ):
                with self.subTest(bad=bad), self.assertRaises(AssertionError):
                    html.write_text(bad)
                    mod.inspect_html(root, "north")
            html.write_text(raw)
            picture.write_text('<svg xmlns="http://www.w3.org/2000/svg"/>')
            with self.assertRaises(AssertionError):
                mod.inspect_html(root, "north")



class HistoricalAuthoringInspectorTests(unittest.TestCase):
    def setUp(self):
        spec = importlib.util.spec_from_file_location(
            "authoring", runner.HERE / "lib/inspect-authoring-semantics.py")
        self.mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(self.mod)

    def test_ordinary_pdf_link_targets(self):
        def obj(value):
            return {"value": value}
        objects = {
            "trailer": obj({"/Root": "1 0 R"}),
            "obj:1 0 R": obj({"/Pages": "2 0 R",
                "/Names": {"/Dests": {"/Kids": ["5 0 R"]}}}),
            "obj:2 0 R": obj({"/Type": "/Pages", "/Kids": ["3 0 R", "4 0 R"]}),
            "obj:3 0 R": obj({"/Type": "/Page", "/Annots": ["6 0 R", "7 0 R"]}),
            "obj:4 0 R": obj({"/Type": "/Page"}),
            "obj:5 0 R": obj({"/Names": ["u:historical-link-target", ["4 0 R", "/Fit"]]}),
            "obj:6 0 R": obj({"/Subtype": "/Link", "/A": {
                "/S": "/GoTo", "/D": "u:historical-link-target"}}),
            "obj:7 0 R": obj({"/Subtype": "/Link", "/A": {
                "/S": "/URI", "/URI": "u:https://example.invalid/h30"}}),
        }
        data = {"qpdf": [{"jsonversion": 2}, objects]}
        self.assertEqual(self.mod.check_links(data), 2)
        objects["obj:6 0 R"]["value"]["/A"]["/D"] = "u:wrong"
        with self.assertRaises(AssertionError):
            self.mod.check_links(data)
        objects["obj:6 0 R"]["value"]["/A"]["/D"] = "u:historical-link-target"
        objects["obj:5 0 R"]["value"]["/Names"][1][0] = "3 0 R"
        with self.assertRaises(AssertionError):
            self.mod.check_links(data)
        objects["obj:5 0 R"]["value"]["/Names"][1][0] = "4 0 R"
        objects["obj:7 0 R"]["value"]["/A"]["/URI"] = "u:https://example.invalid/wrong"
        with self.assertRaises(AssertionError):
            self.mod.check_links(data)

    def test_nested_blocks_and_boundaries(self):
        raw = r"""<html><body>
<div class="theorem-like problem-environment example" id="problem1">
Example start marker.<div class="theorem-like problem-environment idea" id="problem2">
Nested idea marker.</div>Example end marker.</div>After example marker.
<div class="problem-environment problem" id="problem3">Outer problem start marker. \answer{317}
<div class="problem-environment question" id="problem4">Inner question marker. \answer{419}</div>
Outer problem end marker.</div>After problem marker.
Before proof marker.<div class="proof">Proof content marker.</div>After proof marker.
<pre>NativeVerbatimMarker &lt;tag&gt;&amp;</pre>After verbatim marker.
<div class="lstlisting">NativeListingMarker &lt;tag&gt;&amp;</div>After listing marker.
<div class="fancyvrb">FancyCodeMarker &lt;tag&gt;&amp;</div>After code marker.
<div class="free-response">Free response content marker.</div>After response marker.
Final authoring marker.</body></html>"""
        self.mod.check_nesting(self.mod.Page(raw))
        self.mod.check_boundaries(self.mod.Page(raw))
        for bad in (
            raw.replace('id="problem4"', 'id="problem3"'),
            raw.replace(r"\answer{419}", ""),
            raw.replace("Nested idea marker.</div>Example end marker.</div>",
                        "Nested idea marker.</div>Example end marker."),
            raw.replace("Example start marker.<div", "Example start marker.</div><div"),
        ):
            with self.subTest(bad=bad), self.assertRaises(AssertionError):
                self.mod.check_nesting(self.mod.Page(bad))
        for bad in (
            raw.replace("Proof content marker.</div>After proof marker.",
                        "Proof content marker.After proof marker.</div>"),
            raw.replace("NativeVerbatimMarker &lt;tag&gt;&amp;",
                        "NativeVerbatimMarker <tag>&"),
            raw.replace("<pre>", "<div>").replace("</pre>", "</div>"),
            raw.replace("After response marker.", ""),
        ):
            with self.subTest(bad=bad), self.assertRaises(AssertionError):
                self.mod.check_boundaries(self.mod.Page(bad))

    def test_answer_option_leak_is_a_failure(self):
        log = "H33-GIVEN-713\nH33-BLANK-829\nH33-BLANK-941\n"
        ids = "var historicalAnswer;\n"
        self.mod.check_answer_pdf(log, ids, "Visible answer 713")
        for bad in (
            (log.replace("BLANK-829", "GIVEN-829"), ids, "713"),
            (log, ids * 2, "713"),
            (log, ids, "713 829"),
        ):
            with self.subTest(bad=bad), self.assertRaises(AssertionError):
                self.mod.check_answer_pdf(*bad)
        html = r"""<body>\answer[given=true,id=historicalAnswer,tolerance=0.001,validator=historicalCheck]{713}
\answer{829}</body>"""
        self.mod.check_answer_html(self.mod.Page(html))
        with self.assertRaises(AssertionError):
            self.mod.check_answer_html(self.mod.Page(html.replace("tolerance=0.001", "tolerance=0.1")))
        with self.assertRaises(AssertionError):
            self.mod.check_answer_html(self.mod.Page(html.replace(r"\answer{829}", r"\answer[given=true]{829}")))


class ParallelTests(unittest.TestCase):
    def test_only_identical_control_pair_is_grouped(self):
        commands = [(name, [name]) for name in (
            "check-online-footnotes", "run-smoke", "check-html-review",
            "run-option-matrix")]
        grouped = batches(commands, True)
        self.assertEqual([[name for name, _ in g] for g in grouped], [
            ["run-option-matrix"], ["run-smoke"],
            ["check-html-review", "check-online-footnotes"]])
        self.assertEqual(len(batches(commands, False)), 4)
        with self.assertRaisesRegex(ValueError, "Unaudited"):
            batches([("unknown", [])], False)

    def test_parallel_results_retain_failures_and_run_pair_in_order(self):
        import threading
        lock = threading.Lock()
        seen = []
        def execute(name, command):
            with lock:
                seen.append(name)
            return {"test": name, "exit": int(name == "check-html-review")}
        commands = [(name, [name]) for name in (
            "check-html-review", "check-online-footnotes", "run-smoke")]
        results = run_batches(commands, True, 2, execute)
        self.assertCountEqual(seen, [name for name, _ in commands])
        self.assertLess(seen.index("check-html-review"),
                        seen.index("check-online-footnotes"))
        self.assertEqual([r["exit"] for r in results], [0, 1, 0])


class AccessibilityReportingTests(unittest.TestCase):
    def test_formula_and_pair_details(self):
        message = details({"formulas": [{"index": 2, "errors": ["missing root"]}]})
        self.assertIn("formula 2: missing root", message)
        pair = details({"left_status": "fail", "right_status": "fail",
                        "style_ignored_topology_equal": True,
                        "different_formula_indices": []})
        self.assertIn("left=fail, right=fail", pair)
        self.assertIn("style-ignored topology equal=True", pair)
        self.assertIn("paragraph hooks:", details({
            "paragraph_hook_imbalance": {"begin": 2, "end": 1, "difference": 1}}))


    def test_expected_defects_and_missing_reports_are_visible(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            target = root / "tagged-pdf"
            target.mkdir()
            (target / "semantics.json").write_text(json.dumps({"cases": {
                "control": {"status": "pass"},
                "diagnostic": {"status": "expected_defect", "checks": {
                    "headings": {"status": "expected_defect"}}},
                "other": {"status": "unsupported"}}}))
            lines = summarize(root, [
                {"test": "tagged-pdf-semantics", "exit": 0},
                {"test": "tagged-pdf-mathml", "exit": 2}])
            text = "\n".join(lines)
            self.assertIn("expected_defect=1", text)
            self.assertIn("diagnostic: expected_defect", text)
            self.assertIn("unsupported=1", text)
            self.assertIn("report unavailable", text)

    def test_html_reports_false_checks(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            target = root / "a11y-html-image-labels"
            target.mkdir()
            (target / "html-semantics.json").write_text(json.dumps({
                "direct": {"status": "fail", "checks": {
                    "modern_image_label": False, "unique_ids": True}},
                "baked": {"status": "pass"}}))
            text = "\n".join(summarize(root, [
                {"test": "a11y-html-image-labels-inspect", "exit": 1}]))
            self.assertIn("fail=1, pass=1", text)
            self.assertIn("checks: modern_image_label", text)
            self.assertNotIn("checks: unique_ids", text)


class SourceTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.repo = Path(self.tmp.name) / "repo"
        self.repo.mkdir()
        self.git("init", "-q", "-b", "development")
        self.git("config", "user.name", "Test")
        self.git("config", "user.email", "test@example.invalid")
        (self.repo / "ximera.cls").write_text("development version\n")
        self.git("add", "ximera.cls")
        self.git("commit", "-qm", "Initial")
        self.initial = self.git("rev-parse", "HEAD")
        self.git("checkout", "-qb", "feature")
        (self.repo / "ximera.cls").write_text("feature version\n")
        self.git("commit", "-qam", "Feature")
        (self.repo / "ximera.cls").write_text("uncommitted version\n")
        self.out = Path(self.tmp.name) / "evidence"
        self.out.mkdir()

    def git(self, *args):
        return subprocess.check_output(["git", "-C", str(self.repo), *args],
                                       text=True, stderr=subprocess.PIPE).strip()

    def test_local_branch_snapshot_does_not_change_dirty_checkout(self):
        with source_checkout(self.repo, "development", False, self.out) as (source, ref):
            self.assertEqual(ref, "refs/heads/development")
            self.assertEqual((source / "ximera.cls").read_text(), "development version\n")
            self.assertEqual(self.git("branch", "--show-current"), "feature")
            self.assertEqual((self.repo / "ximera.cls").read_text(), "uncommitted version\n")
        self.assertFalse(source.exists())
        self.assertEqual(self.git("branch", "--show-current"), "feature")

    def test_remote_fallback_and_unknown(self):
        self.git("update-ref", "refs/remotes/origin/other", self.initial)
        self.assertEqual(resolve_branch(self.repo, "other"),
                         ("refs/remotes/origin/other", self.initial))
        self.assertEqual(resolve_branch(self.repo, "origin/other"),
                         ("refs/remotes/origin/other", self.initial))
        with self.assertRaisesRegex(ValueError, "not found"):
            resolve_branch(self.repo, "not-a-branch")

    def test_working_tree_opt_in(self):
        with source_checkout(self.repo, "development", True, self.out) as (source, ref):
            self.assertEqual(source, self.repo)
            self.assertEqual(ref, "working-tree")
            self.assertEqual((source / "ximera.cls").read_text(), "uncommitted version\n")



class HistoricalLuaxakePlanningTests(unittest.TestCase):
    def test_plan_and_involved_manifest(self):
        spec = importlib.util.spec_from_file_location(
            "planning", runner.HERE / "lib/check-luaxake-planning.py")
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        raw = """\x1b[34m[DEBUG  ] \x1b[0mfiles: parent.tex has documentclass xourse
[DEBUG  ] files: parent.tex has title Parent
[STATUS ] main : 2 files need compiling
[INFO   ] main :   1 child/first.tex
[INFO   ] main :   2 parent.tex
[INFO   ] main : Got 3 tex files:
parent.tex
child/first.tex
fragment.tex
"""
        plan, involved, classes, titled = mod.parse_info(raw)
        self.assertEqual(involved, {"parent.tex", "child/first.tex", "fragment.tex"})
        self.assertEqual(classes, {"parent.tex": "xourse"})
        self.assertEqual(titled, {"parent.tex"})
        mod.check_plan(plan, {"parent.tex", "child/first.tex"},
                       (("child/first.tex", "parent.tex"),))
        with self.assertRaises(AssertionError):
            mod.check_plan(plan[::-1], set(plan), (("child/first.tex", "parent.tex"),))
        with self.assertRaises(AssertionError):
            mod.check_plan(plan, {"parent.tex"})
        for bad in (
                raw.replace("2 files need compiling", "3 files need compiling"),
                raw.replace("Got 3 tex files", "Got 4 tex files"),
                raw.replace("   2 parent.tex", "   2 child/first.tex"),
                raw.replace("child/first.tex\nfragment.tex", "other.tex\nfragment.tex")):
            with self.subTest(bad=bad), self.assertRaises(AssertionError):
                mod.parse_info(bad)
        for header, expected in (
                ("[STATUS ] main : 1 file needs compiling: parent.tex", ["parent.tex"]),
                ("[INFO   ] main : No files need compiling", [])):
            actual, _, _, _ = mod.parse_info(header + "\n[INFO   ] main : Got 1 tex files:\nparent.tex\n")
            self.assertEqual(actual, expected)



class HistoricalLuaxakeSchedulingTests(unittest.TestCase):
    def test_worker_intervals_and_dependency_order(self):
        spec = importlib.util.spec_from_file_location(
            "scheduling", runner.HERE / "lib/check-luaxake-scheduling.py")
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)

        def event(job, attempt, kind, when, status=None):
            return {"job": job, "attempt": attempt, "event": kind,
                    "time_ns": when, "status": status}

        records = [
            event("retry", 1, "start", 1), event("other", 1, "start", 2),
            event("retry", 1, "end", 3, 0), event("retry", 2, "start", 4),
            event("other", 1, "end", 5, 0), event("retry", 2, "end", 6, 0),
            event("dependent", 1, "start", 7), event("dependent", 1, "end", 8, 0)]
        expected = {("retry", 1): 0, ("retry", 2): 0, ("other", 1): 0,
                    ("dependent", 1): 0}
        deps = [(("retry", 1), ("retry", 2)), (("retry", 2), ("dependent", 1))]
        self.assertEqual(mod.check_events(records, expected, 2, 2, deps), 2)
        for bad in (
                records[:-1], records + [event("unexpected", 1, "start", 9)],
                records[:3] + [dict(records[3], time_ns=0)] + records[4:],
                records[:5] + [dict(records[5], status=7)] + records[6:],
                records[:6] + [dict(records[6], time_ns=5)] + records[7:],
        ):
            with self.subTest(bad=bad), self.assertRaises(AssertionError):
                mod.check_events(bad, expected, 2, 2, deps)
        # Dependency can start too early even within permitted concurrency.
        early = [dict(ev, time_ns=ev["time_ns"] * 10) for ev in records]
        early[6]["time_ns"] = 55
        with self.assertRaises(AssertionError):
            mod.check_events(early, expected, 2, 2, deps)
        with self.assertRaises(AssertionError):
            mod.check_events(records, expected, 1, 1, deps)



class HistoricalLuaxakeTargetTests(unittest.TestCase):
    def test_target_manifest_and_content(self):
        spec = importlib.util.spec_from_file_location(
            "targets", runner.HERE / "lib/check-luaxake-targets.py")
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        with tempfile.TemporaryDirectory() as tmp:
            folder = Path(tmp)
            for name in mod.TARGET_FILES["pdf"]:
                p = folder / name
                p.parent.mkdir(parents=True, exist_ok=True)
                p.write_bytes(b"synthetic PDF")
            mod.verify_artifacts(folder, {"pdf"})
            (folder / "probe.handout.pdf").write_bytes(b"unexpected handout")
            with self.assertRaises(AssertionError):
                mod.verify_artifacts(folder, {"pdf"})
            (folder / "probe.handout.pdf").unlink()
            (folder / mod.TARGET_FILES["pdf"][1]).write_bytes(b"corrupted download")
            with self.assertRaises(AssertionError):
                mod.verify_artifacts(folder, {"pdf"})
            marker = mod.ORIGINAL + ". Target response marker. "
            mod.verify_pdf_text(marker + mod.ANSWER, mod.ORIGINAL, True)
            mod.verify_pdf_text(marker, mod.ORIGINAL, False)
            for text, visible in ((marker, True), (marker + mod.ANSWER, False),
                                  ("Target response marker.", False)):
                with self.assertRaises(AssertionError):
                    mod.verify_pdf_text(text, mod.ORIGINAL, visible)
            html = folder / "test.html"
            good = '<html><head></head><body><p>' + marker + r'$x=\answer{76431}$</p></body></html>'
            html.write_text(good)
            mod.verify_html(html, (mod.ORIGINAL,), answer=True)
            for bad in (good.replace(mod.ORIGINAL, "LostMarker"),
                        good.replace(r"\answer{76431}", "76431"),
                        good.replace("<body>", "<head>").replace("</body>", "</head>")):
                html.write_text(bad)
                with self.assertRaises(AssertionError):
                    mod.verify_html(html, (mod.ORIGINAL,), answer=True)
            svg = folder / "test.svg"
            svg.write_text('<svg xmlns="http://www.w3.org/2000/svg"><path d="M0 0 L1 1"/></svg>')
            mod.verify_svg(svg)
            svg.write_text('<svg xmlns="http://www.w3.org/2000/svg"/>')
            with self.assertRaises(AssertionError):
                mod.verify_svg(svg)



class HistoricalAccessibilityMarkupTests(unittest.TestCase):
    def test_localized_hints_native_lists_and_bibliography(self):
        spec = importlib.util.spec_from_file_location(
            "historical_html", runner.A11Y / "check-html-semantics.py")
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        hidden = 'position:absolute;width:1px;height:1px;overflow:hidden;clip-path:inset(1px)'
        raw = f"""<html><body>
<div class="accordion"><h3 class="xmhint"><span style="{hidden}">Hint</span></h3>
<div class="accordion-item xmhint-content" id="accordion-item1">EnglishHintBodyMarker.</div></div>
<div class="accordion"><h3 class="xmhint"><span style="{hidden}">Indice</span></h3>
<div class="accordion-item xmhint-content" id="accordion-item2">FrenchHintBodyMarker.</div></div>
<ol><li>OuterListAlphaMarker.<ol><li>NestedOrderedOneMarker.</li><li>NestedOrderedTwoMarker.</li></ol></li>
<li>OuterListBetaMarker.<ul><li>NestedBulletOneMarker.</li><li>NestedBulletTwoMarker.</li></ul></li></ol>
<ul><li>OrdinaryBulletAlphaMarker.</li><li>OrdinaryBulletBetaMarker.</li></ul>
<section role="doc-bibliography" class="thebibliography"><dl>
<dt>[AlphaLabelMarker]</dt><dd>AlphaBibliographyEntryMarker.</dd>
<dt>[BetaLabelMarker]</dt><dd>BetaBibliographyEntryMarker.</dd></dl></section>
</body></html>"""

        def checks(raw):
            from collections import Counter
            t = mod.Tree()
            t.feed(raw)
            t.close()
            ids = Counter(n.attrs["id"] for n in t.nodes if n.attrs.get("id"))
            return mod.assess_historical_markup(t, ids)["checks"]

        self.assertTrue(all(checks(raw).values()), checks(raw))
        variants = [
            (raw.replace(">Indice<", ">Hint<"), "historical_h53_localized_hint_pairs"),
            (raw.replace("accordion-item2", "accordion-item1"), "historical_h53_localized_hint_pairs"),
            (raw.replace(hidden, "display:none"), "historical_h53_localized_hint_pairs"),
            (raw.replace("FrenchHintBodyMarker.", "EnglishHintBodyMarker."), "historical_h53_localized_hint_pairs"),
            (raw.replace("OuterListAlphaMarker.<ol>", "OuterListAlphaMarker.</li><ol>"),
             "historical_h54_nested_ordered_items"),
            (raw.replace("<li>NestedBulletTwoMarker.</li>", "NestedBulletTwoMarker."),
             "historical_h54_nested_unordered_items"),
            (raw.replace("<li>OrdinaryBulletBetaMarker.</li>", "OrdinaryBulletBetaMarker."),
             "historical_h54_ordinary_unordered_items"),
            (raw.replace("role=\"doc-bibliography\"", "role=\"region\""),
             "historical_h54_bibliography_pairs"),
            (raw.replace("AlphaBibliographyEntryMarker.", "BetaBibliographyEntryMarker."),
             "historical_h54_bibliography_pairs"),
        ]
        for bad, check in variants:
            with self.subTest(check=check, bad=bad):
                self.assertFalse(checks(bad)[check])


if __name__ == "__main__":
    unittest.main()
