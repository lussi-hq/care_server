#!/bin/sh
set -eu

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
DOC_DIR="$ROOT_DIR/docs"
CHROME_BIN=${CHROME_BIN:-google-chrome}
HTML=$(mktemp "$DOC_DIR/.guide-care-fr.XXXXXX.html")
trap 'rm -f "$HTML"' EXIT HUP INT TERM

python3 - "$DOC_DIR/guide-care-fr.md" "$HTML" <<'PY'
import pathlib
import sys

import markdown

source = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
content = markdown.markdown(source, extensions=["fenced_code", "tables"])
html = """<!doctype html>
<html lang="fr"><head><meta charset="utf-8"><title>Guide CARE</title>
<style>
@page {
  size: A4;
  margin: 22mm 19mm 20mm;
  @top-left {
    content: "CARE  |  Guide en français";
    font: bold 8pt sans-serif;
    color: #15435e;
  }
  @top-right {
    content: "Démonstration · En cours de validation";
    font: 8pt sans-serif;
    color: #586d78;
  }
  @bottom-left {
    content: "Administration et formation";
    font: 8pt sans-serif;
    color: #586d78;
  }
  @bottom-right {
    content: "Page " counter(page) " / " counter(pages);
    font: 8pt sans-serif;
    color: #586d78;
  }
}
body { font: 10pt/1.45 sans-serif; color: #17212b; }
h1, h2, h3 { color: #15435e; break-after: avoid; }
h1 { font-size: 21pt; line-height: 1.2; margin-bottom: 10mm; }
h2 { font-size: 16pt; border-bottom: 1pt solid #c8dce2; padding-bottom: 2mm; }
h3 { font-size: 12pt; }
p, li { orphans: 3; widows: 3; }
img { display: block; max-width: 100%; max-height: 120mm; object-fit: contain; }
p:has(> img) { break-inside: avoid; }
table { width: 100%; border-collapse: collapse; margin: 5mm 0; font-size: 9pt; }
th, td { padding: 5pt 6pt; border: 0.5pt solid #cbd9de; vertical-align: top; }
th { background: #e8f2f3; color: #15435e; text-align: left; }
tr { break-inside: avoid; }
pre { white-space: pre-wrap; background: #f2f5f7; padding: 8pt; break-inside: avoid; }
code { font-family: monospace; }
blockquote {
  border-left: 3pt solid #d48728;
  background: #fff8eb;
  margin: 5mm 0;
  padding: 1pt 10pt;
}
a { color: #14577a; }
.saut-de-page { break-before: page; }
.saut-de-page + h2 + ul { font-size: 9.5pt; line-height: 1.25; }
.saut-de-page + h2 + ul ul { margin-block: 0; }
</style></head><body>""" + content + "</body></html>"
pathlib.Path(sys.argv[2]).write_text(html, encoding="utf-8")
PY

"$CHROME_BIN" --headless --disable-gpu --no-pdf-header-footer \
  --print-to-pdf="$DOC_DIR/guide-care-fr.pdf" "file://$HTML"
