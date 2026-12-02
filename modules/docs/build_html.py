#!/usr/bin/env python3
"""docs/build_html: HTML per talk + index.html. Needs the 'markdown' package (installed in the talkdoc venv).
Usage: build_html.py <batch-dir>"""
import html, sys
from pathlib import Path
import markdown
root = Path(sys.argv[1]) / "video-doc"
CSS = "body{font-family:system-ui,sans-serif;max-width:900px;margin:2em auto;padding:0 16px;line-height:1.55}img{max-width:100%;border:1px solid #ccc;margin:.5em 0}h2{border-top:1px solid #ddd;padding-top:1em}blockquote{color:#555;border-left:3px solid #ccc;margin-left:0;padding-left:1em}"
HEAD = "<!doctype html><meta charset=utf-8><meta name=viewport content='width=device-width,initial-scale=1'>"
items = []
for md in sorted((root / "videos").glob("*/video-doc.md")):
    body = markdown.markdown(md.read_text(encoding="utf-8"))
    title = html.escape(md.parent.name)
    md.with_suffix(".html").write_text(f"{HEAD}<title>{title}</title><style>{CSS}</style><p><a href='../../index.html'>&larr; all talks</a></p>{body}", encoding="utf-8")
    items.append(f"<li><a href='videos/{md.parent.name}/video-doc.html'>{title}</a></li>")
(root / "index.html").write_text(f"{HEAD}<title>Talks</title><style>{CSS}</style><h1>Talks</h1><ol>{''.join(items)}</ol>", encoding="utf-8")
print("html pages:", len(items))
