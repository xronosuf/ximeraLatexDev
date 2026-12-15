#!/usr/bin/env python3
"""Inspect the local compiler contract, not a live grading or MathJax runtime."""
from html.parser import HTMLParser
from pathlib import Path
import argparse
import re
import shutil
import subprocess

class Page(HTMLParser):
    def __init__(self, raw):
        super().__init__(convert_charrefs=True)
        self.scripts = []
        self.current = None
        self.parts = []
        self.feedback_ids = []
        self.validator_attrs = []
        self.feed(raw)
        self.close()

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == "script":
            self.current = (attrs, [])
            self.scripts.append(self.current)
        if attrs.get("data-feedback") == "script":
            self.feedback_ids.append(attrs.get("id"))
        if attrs.get("data-validator"):
            self.validator_attrs.append(attrs["data-validator"])

    def handle_endtag(self, tag):
        if tag == "script":
            self.current = None

    def handle_data(self, data):
        if self.current is not None:
            self.current[1].append(data)
        else:
            self.parts.append(data)

def compact(s):
    return re.sub(r"\s+", "", s)

def require(condition, message):
    if not condition:
        raise AssertionError(message)

def check_exports(source, baked):
    # The writer may double argument hashes; the bake filter must restore
    # actual single parameter tokens. No broader newenvironment API assumed.
    expected = (
        r"\newcommand{\historicalLess}[2]{#1<#2}",
        r"\newcommand{\historicalGreater}[2]{#1>#2}",
        r"\newcommand{\historicalTwice}[1]{2#1}",
        r"\DeclareMathOperator{\historicalRank}{rank}",
        r"\newenvironment{prompt}{}{}",
    )
    source = compact(source.replace("##", "#"))
    baked = compact(baked)
    for definition in expected:
        require(definition in source, "H01/H02/H03: missing sidecar definition " + definition)
        require(definition in baked, "H01/H02/H03: missing or altered baked definition " + definition)
    require(r"\historicalLabelOnly" in source, "H02: missing negative-control source definition")
    require(r"\historicalLabelOnly" not in baked, "H02: unsupported label macro exported")

def check_page(raw, *, node=False):
    page = Page(raw)
    math_scripts = ["".join(parts) for attrs, parts in page.scripts
                    if attrs.get("type", "").startswith("math/tex")]
    js_scripts = ["".join(parts) for attrs, parts in page.scripts
                  if attrs.get("type", "text/javascript") in ("text/javascript", "application/javascript")]
    data = compact("".join(page.parts) + "\n".join(math_scripts))
    for marker in ("HistoricalMathBeforeMarker", "AlignFirstMarker", "AlignSecondMarker",
                   "HistoricalAlignmentAfterMarker", "HistoricalValidatorPromptMarker",
                   "HistoricalFeedbackMarker", "HistoricalMathAfterMarker"):
        require(marker in data, "H05/H06: lost content " + marker)
    for command in ("historicalLess", "historicalGreater", "historicalRank", "historicalTwice"):
        require("\\" + command in data, "H01/H03: missing authored math use " + command)
    validators = [s for s in js_scripts if "function historicalValidator" in s]
    require(len(validators) == 1, "H04: expected one individual validator function")
    expected = '''function historicalValidator(student,instructor){const message="a'b";return message.length<5&&student===instructor;}'''
    require(compact(expected) in compact(validators[0]), "H04: authored validator script altered")
    require("historicalValidator" in page.validator_attrs or
            re.search(r"\\answer\[[^\]]*validator=historicalValidator[^\]]*\]\{7\}", data),
            "H04: answer lost individual validator reference")
    require(len(page.feedback_ids) == 1 and page.feedback_ids[0],
            "H06: missing script feedback element")
    feedback_id = page.feedback_ids[0]
    feedback = [s for s in js_scripts if re.search(
        r"function\s+" + re.escape(feedback_id) + r"\s*\(", s)]
    require(len(feedback) == 1 and "return3<4;" in compact(feedback[0]),
            "H06: missing or altered comparison condition")
    if node and shutil.which("node"):
        for script in validators + feedback:
            subprocess.run(["node", "--check"], input=script, text=True, check=True)
    return "\n".join(math_scripts)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("direct", type=Path)
    parser.add_argument("baked", type=Path)
    args = parser.parse_args()
    check_page((args.direct / "math-html.html").read_text(encoding="utf-8"), node=True)
    print("PASS: direct math/HTML content, validator and feedback")
    baked_math = check_page((args.baked / "math-html.html").read_text(encoding="utf-8"), node=True)
    check_exports((args.direct / "math-html.xmjax").read_text(encoding="utf-8"), baked_math)
    print("PASS: baked math/HTML content, validator, feedback and preamble export")

if __name__ == "__main__":
    main()
