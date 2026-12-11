#!/usr/bin/env python3
"""Narrow static inspection of generated Ximera HTML, not browser a11y."""
import argparse
from collections import Counter
import hashlib
from html.parser import HTMLParser
import json
from pathlib import Path
import sys

VOID = set("area base br col embed hr img input link meta param source track wbr".split())

class Node:
    def __init__(self, tag, attrs):
        self.tag, self.attrs = tag, dict(attrs)
        self.children = []

    def text(self):
        return " ".join(" ".join(c.text() if isinstance(c, Node) else c
                                 for c in self.children).split())

class Tree(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.root = Node("root", [])
        self.stack = [self.root]
        self.nodes = []

    def handle_starttag(self, tag, attrs):
        if tag in ("li", "p") and self.stack[-1].tag == tag:
            self.stack.pop()
        n = Node(tag, attrs)
        self.stack[-1].children.append(n)
        self.nodes.append(n)
        if tag not in VOID:
            self.stack.append(n)

    def handle_startendtag(self, tag, attrs):
        self.handle_starttag(tag, attrs)
        if tag not in VOID:
            self.handle_endtag(tag)

    def handle_endtag(self, tag):
        for i in range(len(self.stack) - 1, 0, -1):
            if self.stack[i].tag == tag:
                del self.stack[i:]
                return

    def handle_data(self, data):
        self.stack[-1].children.append(data)

def assess(raw, profile="online-semantics"):
    t = Tree()
    t.feed(raw)
    t.close()
    ids = Counter(n.attrs["id"] for n in t.nodes if n.attrs.get("id"))
    by_id = {n.attrs["id"]: n for n in t.nodes if n.attrs.get("id")}
    headings = [(n.tag, n.text()) for n in t.nodes
                if n.tag in ("h1", "h2", "h3", "h4", "h5", "h6")]
    links = [n for n in t.nodes if n.tag == "a" and
             n.attrs.get("href") == "https://example.org/"]
    images = []
    for n in t.nodes:
        if n.attrs.get("role") != "img":
            continue
        refs = n.attrs.get("aria-labelledby", "").split()
        valid = bool(refs) and all(ids[r] == 1 for r in refs)
        label = " ".join(by_id[r].text() for r in refs if ids[r] == 1)
        images.append({"labelledby": refs, "resolved": valid, "label_text": label,
                       "aria_label": n.attrs.get("aria-label")})
    disclosures = []
    for n in t.nodes:
        if n.tag != "details":
            continue
        summaries = [c.text() for c in n.children if isinstance(c, Node)
                     and c.tag == "summary"]
        disclosures.append({"summaries": summaries, "open": "open" in n.attrs,
                            "contains_fixture_body": "DisclosureBodyMarker" in n.text()})
    buttons = []
    for n in t.nodes:
        if n.tag != "button" or not (n.attrs.get("aria-label") or "").startswith("Footnote "):
            continue
        ref = n.attrs.get("aria-controls") or n.attrs.get("popovertarget")
        buttons.append({"label": n.attrs.get("aria-label"), "target": ref,
                        "resolved": ids[ref] == 1,
                        "contains_note": ids[ref] == 1 and "FootnoteBodyMarker" in by_id[ref].text(),
                        "expanded": n.attrs.get("aria-expanded")})
    body = next((n.text() for n in t.nodes if n.tag == "body"), "")
    compact = "".join(body.split())
    checks = {
        "body_markers": all(m in compact for m in ("BeforeOnlineMarker", "AfterOnlineMarker")),
        "resource_link_name": len(links) == 1 and "ResourceMarker" in links[0].text(),
        "section_headings": all(any(label in text for _, text in headings)
                                for label in ("First topic", "Second topic")),
        "unique_ids": all(v == 1 for v in ids.values()),
        "legacy_image_label": any(i["resolved"] and "LegacyDescriptionMarker" in i["label_text"] for i in images),
        "modern_image_label": any(i["resolved"] and "ModernDescriptionMarker" in i["label_text"] or
                                  "ModernDescriptionMarker" in (i["aria_label"] or "") for i in images),
        "closed_disclosure": any(d["summaries"] == ["ExplanationMarker"] and
                                 not d["open"] and d["contains_fixture_body"] for d in disclosures),
        "footnote_association": len(buttons) == 1 and buttons[0]["resolved"] and buttons[0]["contains_note"],
    }
    if profile == "image-labels":
        checks = {k: checks[k] for k in ("body_markers", "unique_ids", "legacy_image_label", "modern_image_label")}
        checks["two_image_wrappers"] = len(images) == 2
    return {"status": "pass" if all(checks.values()) else "fail",
            "checks": checks, "headings": headings, "image_wrappers": images,
            "disclosures": disclosures, "footnote_buttons": buttons,
            "duplicate_ids": [k for k, v in ids.items() if v != 1]}

def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("directory", type=Path)
    ap.add_argument("--profile", choices=("online-semantics", "image-labels", "online-popover"), default="online-semantics")
    args = ap.parse_args()
    provenance = (args.directory / "provenance.txt").read_text(encoding="utf-8")
    recorded = [line.split("=", 1)[1] for line in provenance.splitlines() if line.startswith("fixture_profile=")]
    if (recorded or ["online-semantics"]) != [args.profile]:
        ap.error("Fixture profile does not match build provenance")
    reports = {}
    for backend in ("direct", "baked"):
        p = args.directory / backend / "probe.html"
        if not p.is_file():
            reports[backend] = {"status": "unavailable", "reason": "No HTML"}
        else:
            data = p.read_bytes()
            reports[backend] = assess(data.decode("utf-8"), args.profile)
            reports[backend]["html_sha256"] = hashlib.sha256(data).hexdigest()
        print(backend, json.dumps(reports[backend], ensure_ascii=False))
    (args.directory / "html-semantics.json").write_text(json.dumps(reports, indent=2) + "\n")
    return 2 if any(r["status"] == "unavailable" for r in reports.values()) else int(any(r["status"] == "fail" for r in reports.values()))

if __name__ == "__main__":
    sys.exit(main())
