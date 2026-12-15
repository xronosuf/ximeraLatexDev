#!/usr/bin/env bash
# Exercise the actual LuaXake course CSS/metadata path, without frost or serve.
set -euo pipefail
harness="$(cd "$(dirname "$0")/../../.." && pwd)"
mode="${1:-}"
case "$mode" in
  video|no-video) ;;
  *) echo "Usage: cfg-bake.sh video|no-video" >&2; exit 2 ;;
esac
root="$(cd "${XM_TEST_CHECKOUT:-$harness}" && pwd)"
out="$(mktemp -d -t ximera-cfg-bake.XXXXXXXX)"
echo "CFG bake outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
export LUAINPUTS="$root/luaxake//:"
unset XM_SETTINGSFILE
for file in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$file")")" = "$root/$file"
done
for file in luaxake-transform-html.lua luaxake-bake.lua; do
  test "$(realpath "$(kpsewhich -progname=luatex -format=lua "$file")")" = "$root/luaxake/$file"
done
cd "$out"
mkdir child
cat > xmCSS.css <<'CSS'
/* CFG-BAKE-CSS */
#probe > span { width: 50%; content: "< & > \\ % # é"; }
@media (min-width: 30em) { .probe { color: red; } }
CSS
cat > child/probe.tex <<'TEX'
\documentclass{ximera}
\title{CFG bake title}
\begin{document}
\begin{abstract}CFG bake abstract.\end{abstract}
\maketitle
CFG bake body.
\youtube{zt9ZJPXPZ0Q}
\begin{minipage}{0.5\textwidth}
Minipage marker.
\end{minipage}
\end{document}
TEX
if [ "$mode" = no-video ]; then
  sed -i '/^\\youtube{zt9ZJPXPZ0Q}$/d' child/probe.tex
  python3 - <<'PY'
from pathlib import Path
p = Path("child/probe.tex")
s = p.read_text(encoding="utf-8")
s = s.replace(r"\title{CFG bake title}", r"\title{CFG bake title Café}")
s = s.replace("CFG bake body.", r"CFG bake body. Café naïve. R\'esum\'e.")
s = s.replace(r"\end{document}", r"""
\begin{minipage}{0.25\textwidth}
Second minipage marker.
\end{minipage}
AfterMinipageMarker.
\end{document}""")
p.write_text(s, encoding="utf-8")
PY
fi
cat > book.tex <<'TEX'
\documentclass{xourse}
\title{CFG bake collection}
\begin{document}
\maketitle
\part{CFG bake part}
\activity{child/probe}
\end{document}
TEX
if [ "$mode" = no-video ]; then
  mkdir route
  sed -i 's|\\activity{child/probe}|\\activity{./route/../child/probe.tex}|' book.tex
fi
if ! texlua "$root/luaxake/luaxake" bake --compile pdf,html --noclean -j 1 --configfile "$root/ximera.cfg" book.tex child/probe.tex > bake.txt 2>&1; then
  tail -n 100 bake.txt
  exit 1
fi
python3 - "$mode" <<'PY'
from html.parser import HTMLParser
from pathlib import Path
import sys, re, subprocess, unicodedata
video = sys.argv[1] == "video"
class Styles(HTMLParser):
    def __init__(self):
        super().__init__()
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
        if "minipage" in classes:
            self.minipages.append(a.get("id"))
        if video:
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
for path in ("book.html", "child/probe.html"):
    raw = Path(path).read_text(encoding="utf-8")
    assert "standalone.css" not in raw and "standalone.min.js" not in raw, path
    p = Styles()
    p.feed(raw)
    css = [body for a, body in p.styles if a.get("data-xm-default-css") == "true"]
    assert len(css) == 1, (path, css)
    for line in Path("xmCSS.css").read_text(encoding="utf-8").splitlines():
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
                ["pdftotext", "child/probe.pdf", "-"], text=True, encoding="utf-8"))
            for marker in ("Café", "naïve", "Résumé"):
                assert marker in html_text, ("HTML", marker, html_text)
                assert marker in pdf_text, ("PDF", marker, pdf_text)
    else:
        assert "CFG bake title" in raw and "CFG bake abstract." in raw, path
        if not video:
            # H23: the noncanonical author path must normalize at bake time.
            assert p.activity_hrefs == ["child/probe"], p.activity_hrefs
            assert "CFG bake title Café" in unicodedata.normalize("NFC", " ".join(" ".join(p.text).split())), p.text
    print("PASS:", path, "literal course CSS, separate preamble, abstract and no legacy asset links")
PY
echo "PASS: real LuaXake cfg bake contract"
