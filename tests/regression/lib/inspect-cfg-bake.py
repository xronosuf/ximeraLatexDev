#!/usr/bin/env python3
"""Inspect retained LuaXake CSS/collection artifacts without recompiling."""
from html.parser import HTMLParser
from pathlib import Path
import argparse
import re
import subprocess
import unicodedata

class Styles(HTMLParser):
    def __init__(self, video):
        super().__init__()
        self.video = video
        self.styles = []
        self.active = None
        self.events = []
        self.abstracts = 0
        self.videos = []
        self.activity_hrefs = []
        self.minipages = []
        self.text = []
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        classes = a.get("class", "").split()
        if tag == "a" and "activity" in classes:
            self.activity_hrefs.append(a.get("href"))
        # TeX4ht can emit its own unnumbered minipage markup inside
        # Ximera's ID-bearing wrapper. Only the latter owns a CSS rule.
        if tag == "div" and "minipage" in classes and a.get("id"):
            self.minipages.append(a["id"])
        if self.video:
            assert "youtube-player" not in classes, a
            if "xmyoutube" in classes:
                self.videos.append((tag, a))
        if tag == "div" and "preamble" in a.get("class", "").split():
            self.events.append("preamble")
        if tag == "div" and "abstract" in a.get("class", "").split():
            self.abstracts += 1
        if tag == "style":
            self.active = len(self.styles)
            self.styles.append([a, ""])
            if a.get("data-xm-default-css") == "true":
                self.events.append("course-css")
    def handle_endtag(self, tag):
        if tag == "style":
            self.active = None
    def handle_data(self, data):
        self.text.append(data)
        if self.active is not None:
            self.styles[self.active][1] += data

def check_pdf_accents(pdf_text):
    """Check functional text, report the observed non-equivalent PDF mapping.

    The dotless-i/diaeresis sequence is an observed accent construction,
    not Unicode-equivalent to ï. Do not globally replace dotless i or
    accept dropped accents. This does not certify accessible PDF text.
    """
    pdf_text = unicodedata.normalize("NFC", pdf_text)
    for marker in ("Café", "Résumé"):
        assert marker in pdf_text, ("PDF", marker, pdf_text)
    if "naïve" in pdf_text:
        return None
    composite = "na\u0131\u0308ve"
    assert composite in pdf_text, ("PDF", "naïve", pdf_text)
    return ("H07 PDF text-extraction diagnostic: naïve extracted as "
            "na + U+0131 U+0308 + ve (not Unicode-equivalent); "
            "exact text mapping requires separate review")



# H25/H29: inspect content associated with individual cards and local
# outcome-list containers rather than searching the entire HTML file.
CARD_EXPECTATIONS = [
    ("child/probe", "CFG bake title Café", "CFG bake abstract."),
    ("absent/probe", "Absent abstract activity", None),
    ("empty/blank", "Empty abstract activity", None),
]
OUTCOME_LISTS = {
    "Primary": ("Primary outcome alpha.", "Primary outcome beta."),
    "Secondary": ("Secondary outcome gamma.", "Secondary outcome delta."),
}
DECOY = "Fallback decoy outcome."


def normalized(s):
    return unicodedata.normalize("NFC", " ".join(s.split()))


class CollectionMarkup(HTMLParser):
    def __init__(self, raw):
        super().__init__()
        self.cards = []
        self.text = []
        self.card = None
        self.heading = None
        self.divs = []
        self.regions = {"abstract": [], "outcomeContent": []}
        self.feed(raw)
        self.close()

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        classes = set(a.get("class", "").split())
        if tag == "a" and {"activity", "card"} <= classes:
            assert self.card is None, "nested activity card"
            self.card = {"href": a.get("href"), "h2": [], "h3": [], "text": []}
            self.cards.append(self.card)
        if self.card is not None and tag in ("h2", "h3"):
            self.heading = []
            self.card[tag].append(self.heading)
        if tag == "div":
            region = None
            for name in self.regions:
                if name in classes:
                    assert region is None, a
                    region = []
                    self.regions[name].append(region)
            self.divs.append(region)

    def handle_endtag(self, tag):
        if tag == "a":
            self.card = None
            self.heading = None
        elif tag in ("h2", "h3"):
            self.heading = None
        elif tag == "div" and self.divs:
            self.divs.pop()

    def handle_data(self, data):
        self.text.append(data)
        if self.card is not None:
            self.card["text"].append(data)
            if self.heading is not None:
                self.heading.append(data)
        for region in self.divs:
            if region is not None:
                region.append(data)

    def region_text(self, name):
        return [normalized("".join(parts)) for parts in self.regions[name]]


def check_cards(raw):
    page = CollectionMarkup(raw)
    cards = page.cards
    assert [c["href"] for c in cards] == [e[0] for e in CARD_EXPECTATIONS], cards
    abstract = CARD_EXPECTATIONS[0][2]
    page_text = normalized("".join(page.text))
    assert page_text.count(abstract) == 1, page_text
    assert not any(marker in page_text for marker in (
        "CFG bake body.", "Absent abstract body marker.", "Empty abstract body marker.")), page_text
    for card, (_, title, expected_abstract) in zip(cards, CARD_EXPECTATIONS):
        headings = [normalized("".join(parts)) for parts in card["h2"]]
        abstracts = [normalized("".join(parts)) for parts in card["h3"]]
        text = normalized("".join(card["text"]))
        assert headings == [title], (card, title)
        assert abstracts == ([expected_abstract] if expected_abstract else []), (card, abstracts)
        assert text.count(abstract) == int(expected_abstract is not None), (card, text)
        assert text.count(title) == 1, (card, text)
        assert not any(marker in text for marker in (
            "CFG bake body.", "Absent abstract body marker.", "Empty abstract body marker.")), card


