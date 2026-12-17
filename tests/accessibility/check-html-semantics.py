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


def assess_historical_markup(t, ids):
    """H53/H54: localized existing hint adapters and native list ownership."""
    def has_class(n, name):
        return name in n.attrs.get("class", "").split()

    def children(n, tag=None):
        return [c for c in n.children if isinstance(c, Node)
                and (tag is None or c.tag == tag)]

    def descendants(n):
        for child in children(n):
            yield child
            yield from descendants(child)

    def compact(n):
        return "".join(n.text().split())

    def hidden_style(n):
        declarations = {k.strip().lower(): "".join(v.lower().split())
                        for part in n.attrs.get("style", "").split(";")
                        if ":" in part for k, v in [part.split(":", 1)]}
        return (declarations.get("position") == "absolute"
                and declarations.get("width") == "1px"
                and declarations.get("height") == "1px"
                and declarations.get("overflow") == "hidden"
                and (declarations.get("clip-path", "").startswith("inset(")
                     or declarations.get("clip", "").startswith("rect("))
                and declarations.get("display") != "none"
                and declarations.get("visibility") != "hidden"
                and n.attrs.get("aria-hidden") != "true"
                and "hidden" not in n.attrs)

    # No new author-facing hint or browser/runtime contract: verify the
    # independently adopted existing header/content structure in the DOM.
    hint_records = []
    groups = [n for n in t.nodes if n.tag == "div" and has_class(n, "accordion")
              and any(has_class(c, "xmhint") for c in children(n))]
    for group in groups:
        direct = children(group)
        headers = [n for n in direct if n.tag == "h3" and has_class(n, "xmhint")]
        bodies = [n for n in direct if n.tag == "div" and has_class(n, "xmhint-content")
                  and has_class(n, "accordion-item")]
        header = headers[0] if len(headers) == 1 else None
        body = bodies[0] if len(bodies) == 1 else None
        spans = children(header, "span") if header else []
        identifier = body.attrs.get("id") if body else None
        markers = [m for m in ("EnglishHintBodyMarker", "FrenchHintBodyMarker")
                   if body and m in compact(body)]
        hint_records.append({
            "name": header.text() if header else None,
            "body_id": identifier,
            "body_markers": markers,
            "hidden_name": (len(spans) == 1 and hidden_style(spans[0])
                            and spans[0].text() == header.text()
                            and header.attrs.get("aria-hidden") != "true"
                            and "hidden" not in header.attrs
                            and group.attrs.get("aria-hidden") != "true"
                            and "hidden" not in group.attrs),
            "paired": header is not None and body is not None
                      and direct.index(header) < direct.index(body),
            "unique_id": bool(identifier) and ids[identifier] == 1,
        })
    want = [("Hint", ["EnglishHintBodyMarker"]), ("Indice", ["FrenchHintBodyMarker"])]
    hints_ok = (
        len(hint_records) == 2
        and [(r["name"], r["body_markers"]) for r in hint_records] == want
        and all(r["hidden_name"] and r["paired"] and r["unique_id"] for r in hint_records)
    )

    def contains(n, marker):
        return marker in compact(n)

    def find_list(tag, marker, within=None):
        candidates = t.nodes if within is None else list(descendants(within))
        return [n for n in candidates if n.tag == tag and contains(n, marker)]

    def matching_items(n, markers):
        items = children(n, "li")
        return (len(items) == len(markers)
                and all(contains(item, marker)
                        and not any(contains(item, other) for other in markers if other != marker)
                        for item, marker in zip(items, markers)))

    outer = find_list("ol", "OuterListAlphaMarker")
    bullet = find_list("ul", "OrdinaryBulletAlphaMarker")
    ordered_ok = len(outer) == 1 and matching_items(
        outer[0], ("OuterListAlphaMarker", "OuterListBetaMarker"))
    nested_ordered_ok = nested_bullet_ok = False
    if ordered_ok:
        first, second = children(outer[0], "li")
        ordered_children = find_list("ol", "NestedOrderedOneMarker", first)
        unordered_children = find_list("ul", "NestedBulletOneMarker", second)
        nested_ordered_ok = (len(ordered_children) == 1
                             and matching_items(ordered_children[0],
                                                ("NestedOrderedOneMarker", "NestedOrderedTwoMarker"))
                             and not contains(second, "NestedOrderedOneMarker")
                             and not contains(second, "NestedOrderedTwoMarker"))
        nested_bullet_ok = (len(unordered_children) == 1
                            and matching_items(unordered_children[0],
                                               ("NestedBulletOneMarker", "NestedBulletTwoMarker"))
                            and not contains(first, "NestedBulletOneMarker")
                            and not contains(first, "NestedBulletTwoMarker"))
    ordinary_bullet_ok = (len(bullet) == 1
                          and matching_items(bullet[0], ("OrdinaryBulletAlphaMarker",
                                                        "OrdinaryBulletBetaMarker"))
                          and (not outer or bullet[0] not in list(descendants(outer[0]))))

    sections = [n for n in t.nodes if n.tag == "section"
                and n.attrs.get("role") == "doc-bibliography"
                and has_class(n, "thebibliography")]
    definitions = [n for section in sections for n in descendants(section) if n.tag == "dl"]
    pairs = []
    if len(definitions) == 1:
        pairs = [(n.tag, compact(n)) for n in children(definitions[0])]
    wanted_pairs = [("dt", "AlphaLabelMarker"), ("dd", "AlphaBibliographyEntryMarker"),
                    ("dt", "BetaLabelMarker"), ("dd", "BetaBibliographyEntryMarker")]
    bibliography_ok = (len(sections) == 1 and len(definitions) == 1
                       and len(pairs) == 4 and all(
                           tag == expected_tag and marker in value
                           and not any(other in value for _, other in wanted_pairs if other != marker)
                           for (tag, value), (expected_tag, marker) in zip(pairs, wanted_pairs)))
    return {
        "checks": {
            "historical_h53_localized_hint_pairs": hints_ok,
            "historical_h54_ordered_items": ordered_ok,
            "historical_h54_nested_ordered_items": nested_ordered_ok,
            "historical_h54_nested_unordered_items": nested_bullet_ok,
            "historical_h54_ordinary_unordered_items": ordinary_bullet_ok,
            "historical_h54_bibliography_pairs": bibliography_ok,
        },
        "hint_blocks": hint_records,
        "bibliography_pairs": pairs,
    }


