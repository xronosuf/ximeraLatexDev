# A02 — Preserve native heading semantics by loading titleps directly

## Reproduction and observed evidence

User-executed local tests, December 10, 2026: TeX Live 2026 (LuaHBTeX 1.24.0), veraPDF 1.30.4, Poppler 26.01.0. DocumentMetadata enabled UA-2, tagging and mathml-SE. All six minimal heading documents passed veraPDF; semantic structure differed:

| Configuration | H1/H2 for section/subsection/section |
| --- | --- |
| Native article | H1, H2, H1 |
| Article + titlesec[pagestyles] | None; paragraph tags |
| Article + titleps | H1, H2, H1 |
| Historical Ximera c2ee20000f5ce1ca5dea2f12505fbeb54c6cd9c1 | None; paragraph tags |
| Comprehensive Ximera (accessibility branch at 12bfeb05c4b3d6f66ec3ea7d003d1d102e644ace) | None; paragraph tags |
| Temporary current class with titleps substitution only | H1, H2, H1 |

The isolated experiment used an introductory paragraph, two section headings and an intervening subsection, without maketitle. The corrected tree preserved nested Sect elements and H1/H2/H1 in reading order. This is a verified inherited defect, not a defect introduced by PR #284. veraPDF alone did not catch it.

The subsequent temporary class experiment combined titleps with six flushleft-to-raggedright substitutions. Core, theorem and styled theorem fixtures all compiled and passed UA-2; each had the intended native H1 headings and correct document title and author metadata. This combined experiment is **not** validation of this dependency-only commit, nor proof that other title roles, custom styles or MathML are correct. The independently confirmed title formatting defect (A01) is not fixed in this commit.

## Change and compatibility

Replace the automatic package requirement in src/packages.dtx and its generated ximera.cls. Preserve newpagestyle/sethead/setfoot and ordinary heading commands. The class uses those page-style commands and has no direct titleformat/titlespacing/titleclass calls in the inspected generated files. Existing author printstyles may depend on the implicitly loaded package; the author guidance now prioritizes tagging and advises migration. No claim of full compatibility with every external style.

## Remaining verification

Run tests/regression/check-generated.sh, existing PDF and HTML regression suites, page-style and book/role fixtures, and compare tagged heading trees. Verify actual authored printstyles for implicit titlesec calls. Test starred headings and chapter/section-role heading remapping separately. Do not treat the remaining title compilation failures as caused by this substitution. No production release or upstream merge is authorized by these findings.
