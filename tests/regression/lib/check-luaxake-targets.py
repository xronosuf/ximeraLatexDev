#!/usr/bin/env python3
"""Check actual PDF/handout/HTML results from the unmodified LuaXake CLI."""
import argparse
from html.parser import HTMLParser
from pathlib import Path
import re
import shutil
import subprocess
import time
import xml.etree.ElementTree as ET

ORIGINAL = "OriginalTargetBodyMarker"
UPDATED = "UpdatedTargetBodyMarker"
ANSWER = "76431"
TARGET_FILES = {
    "pdf": ("probe.pdf", "ximera-downloads/with-answers/probe.pdf"),
    "handout.pdf": ("probe.handout.pdf", "ximera-downloads/handouts/probe.pdf"),
    "html": ("probe.html", "probe.online.html"),
}


class BodyText(HTMLParser):
    def __init__(self, raw):
        super().__init__(convert_charrefs=True)
        self.parts = []
        self.in_body = False
        self.feed(raw)
        self.close()

    def handle_starttag(self, tag, attrs):
        if tag == "body":
            self.in_body = True

    def handle_endtag(self, tag):
        if tag == "body":
            self.in_body = False

    def handle_data(self, data):
        if self.in_body:
            self.parts.append(data)

    def text(self):
        return "".join("".join(self.parts).split())


def verify_html(path, markers, answer=False):
    assert path.is_file() and path.stat().st_size, ("missing HTML", str(path))
    body = BodyText(path.read_text(encoding="utf-8")).text()
    for marker in markers:
        assert "".join(marker.split()) in body, ("missing HTML body marker", marker, path)
    if answer:
        assert re.search(r"\\answer(?:\[\])?\{" + ANSWER + r"\}", body), ("missing interactive answer", body)


def verify_pdf_text(text, marker, show_answer):
    text = "".join(text.split())
    assert marker in text and "Targetresponsemarker." in text, ("PDF content missing", text)
    assert (ANSWER in text) == show_answer, ("answer visibility", show_answer, text)


def pdf_text(path):
    assert path.is_file() and path.stat().st_size > 0, ("missing PDF", path)
    with path.open("rb") as f:
        assert f.read(5) == b"%PDF-", ("not a PDF", path)
    return subprocess.check_output(["pdftotext", str(path), "-"], text=True, encoding="utf-8")


def verify_artifacts(folder, targets):
    for target, files in TARGET_FILES.items():
        for name in files:
            p = folder / name
            if target in targets:
                assert p.is_file() and p.stat().st_size > 0, ("missing target artifact", target, name)
            else:
                assert not p.exists(), ("unexpected unrequested target artifact", target, name)
    if "pdf" in targets:
        assert (folder / TARGET_FILES["pdf"][0]).read_bytes() == (folder / TARGET_FILES["pdf"][1]).read_bytes()
    if "handout.pdf" in targets:
        assert (folder / TARGET_FILES["handout.pdf"][0]).read_bytes() == (folder / TARGET_FILES["handout.pdf"][1]).read_bytes()


def verify_svg(path):
    assert path.is_file() and path.stat().st_size > 0, ("missing SVG", path)
    root = ET.parse(path).getroot()
    assert root.tag == "{http://www.w3.org/2000/svg}svg", root.tag
    shapes = {"path", "rect", "use", "image", "line", "polygon", "polyline", "circle", "ellipse"}
    assert any(el.tag.rsplit("}", 1)[-1] in shapes for el in root.iter()), ("empty SVG drawing", path)


def snapshot(folder, targets):
    return {name: ((folder / name).stat().st_mtime_ns, (folder / name).read_bytes())
            for target in targets for name in TARGET_FILES[target]}


