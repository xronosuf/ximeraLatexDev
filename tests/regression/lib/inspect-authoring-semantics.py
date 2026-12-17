#!/usr/bin/env python3
"""Inspect ordinary PDF links and authored block/answer behavior, offline."""
from html.parser import HTMLParser
import importlib.util
import json
from pathlib import Path
import re
import subprocess
import sys
import argparse

TARGET = "historical-link-target"
URI = "https://example.invalid/h30"


def compact(s):
    return re.sub(r"\s+", "", s)


def pdf_objects(data):
    # Reuse the existing version-2 qpdf object resolver without requiring
    # an accessibility structure tree for an ordinary PDF.
    path = Path(__file__).resolve().parents[2] / "accessibility/check-pdf-mathml.py"
    spec = importlib.util.spec_from_file_location("historical_pdf_objects", path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod.PdfObjects(data)


def pdf_name(value):
    if isinstance(value, str):
        if value.startswith("u:"):
            return value[2:]
        if value.startswith("/"):
            return value[1:]
        if value.startswith("b:"):
            raw = bytes.fromhex(value[2:])
            return raw.decode("utf-16" if raw.startswith((b"\xfe\xff", b"\xff\xfe")) else "ascii")
    return None


def check_links(data):
    pdf = pdf_objects(data)
    catalog = pdf.dictionary(pdf.objects["trailer"]["value"]["/Root"])
    # No tagged structure ownership assumption belongs in this test.
    pages, destinations = [], {}

    def walk_pages(ref):
        page = pdf.dictionary(ref)
        if page.get("/Type") == "/Page":
            pages.append((ref, page))
        else:
            assert page.get("/Type") == "/Pages", page
            for child in pdf.resolve(page["/Kids"]):
                walk_pages(child)

    def walk_names(ref):
        names = pdf.dictionary(ref)
        pairs = pdf.resolve(names.get("/Names", []))
        assert len(pairs) % 2 == 0, pairs
        for key, value in zip(pairs[::2], pairs[1::2]):
            key = pdf_name(pdf.resolve(key))
            assert key and key not in destinations, key
            destinations[key] = value
        for kid in pdf.resolve(names.get("/Kids", [])):
            walk_names(kid)

    walk_pages(catalog["/Pages"])
    names = pdf.dictionary(catalog.get("/Names", {}))
    if "/Dests" in names:
        walk_names(names["/Dests"])
    for key, value in pdf.dictionary(catalog.get("/Dests", {})).items():
        destinations[key.lstrip("/")] = value

    dest = pdf.resolve(destinations.get(TARGET))
    if isinstance(dest, dict):
        dest = pdf.resolve(dest.get("/D"))
    page_refs = [ref for ref, _ in pages]
    assert isinstance(dest, list) and dest and dest[0] in page_refs, (TARGET, dest)
    target_page = dest[0]
    internal, external = [], []
    for page_ref, page in pages:
        for ref in pdf.resolve(page.get("/Annots", [])):
            annot = pdf.dictionary(ref)
            if annot.get("/Subtype") != "/Link":
                continue
            action = pdf.dictionary(annot.get("/A", {}))
            kind = action.get("/S", "/GoTo" if "/Dest" in annot else None)
            if kind == "/GoTo" and pdf_name(pdf.resolve(action.get("/D", annot.get("/Dest")))) == TARGET:
                internal.append(page_ref)
            elif kind == "/URI":
                external.append(pdf_name(pdf.resolve(action.get("/URI"))))
    assert internal and all(page != target_page for page in internal), (TARGET, internal, target_page)
    assert URI in external, external
    return page_refs.index(target_page) + 1


class Page(HTMLParser):
    """Track authored block ancestry; allow normal optional HTML paragraph ends."""
    def __init__(self, raw):
        super().__init__(convert_charrefs=True)
        self.parts = []
        self.nodes = []
        self.stack = []
        self.in_body = False
        self.feed(raw)
        self.close()

    def handle_starttag(self, tag, attrs):
        if tag == "body":
            self.in_body = True
        if not self.in_body or tag not in ("div", "pre", "code", "script"):
            return
        a = dict(attrs)
        classes = set(a.get("class", "").split())
        self.nodes.append({"tag": tag, "classes": classes, "attrs": a,
                           "parents": tuple(self.stack), "text": [], "closed": False})
        self.stack.append(len(self.nodes) - 1)

    def handle_endtag(self, tag):
        if tag == "body":
            self.in_body = False
        for i in range(len(self.stack) - 1, -1, -1):
            idx = self.stack[i]
            if self.nodes[idx]["tag"] == tag:
                self.nodes[idx]["closed"] = True
                del self.stack[i:]
                break

    def handle_data(self, data):
        if self.in_body:
            self.parts.append(data)
            for idx in self.stack:
                self.nodes[idx]["text"].append(data)

    def body(self):
        return compact("".join(self.parts))

    def text(self, idx):
        return compact("".join(self.nodes[idx]["text"]))

    def block(self, classes, marker):
        matches = [idx for idx, n in enumerate(self.nodes)
                   if n["tag"] == "div" and classes <= n["classes"] and compact(marker) in self.text(idx)]
        assert len(matches) == 1, (classes, marker, matches)
        assert self.nodes[matches[0]]["closed"], (classes, marker, "unclosed")
        return matches[0]


def ordered(text, markers):
    pos = -1
    for marker in markers:
        found = text.find(compact(marker), pos + 1)
        assert found > pos, ("missing/out-of-order", marker, text)
        pos = found


def check_nesting(page):
    example = page.block({"theorem-like", "problem-environment", "example"}, "Example start marker.")
    idea = page.block({"theorem-like", "problem-environment", "idea"}, "Nested idea marker.")
    assert example in page.nodes[idea]["parents"], "H37 idea lost example ancestry"
    ordered(page.text(example), ("Example start marker.", "Nested idea marker.", "Example end marker."))
    assert compact("After example marker.") not in page.text(example), "H37 example swallowed following text"
    outer = page.block({"problem-environment", "problem"}, "Outer problem start marker.")
    inner = page.block({"problem-environment", "question"}, "Inner question marker.")
    assert outer in page.nodes[inner]["parents"], "H37 question lost outer problem ancestry"
    ordered(page.text(outer), ("Outer problem start marker.", "Inner question marker.", "Outer problem end marker."))
    assert compact("After problem marker.") not in page.text(outer), "H37 problem swallowed following text"
    ids = [n["attrs"].get("id") for n in page.nodes if "problem-environment" in n["classes"]]
    assert all(ids) and len(ids) == len(set(ids)), ("H37 problem IDs", ids)
    assert r"\answer{317}" in page.text(outer) and r"\answer{419}" in page.text(inner), "H37 lost nested answerables"
    assert r"\answer{317}" not in page.text(inner), "H37 outer answer moved into inner question"


def code_container(node):
    # TeX4ht native adapters may use pre, verbatim/listings/fancyvrb
    # containers or the supported code representation rather than a
    # particular historical custom pre element.
    return (node["tag"] in ("pre", "code")
            or any(re.search(r"verbatim|lstlisting|fancyvrb|(^|[-_])code($|[-_])", cls, re.I)
                   for cls in node["classes"]))


def check_boundaries(page):
    proof = page.block({"proof"}, "Proof content marker.")
    response = page.block({"free-response"}, "Free response content marker.")
    for idx, after in ((proof, "After proof marker."), (response, "After response marker.")):
        assert compact(after) not in page.text(idx), ("H58 block swallowed following text", after)
    for literal, after in (("NativeVerbatimMarker <tag>&", "After verbatim marker."),
                           ("NativeListingMarker <tag>&", "After listing marker."),
                           ("FancyCodeMarker <tag>&", "After code marker.")):
        blocks = [idx for idx, node in enumerate(page.nodes)
                  if code_container(node) and node["closed"] and compact(literal) in page.text(idx)]
        assert blocks, ("H58 literal code missing or not in supported code container", literal)
        assert all(compact(after) not in page.text(idx) for idx in blocks), ("H58 code swallowed following text", literal)
    ordered(page.body(), (
        "Before proof marker.", "Proof content marker.", "After proof marker.",
        "NativeVerbatimMarker <tag>&", "After verbatim marker.",
        "NativeListingMarker <tag>&", "After listing marker.",
        "FancyCodeMarker <tag>&", "After code marker.",
        "Free response content marker.", "After response marker.", "Final authoring marker."))


def check_pdf_nested_content(text):
    ordered(compact(text), ("Example start marker.", "Nested idea marker.",
                            "Example end marker.", "After example marker.",
                            "Outer problem start marker.", "Inner question marker.",
                            "Outer problem end marker.", "After problem marker."))


def check_answer_html(page):
    body = page.body()
    match = re.search(r"\\answer\[([^\]]*)\]\{713\}", body)
    assert match, "H33 explicit HTML answer missing"
    fields = dict(field.split("=", 1) for field in match.group(1).split(","))
    assert fields == {"given": "true", "id": "historicalAnswer", "tolerance": "0.001",
                      "validator": "historicalCheck"}, fields
    assert re.search(r"\\answer(?:\[\])?\{829\}", body), "H33 unqualified HTML answer changed"


def check_answer_pdf(log, ids, text):
    selected = re.findall(r"(?m)^H33-(GIVEN|BLANK)-(\d+)\s*$", log)
    expected = [("GIVEN", "713"), ("BLANK", "829"), ("BLANK", "941")]
    actual_ids = [line.strip() for line in ids.splitlines() if line.strip()]
    digits = {n: n in compact(text) for n in ("713", "829", "941")}
    assert selected == expected and actual_ids == ["var historicalAnswer;"] and digits == {
        "713": True, "829": False, "941": False
    }, {"renderers_expected": expected, "renderers_observed": selected,
        "ids_expected": ["var historicalAnswer;"], "ids_observed": actual_ids, "pdf_markers": digits}


def read_pdf_text(path):
    return subprocess.check_output(["pdftotext", str(path), "-"], text=True, encoding="utf-8")


def inspect_pdf_links(folder):
    proc = subprocess.run(["qpdf", "--json=2", "--json-key=qpdf", str(folder / "probe.pdf")],
                          capture_output=True, text=True, encoding="utf-8")
    (folder / "link-qpdf.json").write_text(proc.stdout, encoding="utf-8")
    (folder / "link-qpdf.stderr.log").write_text(proc.stderr, encoding="utf-8")
    assert proc.returncode == 0, ("qpdf exit", proc.returncode, proc.stderr)
    target_page = check_links(json.loads(proc.stdout))
    return f"named internal destination resolves to page {target_page}; exact external URI"


def inspect(root):
    page = Page((root / "baked/probe.html").read_text(encoding="utf-8"))
    errors = []

    def run(label, check):
        try:
            detail = check()
            print("PASS:", label, detail or "")
        except (AssertionError, ValueError, OSError, subprocess.CalledProcessError) as exc:
            errors.append(label)
            print("FAIL:", label, exc)

    for case in ("direct", "baked"):
        folder = root / case
        run(f"H30 {case} ordinary PDF annotation destinations",
            lambda folder=folder: inspect_pdf_links(folder))
    run("H37 nested theorem and problem ownership", lambda: check_nesting(page))
    run("H37 ordinary PDF nested content", lambda: check_pdf_nested_content(read_pdf_text(root / "direct/probe.pdf")))
    run("H58 authored HTML block boundaries", lambda: check_boundaries(page))
    run("H33 explicit and unqualified HTML answer options", lambda: check_answer_html(page))
    for case in ("direct", "baked"):
        folder = root / case
        run(f"H33 {case} PDF answer option isolation",
            lambda folder=folder: check_answer_pdf(
                (folder / "probe.log").read_text(encoding="utf-8", errors="replace"),
                (folder / "probe.ids").read_text(encoding="utf-8"),
                read_pdf_text(folder / "probe.pdf")))
    if errors:
        raise SystemExit("Failed historical assertions: " + ", ".join(errors))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("root", type=Path)
    inspect(parser.parse_args().root)