def check_outcome_list(text, name):
    text = normalized(text)
    expected = OUTCOME_LISTS[name]
    assert all(text.count(marker) == 1 for marker in expected), (name, text)
    assert text.index(expected[0]) < text.index(expected[1]), (name, text)
    foreign = [marker for other, markers in OUTCOME_LISTS.items()
               if other != name for marker in markers]
    assert all(marker not in text for marker in foreign + [DECOY]), (name, text)


def check_collection_pdf(text):
    text = normalized(text)
    assert text.count("CFG bake abstract.") == 1, text
    assert "Absent abstract body marker." in text and "Empty abstract body marker." in text, text
    previous_end = -1
    for name, expected in OUTCOME_LISTS.items():
        start, end = name + " outcome list begins.", name + " outcome list ends."
        assert text.count(start) == text.count(end) == 1, (name, text)
        start_at, end_at = text.index(start), text.index(end)
        assert previous_end < start_at < end_at, (name, text)
        previous_end = end_at
        check_outcome_list(text[start_at:end_at], name)
        assert all(text.count(marker) == 1 for marker in expected), (name, text)
    assert DECOY not in text and "No outcome file found." not in text, text


def read_pdf(path):
    return subprocess.check_output(["pdftotext", str(path), "-"],
                                   text=True, encoding="utf-8")


def inspect(root, video):
    paths = ["book.html", "child/probe.html"]
    if not video:
        paths += ["absent/probe.html", "empty/blank.html"]
    for path in paths:
        raw = (root / path).read_text(encoding="utf-8")
        assert "standalone.css" not in raw and "standalone.min.js" not in raw, path
        p = Styles(video)
        p.feed(raw)
        css = [body for a, body in p.styles if a.get("data-xm-default-css") == "true"]
        assert len(css) == 1, (path, css)
        for line in (root / "xmCSS.css").read_text(encoding="utf-8").splitlines():
            assert line in css[0], (path, line, css[0])
        assert p.events == ["course-css", "preamble"], (path, p.events)
        assert p.abstracts == int(path == "child/probe.html"), (path, p.abstracts)
        if video:
            assert len(p.videos) == int(path == "child/probe.html"), (path, p.videos)
        if path == "child/probe.html":
            if video:
                tag, a = p.videos[0]
                assert tag == "iframe" and a.get("data-youtube") == "zt9ZJPXPZ0Q", (tag, a)
                assert a.get("src") == "https://www.youtube-nocookie.com/embed/zt9ZJPXPZ0Q?enablejsapi=1", a
                assert "allowfullscreen" in a, a
            assert any("minipage" in body and "50%" in body
                       for a, body in p.styles
                       if a.get("data-xm-default-css") != "true"), p.styles
            if not video:
                # H09: assert the actual ID-to-width association, not merely that
                # percentages occur somewhere in the stylesheet.
                assert len(p.minipages) == 2 and len(set(p.minipages)) == 2, p.minipages
                assert all(p.minipages), p.minipages
                activity_css = "\n".join(body for a, body in p.styles
                                         if a.get("data-xm-default-css") != "true")
                for ident, percent in zip(p.minipages, (50, 25)):
                    pattern = (r"#" + re.escape(ident) +
                               r"\s*\{\s*width\s*:\s*" + str(percent) + r"(?:\.0+)?\s*%;")
                    assert re.search(pattern, activity_css), (ident, percent, activity_css)
                assert "AfterMinipageMarker" in "".join(p.text)
                # H07: both literal Unicode and author TeX accents must survive.
                html_text = normalized(" ".join(p.text))
                pdf_text = normalized(read_pdf(root / "child/probe.pdf"))
                for marker in ("Café", "naïve", "Résumé"):
                    assert marker in html_text, ("HTML", marker, html_text)
                diagnostic = check_pdf_accents(pdf_text)
                if diagnostic:
                    print("REVIEW:", diagnostic)
                print("PASS: H09 minipage widths and H07 functional accented text; "
                      "HTML exact Unicode, PDF accent representation checked")
        elif path == "book.html":
            assert "CFG bake title" in raw and "CFG bake abstract." in raw, path
            if not video:
                # H23: the noncanonical author path must normalize at bake time.
                assert p.activity_hrefs == [entry[0] for entry in CARD_EXPECTATIONS], p.activity_hrefs
                check_cards(raw)
                print("PASS: H25 populated, absent and empty abstract cards with normalized hrefs")
                assert "CFG bake title Café" in unicodedata.normalize("NFC", " ".join(" ".join(p.text).split())), p.text
        if not video and path != "book.html":
            markup = CollectionMarkup(raw)
            assert markup.region_text("abstract") == (
                ["CFG bake abstract."] if path == "child/probe.html" else []), (path, markup.regions)
            if path in ("child/probe.html", "absent/probe.html"):
                lists = markup.region_text("outcomeContent")
                assert len(lists) == 1, (path, lists)
                check_outcome_list(lists[0], "Primary" if path == "child/probe.html" else "Secondary")
            if path != "child/probe.html":
                marker = "Absent abstract body marker." if path == "absent/probe.html" else "Empty abstract body marker."
                assert marker in normalized(" ".join(p.text)), (path, p.text)
        print("PASS:", path, "literal course CSS, separate preamble, abstract and no legacy asset links")
    if not video:
        check_collection_pdf(read_pdf(root / "book.pdf"))
        print("PASS: H25 PDF abstract isolation and H29 activity-local ordered outcomes in PDF/HTML")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("video", "no-video"))
    parser.add_argument("root", type=Path)
    args = parser.parse_args()
    inspect(args.root, args.mode == "video")


if __name__ == "__main__":
    main()
