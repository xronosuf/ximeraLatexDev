#!/usr/bin/env python3
"""Self-tests of validator report parsing and comparison, without external tools."""
import importlib.util
import json
from pathlib import Path
import tempfile

HERE = Path(__file__).resolve().parent


def load(filename, name):
    spec = importlib.util.spec_from_file_location(name, HERE / filename)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


runner = load("run-pdf.py", "a11y_pdf_runner")
compare = load("compare-pdf.py", "a11y_pdf_compare")

EXAMPLE = """<?xml version="1.0"?>
<report><jobs><job>
<validationReport profileName="PDF/UA-2 validation profile" isCompliant="false">
<details passedRules="10" failedRules="1" passedChecks="20" failedChecks="2">
<rule specification="ISO 14289-2" clause="8.2" testNumber="3"
      object="PDStructTreeRoot" status="failed" failedChecks="2">
<description>Example missing association</description>
<check status="failed"><context>root/document[0]/StructTreeRoot[0](8 0 obj)</context></check>
</rule>
</details></validationReport></job></jobs></report>
"""
PASS = """<?xml version="1.0"?>
<report><jobs><job>
<validationReport profileName="PDF/UA-2 validation profile" isCompliant="true">
<details passedRules="11" failedRules="0" passedChecks="22" failedChecks="0"/>
</validationReport></job></jobs></report>
"""


def summary(validation):
    return {
        "commit": "dummy",
        "fixtures_revision": "same",
        "tool_versions": {"lualatex": "same", "verapdf": "same"},
        "cases": {"probe": {
            "status": "pass" if validation["is_compliant"] else "nonconformant",
            "source_sha256": "fixture",
            "styled": False,
            "validation": validation,
        }},
    }


def main():
    with tempfile.TemporaryDirectory(prefix="a11y-parser-selftest-") as directory:
        file = Path(directory) / "test.xml"
        file.write_text(EXAMPLE)
        failed = runner.parse_verapdf(file)
        assert failed["failed_rules"] == 1 and failed["failed_checks"] == 2
        assert failed["rules"][0]["failed_checks"] == 2
        assert "ISO 14289-2:8.2:3:PDStructTreeRoot" == failed["rules"][0]["id"]
        assert failed["rules"][0]["contexts"][0].startswith("root/document")
        file.write_text(PASS)
        valid = runner.parse_verapdf(file)
        assert valid["is_compliant"] and valid["rules"] == []
        diff = compare.compare(summary(failed), summary(valid))
        assert len(diff["cases"]["probe"]["resolved_failures"]) == 1
        assert not diff["cases"]["probe"]["introduced_failures"]
        reverse = compare.compare(summary(valid), summary(failed))
        assert len(reverse["cases"]["probe"]["introduced_failures"]) == 1
        same = compare.compare(summary(failed), summary(failed))
        assert len(same["cases"]["probe"]["inherited_failures"]) == 1
        mismatch = summary(valid)
        mismatch["tool_versions"] = {"lualatex": "different"}
        assert compare.compare(summary(failed), mismatch)["cases"]["probe"]["status"] == "incomparable"
        print("PASS: parsed compliant/noncompliant XML; compared inherited, introduced, resolved and noncomparable results")


if __name__ == "__main__":
    main()
