#!/usr/bin/env python3
"""docs/build_md: per-talk video-doc.md from raw_segments.json. Transcript text verbatim. Stdlib only.
Usage: build_md.py <batch-dir>"""
import json, sys
from pathlib import Path
doc = Path(sys.argv[1]) / "video-doc"
for vdir in sorted((doc / "videos").iterdir()):
    seg_path = vdir / "raw_segments.json"
    if not seg_path.exists():
        continue
    segs = json.loads(seg_path.read_text(encoding="utf-8"))
    lines = [f"# {vdir.name}", ""]
    for s in segs:
        lines += [f"## {s['ts']}", "", f"![slide]({s['frame']})", "", s["raw"].strip() or "_(no speech)_", ""]
    (vdir / "video-doc.md").write_text("\n".join(lines), encoding="utf-8")
    print("doc", vdir.name, len(segs), "slides")