def inspect(source, output, case="targets"):
    fixture = Path(__file__).resolve().parents[1] / "historical-fixtures/luaxake-target.tex"
    errors = []

    def run(label, check):
        try:
            detail = check()
            print("PASS:", label, detail or "", flush=True)
        except (AssertionError, OSError, ValueError, ET.ParseError,
                subprocess.CalledProcessError, subprocess.TimeoutExpired) as exc:
            errors.append(label)
            print("FAIL:", label, exc, flush=True)

    def bake(folder, label, sequence, file):
        cmd = ["texlua", str(source / "luaxake/luaxake"), "bake",
               "--compile", sequence, "--noclean", "-j", "1", "--configfile",
               str(source / "ximera.cfg"), file]
        proc = subprocess.run(cmd, cwd=folder, capture_output=True, text=True,
                              encoding="utf-8", timeout=180)
        log = proc.stdout + "\n" + proc.stderr
        (folder / (label + ".log")).write_text(log, encoding="utf-8")
        log = re.sub(r"\x1b\[[0-9;]*m", "", log)
        assert proc.returncode == 0, (label, proc.returncode, log[-3500:])
        return log

    def variant(sequence):
        targets = set(sequence.split(","))
        folder = output / sequence.replace(",", "-")
        folder.mkdir()
        shutil.copyfile(fixture, folder / "probe.tex")
        (folder / "target-body.tex").write_text(ORIGINAL + ".\n")
        bake(folder, "compile", sequence, "probe.tex")
        verify_artifacts(folder, targets)
        if "pdf" in targets:
            verify_pdf_text(pdf_text(folder / "probe.pdf"), ORIGINAL, True)
        if "handout.pdf" in targets:
            verify_pdf_text(pdf_text(folder / "probe.handout.pdf"), ORIGINAL, False)
        if "html" in targets:
            verify_html(folder / "probe.html", (ORIGINAL, "Target response marker."), answer=True)
        return folder

    def incremental_pdf():
        folder = output / "pdf"
        assert folder.is_dir(), "PDF target fixture unavailable"
        prior = snapshot(folder, {"pdf"})
        log = bake(folder, "cache-noop", "pdf", "probe.tex")
        assert "No files need compiling" in log and snapshot(folder, {"pdf"}) == prior, "fresh artifact was rebuilt"
        # File timestamps can have integer-second resolution in LuaFileSystem.
        # Wait for the source modification time to be strictly greater.
        last = int((folder / "probe.pdf").stat().st_mtime)
        deadline = time.monotonic() + 5
        while int(time.time()) <= last:
            assert time.monotonic() < deadline, "clock did not advance beyond prior PDF timestamp"
            time.sleep(0.1)
        (folder / "target-body.tex").write_text(UPDATED + ".\n")
        log = bake(folder, "cache-recompile", "pdf", "probe.tex")
        assert "1 file needs compiling: probe.tex" in log, log[-1800:]
        verify_artifacts(folder, {"pdf"})
        text = pdf_text(folder / "probe.pdf")
        verify_pdf_text(text, UPDATED, True)
        assert ORIGINAL not in "".join(text.split()), "stale PDF retained old input"
        assert snapshot(folder, {"pdf"}) != prior, "no artifact replacement"
        return "fresh bake unchanged; changed input regenerated actual PDF and download"

    def article_companion():
        assert shutil.which("pdf2svg"), "H46 requires pdf2svg (companion PDF-to-SVG converter)"
        folder = output / "article-companion"
        folder.mkdir()
        (folder / "sheet.tex").write_text(r"""\documentclass{article}
\title{Generic compiler route}
\providecommand{\dependsonpdf}[1]{}
\dependsonpdf{sheet_pdf}
\begin{document}
\maketitle
GenericArticleBodyMarker.
\end{document}
""")
        (folder / "sheet_pdf.tex").write_text(r"""\documentclass{article}
\pagestyle{empty}
\begin{document}
CompanionPDFMarker. \rule{2cm}{1cm}
\end{document}
""")
        # Request only the article; LuaXake's explicit companion dependency must
        # discover and build sheet_pdf.tex rather than relying on folder scan.
        log = bake(folder, "compile", "pdf,html", "sheet.tex")
        assert re.search(r"Compiling a non-ximera article file sheet\.tex with 'xhtml'", log), "generic article route not selected"
        assert "Skipping html compilation of pdf-only file sheet_pdf.tex" in log, "PDF-only route not selected"
        assert "GenericArticleBodyMarker" in "".join(pdf_text(folder / "sheet.pdf").split())
        verify_html(folder / "sheet.html", ("GenericArticleBodyMarker",))
        assert "CompanionPDFMarker" in "".join(pdf_text(folder / "sheet_pdf.pdf").split())
        verify_svg(folder / "sheet_pdf.svg")
        stub = folder / "sheet_pdf.html"
        assert not stub.exists() or stub.stat().st_size == 0, ("PDF-only generated real HTML", stub)
        assert not (folder / "sheet_pdf.online.html").exists(), "PDF-only invoked HTML compiler"
        return "generic article HTML, discovered PDF companion, nonempty SVG and no real companion HTML"

    if case in ("targets", "all"):
        for sequence in ("pdf", "handout.pdf", "html", "pdf,handout.pdf,html"):
            run("H64 actual targets " + sequence, lambda sequence=sequence: str(variant(sequence)))
        run("H43 actual incremental PDF regeneration", incremental_pdf)
    if case in ("companion", "all"):
        run("H46 article and PDF-only companion routes", article_companion)
    if errors:
        raise SystemExit("Failed historical assertions: " + ", ".join(errors))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--case", choices=("targets", "companion", "all"), default="targets")
    args = parser.parse_args()
    inspect(args.source.resolve(), args.output.resolve(), args.case)
