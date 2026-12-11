#!/usr/bin/env python3
"""Reproducible tagged-PDF probes; zero dependencies outside stdlib + CLI tools."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[2]
FIXTURES = Path(__file__).resolve().parent / "pdf-fixtures"
CASES = (
    ("article-control", "article-control.tex", False),
    ("article-amsthm", "article-amsthm.tex", False),
    ("ximera-core", "ximera-core.tex", False),
    ("ximera-theorem", "ximera-theorem.tex", False),
    ("ximera-theorem-styled", "ximera-theorem.tex", True),
)


def invoke(args, cwd=None, env=None, timeout=150):
    try:
        result = subprocess.run(args, cwd=cwd, env=env, text=True,
                                stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                                timeout=timeout, check=False)
        return result.returncode, result.stdout, result.stderr
    except (OSError, subprocess.TimeoutExpired) as exc:
        return 127, "", str(exc)


def localname(tag):
    return tag.rsplit("}", 1)[-1]


def parse_verapdf(path):
    """Parse standard veraPDF XML, preserving rule IDs, counts and contexts."""
    root = ET.parse(path).getroot()
    reports = [e for e in root.iter() if localname(e.tag) == "validationReport"]
    if len(reports) != 1:
        raise ValueError("Expected exactly one validationReport; found %s" % len(reports))
    report = reports[0]
    if report.get("isCompliant") not in ("true", "false"):
        raise ValueError("Missing isCompliant in validationReport")
    if "PDF/UA-2" not in report.get("profileName", ""):
        raise ValueError("Not a PDF/UA-2 report: %s" % report.get("profileName"))
    details = next((e for e in report if localname(e.tag) == "details"), None)
    if details is None:
        raise ValueError("Missing validation details")
    rules = []
    for rule in details:
        if localname(rule.tag) != "rule" or rule.get("status") != "failed":
            continue
        ident = {key: rule.get(key, "") for key in
                 ("specification", "clause", "testNumber", "object")}
        ident["id"] = ":".join(ident[k] for k in ("specification", "clause", "testNumber", "object"))
        ident["failed_checks"] = int(rule.get("failedChecks", "0"))
        ident["description"] = " ".join("".join(
            node.itertext()).split()) if (node := next(
            (x for x in rule if localname(x.tag) == "description"), None)) is not None else ""
        ident["contexts"] = [" ".join("".join(x.itertext()).split()) for x in rule.iter()
                             if localname(x.tag) == "context"]
        rules.append(ident)
    return {
        "is_compliant": report.get("isCompliant") == "true",
        "profile": report.get("profileName"),
        "passed_rules": int(details.get("passedRules", "0")),
        "failed_rules": int(details.get("failedRules", "0")),
        "passed_checks": int(details.get("passedChecks", "0")),
        "failed_checks": int(details.get("failedChecks", "0")),
        "rules": rules,
    }


def tool_version(command):
    if not shutil.which(command[0]):
        return None
    rc, out, err = invoke(command, timeout=25)
    return {"exit_code": rc, "output": (out + err)[:1200].strip()}


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--checkout", type=Path, default=ROOT,
                    help="Ximera source checkout, possibly historical")
    ap.add_argument("--output", type=Path, required=True,
                    help="New or empty directory; logs and PDFs are retained")
    ap.add_argument("--compile-only", action="store_true",
                    help="Do not validate; never reports a PASS")
    ap.add_argument("--case", choices=[x[0] for x in CASES], action="append",
                    help="Selected cases (default all)")
    args = ap.parse_args()
    checkout = args.checkout.resolve()
    output = args.output.resolve()
    if not checkout.is_dir():
        ap.error("Checkout does not exist: %s" % checkout)
    if output.exists() and any(output.iterdir()):
        ap.error("Output directory must be empty: %s" % output)
    output.mkdir(parents=True, exist_ok=True)
    git_rc, sha, git_err = invoke(["git", "-C", str(checkout), "rev-parse", "HEAD"])
    repo_files = ["ximera.cls"]
    missing = [x for x in repo_files if not (checkout / x).is_file()]
    engine = shutil.which("lualatex")
    validator = shutil.which("verapdf")
    versions = {"lualatex": tool_version(["lualatex", "--version"]),
                "verapdf": tool_version(["verapdf", "--version"])}
    if validator:
        versions["verapdf_profiles"] = tool_version(["verapdf", "-l"])
    summary = {
        "schema": 1, "checkout": str(checkout),
        "commit": sha.strip() if git_rc == 0 else None,
        "git_error": git_err.strip() if git_rc else None,
        "tool_versions": versions,
        "fixtures_revision": hashlib.sha256(b"".join(
            (FIXTURES / name).read_bytes() for name in sorted(
                x.name for x in FIXTURES.iterdir() if x.is_file()))).hexdigest(),
        "compile_only": args.compile_only,
        "cases": {},
    }
    selected = [c for c in CASES if args.case is None or c[0] in args.case]
    for case_id, fixture, styled in selected:
        work = output / case_id
        work.mkdir()
        source = FIXTURES / fixture
        shutil.copyfile(source, work / "probe.tex")
        if styled:
            shutil.copyfile(FIXTURES / "xmPrintstyle-accessibility.sty",
                            work / "xmPrintstyle.sty")
        info = {"fixture": fixture, "styled": styled,
                "source_sha256": hashlib.sha256(source.read_bytes()).hexdigest(),
                "status": None, "compilation": [], "validation": None}
        summary["cases"][case_id] = info
        if not engine:
            info["status"] = "dependency_missing"
            info["error"] = "lualatex missing"
            continue
        if not case_id.startswith("article-") and missing:
            info["status"] = "dependency_missing"
            info["error"] = "Ximera class files missing: %s" % missing
            continue
        env = dict(os.environ)
        # Use the selected checkout, not the tester's checkout or a TeX installation.
        # TeX's final empty path component retains normal system package lookup.
        env["TEXINPUTS"] = (str(checkout) + ":" +
            str(checkout / "src" / "localization") + "//:" +
            env.get("TEXINPUTS", ""))
        env["TEXMFOUTPUT"] = str(work)
        cmd = ["lualatex", "-recorder", "-interaction=nonstopmode",
               "-halt-on-error", "-file-line-error", "probe.tex"]
        info["command"] = cmd
        for pass_num in (1, 2):
            rc, out, err = invoke(cmd, cwd=work, env=env)
            (work / ("latex-%s.stdout.log" % pass_num)).write_text(out)
            (work / ("latex-%s.stderr.log" % pass_num)).write_text(err)
            info["compilation"].append(rc)
            if rc != 0:
                info["status"] = "compile_error"
                info["error"] = "LuaLaTeX pass %s returned %s" % (pass_num, rc)
                break
        if info["status"]:
            continue
        pdf = work / "probe.pdf"
        if not pdf.is_file() or pdf.stat().st_size == 0:
            info["status"] = "compile_error"
            info["error"] = "No nonempty PDF generated"
            continue
        info["pdf_sha256"] = hashlib.sha256(pdf.read_bytes()).hexdigest()
        if case_id != "article-control":
            recorder = (work / "probe.fls").read_text(errors="replace") if (work / "probe.fls").exists() else ""
            for cls in repo_files:
                if str(checkout / cls) not in recorder:
                    info["status"] = "dependency_mismatch"
                    info["error"] = "Recorder did not resolve local " + cls
                    break
            if info["status"]:
                continue
        if args.compile_only:
            info["status"] = "not_validated"
            continue
        if not validator:
            info["status"] = "dependency_missing"
            info["error"] = "veraPDF CLI missing; PDF compiled but not validated"
            continue
        if "ua2" not in (versions["verapdf_profiles"] or {}).get("output", "").lower():
            info["status"] = "dependency_missing"
            info["error"] = "veraPDF does not advertise ua2 profile"
            continue
        validation_cmd = ["verapdf", "-f", "ua2", "probe.pdf"]
        rc, out, err = invoke(validation_cmd, cwd=work, timeout=240)
        (work / "verapdf.xml").write_text(out)
        (work / "verapdf.stderr.log").write_text(err)
        info["validation_command"] = validation_cmd
        info["validation_exit_code"] = rc
        try:
            info["validation"] = parse_verapdf(work / "verapdf.xml")
            info["status"] = "pass" if info["validation"]["is_compliant"] else "nonconformant"
            if rc not in (0, 1) or (rc == 0) != info["validation"]["is_compliant"]:
                info["status"] = "validator_error"
                info["error"] = "veraPDF exit status/report inconsistent"
        except (ET.ParseError, OSError, ValueError) as exc:
            info["status"] = "validator_error"
            info["error"] = str(exc)
    (output / "summary.json").write_text(json.dumps(summary, indent=2) + "\n")
    for name, data in summary["cases"].items():
        print("%-27s %s%s" % (name, data["status"],
                             ": " + data["error"] if data.get("error") else ""))
    print("Summary:", output / "summary.json")
    return 0 if selected and all(
        c["status"] == ("not_validated" if args.compile_only else "pass")
        for c in summary["cases"].values()) else 1


if __name__ == "__main__":
    sys.exit(main())
