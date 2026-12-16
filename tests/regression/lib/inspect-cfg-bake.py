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


def inspect(root, video):
    for path in ("book.html", "child/probe.html"):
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
                def normalized(s):
                    return unicodedata.normalize("NFC", " ".join(s.split()))
                html_text = normalized(" ".join(p.text))
                pdf_text = normalized(subprocess.check_output(
                    ["pdftotext", str(root / "child/probe.pdf"), "-"], text=True, encoding="utf-8"))
                for marker in ("Café", "naïve", "Résumé"):
                    assert marker in html_text, ("HTML", marker, html_text)
                diagnostic = check_pdf_accents(pdf_text)
                if diagnostic:
                    print("REVIEW:", diagnostic)
                print("PASS: H09 minipage widths and H07 functional accented text; "
                      "HTML exact Unicode, PDF accent representation checked")
        else:
            assert "CFG bake title" in raw and "CFG bake abstract." in raw, path
            if not video:
                # H23: the noncanonical author path must normalize at bake time.
                assert p.activity_hrefs == ["child/probe"], p.activity_hrefs
                assert "CFG bake title Café" in unicodedata.normalize("NFC", " ".join(" ".join(p.text).split())), p.text
        print("PASS:", path, "literal course CSS, separate preamble, abstract and no legacy asset links")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("video", "no-video"))
    parser.add_argument("root", type=Path)
    args = parser.parse_args()
    inspect(args.root, args.mode == "video")


if __name__ == "__main__":
    main()
