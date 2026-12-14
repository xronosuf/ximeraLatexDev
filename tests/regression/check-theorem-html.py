#!/usr/bin/env python3
"""Check the stable theorem wrapper CSS contract, not a specific heading layout."""
from html.parser import HTMLParser
from pathlib import Path
import re
import sys


class TheoremWrappers(HTMLParser):
    def __init__(self):
        super().__init__()
        self.wrappers = []
        self.fused = []
        self.ids = []

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        classes = set(attrs.get("class", "").split())
        if "theorem-like-problem-environment" in classes:
            self.fused.append((tag, attrs))
        ident = attrs.get("id")
        if ident:
            self.ids.append(ident)
        if tag == "div" and "theorem-like" in classes:
            self.wrappers.append((classes, ident))


def check(raw, expected=2):
    parser = TheoremWrappers()
    parser.feed(raw)
    parser.close()
    if parser.fused:
        raise ValueError("Fused theorem CSS class: " + repr(parser.fused))
    if len(parser.wrappers) != expected:
        raise ValueError(f"Expected {expected} theorem wrappers; got {parser.wrappers!r}")
    for classes, ident in parser.wrappers:
        if "problem-environment" not in classes:
            raise ValueError(f"Theorem wrapper lacks problem-environment: {classes!r}")
        if not ident or not re.fullmatch(r"problem[0-9]+", ident):
            raise ValueError(f"Missing/invalid theorem wrapper ID: {ident!r}")
        if parser.ids.count(ident) != 1:
            raise ValueError(f"Duplicate theorem wrapper ID: {ident!r}")


if __name__ == "__main__":
    try:
        check(Path(sys.argv[1]).read_text(encoding="utf-8"))
    except (OSError, ValueError) as exc:
        raise SystemExit(f"FAIL: {exc}")
    print("PASS: independent theorem CSS classes and unique wrapper IDs")
