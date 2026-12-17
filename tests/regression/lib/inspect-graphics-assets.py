#!/usr/bin/env python3
"""Inspect local graphics lookup and real HTML references in a disposable project."""
import argparse
from collections import Counter
from html.parser import HTMLParser
from pathlib import Path
import re
import struct
import subprocess
from urllib.parse import unquote, urlsplit
import xml.etree.ElementTree as ET
import zlib

SIZES = {"north": (17, 13), "south": (19, 11), "shared": (23, 7), "decoy": (29, 5)}
PNG = b"\x89PNG\r\n\x1a\n"
AFTER = "GraphicsAfterMarker"
BEFORE = "GraphicsBeforeMarker"


def write_png(path, size, color):
    """A small deterministic valid RGB PNG, with no external image tooling."""
    def chunk(name, data):
        return (struct.pack(">I", len(data)) + name + data
                + struct.pack(">I", zlib.crc32(name + data) & 0xffffffff))
    width, height = size
    header = struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)
    rows = (b"\0" + bytes(color) * width) * height
    path.write_bytes(PNG + chunk(b"IHDR", header) + chunk(b"IDAT", zlib.compress(rows))
                     + chunk(b"IEND", b""))


def prepare(root):
    pictures = root / "xmPictures"
    pictures.mkdir()
    write_png(pictures / "shared.png", SIZES["shared"], (0, 140, 0))
    write_png(pictures / "local.png", SIZES["decoy"], (0, 0, 0))
    for name, color in (("north", (200, 0, 0)), ("south", (0, 0, 200))):
        activity = root / name / "unit"
        activity.mkdir(parents=True)
        write_png(activity / "local.png", SIZES[name], color)


class Page(HTMLParser):
    def __init__(self, raw):
        super().__init__(convert_charrefs=True)
        self.parts = []
        self.images = []
        self.in_body = False
        self.feed(raw)
        self.close()

    def handle_starttag(self, tag, attrs):
        if tag == "body":
            self.in_body = True
        if self.in_body and tag == "img":
            self.parts.append(f"\0IMG{len(self.images)}\0")
            self.images.append(dict(attrs).get("src"))

    def handle_endtag(self, tag):
        if tag == "body":
            self.in_body = False

    def handle_data(self, data):
        if self.in_body:
            self.parts.append(data)


def asset_path(project, html, src):
    assert src, (html, "img missing src")
    url = urlsplit(src)
    assert not url.scheme and not url.netloc and not url.path.startswith("/"), (html, src)
    p = (html.parent / unquote(url.path)).resolve()
    assert p.is_relative_to(project.resolve()) and p.is_file() and p.stat().st_size, (html, src)
    return p


def inspect_html(project, name):
    html = project / name / "unit/probe.html"
    page = Page(html.read_text(encoding="utf-8"))
    assert len(page.images) == 3, (html, page.images)
    local, shared, tikz = [asset_path(project, html, src) for src in page.images]
    # A reference or copy is acceptable; either must contain the correct raster.
    for resolved, original in ((local, html.parent / "local.png"),
                               (shared, project / "xmPictures/shared.png")):
        assert resolved.read_bytes() == original.read_bytes(), (html, resolved, original)
    svg = ET.parse(tikz).getroot()
    assert tikz.suffix.lower() == ".svg" and svg.tag == "{http://www.w3.org/2000/svg}svg", tikz
    assert any(node.tag.rsplit("}", 1)[-1] in ("path", "line", "polyline", "polygon", "rect", "use")
               for node in svg.iter()), (tikz, "no graphical SVG elements")
    body = re.sub(r"\s+", "", "".join(page.parts))
    expected = (r"\mathrm{" + BEFORE + r"}+x=17", "\0IMG2\0",
                r"\mathrm{" + AFTER + r"}+y=29", "Graphicstailmarker.")
    pos = -1
    for marker in expected:
        next_pos = body.find(marker, pos + 1)
        assert next_pos > pos, (html, "missing or out-of-order", marker, body)
        pos = next_pos


def inspect_pdf(project, name):
    pdf = project / name / "unit/probe.pdf"
    assert pdf.is_file() and pdf.stat().st_size, pdf
    listing = subprocess.check_output(["pdfimages", "-list", str(pdf)], text=True)
    sizes = []
    for line in listing.splitlines():
        columns = line.split()
        if len(columns) >= 5 and columns[0].isdigit() and columns[2] == "image":
            sizes.append((int(columns[3]), int(columns[4])))
    assert Counter(sizes) == Counter((SIZES[name], SIZES["shared"])), (pdf, listing)
    text = subprocess.check_output(["pdftotext", str(pdf), "-"], text=True, encoding="utf-8")
    assert "Graphicstailmarker." in re.sub(r"\s+", "", text), (pdf, text)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("prepare", "inspect"))
    parser.add_argument("root", type=Path)
    args = parser.parse_args()
    if args.mode == "prepare":
        prepare(args.root)
    else:
        for name in ("north", "south"):
            inspect_pdf(args.root, name)
            inspect_html(args.root, name)
            print(f"PASS: {name} H12 equations around TikZ; H13 local/shared raster identity; H14 ordinary SVG asset")


if __name__ == "__main__":
    main()