def assess(raw, profile="online-semantics"):
    if profile == "math-responses":
        return assess_math_responses(raw)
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
    historical = {}
    if profile == "online-semantics":
        historical = assess_historical_markup(t, ids)
        checks.update(historical.pop("checks"))
    return {"status": "pass" if all(checks.values()) else "fail",
            "checks": checks, **historical, "headings": headings, "image_wrappers": images,
            "disclosures": disclosures, "footnote_buttons": buttons,
            "duplicate_ids": [k for k, v in ids.items() if v != 1]}

def assess_math_responses(raw):
    """Inspect compiler output, not initialized grading widgets or MathJax AX."""
    import re
    t = Tree()
    t.feed(raw)
    t.close()
    ids = Counter(n.attrs["id"] for n in t.nodes if n.attrs.get("id"))

    def has_class(n, name):
        return name in n.attrs.get("class", "").split()

    def descendants(n):
        for child in n.children:
            if isinstance(child, Node):
                yield child
                yield from descendants(child)

    groups = {}
    expected = {
        "multiple-choice": [("SingleWrongMarker", False), ("SingleCorrectMarker", True)],
        "select-all": [("MultiFirstMarker", True), ("MultiWrongMarker", False),
                       ("MultiLastMarker", True)],
        "word-choice": [("WordCorrectMarker", True), ("WordWrongMarker", False)],
    }
    checks = {"unique_ids": all(v == 1 for v in ids.values())}
    for kind, want in expected.items():
        containers = [n for n in t.nodes if has_class(n, kind)]
        records = [{"id": n.attrs.get("id"),
                    "choices": [(c.text(), has_class(c, "correct"))
                                for c in descendants(n) if has_class(c, "choice")]}
                   for n in containers]
        groups[kind] = records
        checks[kind + "_contract"] = (len(records) == 1 and bool(records[0]["id"])
                                     and records[0]["choices"] == want)
    free = [n for n in t.nodes if has_class(n, "free-response")]
    checks["free_response_contract"] = len(free) == 1 and bool(free[0].attrs.get("id")) and \
        "FreeBodyMarker" in free[0].text()
    body = next((n.text() for n in t.nodes if n.tag == "body"), "")
    compact = "".join(body.split())
    markers = ["BeforeMathMarker", "AnswerPromptMarker", "ChoicePromptMarker",
               "SelectPromptMarker", "WordPromptMarker", "FreePromptMarker", "AfterMathMarker"]
    positions = [compact.find(m) for m in markers]
    checks["prompt_order"] = all(p >= 0 for p in positions) and positions == sorted(set(positions))
    answer_spans = [n.text() for n in t.nodes if has_class(n, "answer") and has_class(n, "respondable")]
    # TeX4ht can defer answer expansion to MathJax rather than emit spans.
    answer_tex = re.findall(r"\\answer\s*(?:\[[^\]]*\])?\s*\{\s*3\s*\}", body)
    checks["answer_contract"] = answer_spans == ["3"] or len(answer_tex) == 1
    math_sources = [cmd for cmd in ("frac", "sqrt", "sum") if re.search(r"\\" + cmd + r"\b", body)]
    math_nodes = [n.tag for n in t.nodes if n.tag in ("math", "mfrac", "mroot", "msup")]
    # Diagnostic inventory only: raw TeX is expected at this boundary.
    scripts = [n.attrs["src"] for n in t.nodes if n.tag == "script" and n.attrs.get("src")]
    controls = [{"tag": n.tag, "attrs": n.attrs} for n in t.nodes
                if n.tag in ("input", "textarea", "select", "button")]
    return {"status": "pass" if all(checks.values()) else "fail",
            "checks": checks, "choice_groups": groups, "answer_spans": answer_spans,
            "deferred_answer_tex": answer_tex, "raw_math_commands": math_sources,
            "mathml_nodes": math_nodes, "script_sources": scripts,
            "native_controls": controls, "prompt_positions": positions,
            "duplicate_ids": [k for k, v in ids.items() if v != 1],
            "scope": "compiler contract only; runtime accessibility unassessed"}


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("directory", type=Path)
    ap.add_argument("--profile", choices=("online-semantics", "image-labels", "online-popover", "math-responses"), default="online-semantics")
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
