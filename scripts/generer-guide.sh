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
@page { size: A4; margin: 18mm; }
body { font: 10pt/1.45 sans-serif; color: #17212b; }
h1, h2, h3 { color: #15435e; break-after: avoid; }
h1 { font-size: 21pt; } h2 { font-size: 16pt; } h3 { font-size: 12pt; }
p, li { orphans: 3; widows: 3; }
img { display: block; max-width: 100%; max-height: 120mm; object-fit: contain; }
p:has(> img) { break-inside: avoid; }
pre { white-space: pre-wrap; background: #f2f5f7; padding: 8pt; }
code { font-family: monospace; }
blockquote { border-left: 3pt solid #d48728; margin-left: 0; padding-left: 10pt; }
a { color: #14577a; }
.saut-de-page { break-before: page; }
.saut-de-page + h2 + ul { line-height: 1.3; }
.saut-de-page + h2 + ul ul { margin-block: 0; }
</style></head><body>""" + content + "</body></html>"
pathlib.Path(sys.argv[2]).write_text(html, encoding="utf-8")
PY

"$CHROME_BIN" --headless --disable-gpu --no-pdf-header-footer \
  --print-to-pdf="$DOC_DIR/guide-care-fr.pdf" "file://$HTML"
