#!/usr/bin/env python3
"""transcribe/check: quality per SRT. Unique-line ratio below 0.80 suggests a Whisper repeat loop. Stdlib only.
Usage: check.py <batch-dir>"""
import sys
from pathlib import Path
doc = Path(sys.argv[1]) / "video-doc" / "subtitles"
bad = 0
for srt in sorted(doc.glob("*.srt")):
    lines = []
    for block in srt.read_text(encoding="utf-8").split("\n\n"):
        parts = block.strip().splitlines()
        if len(parts) >= 3:
            lines.append(" ".join(parts[2:]).strip())
    total, uniq = len(lines), len(set(lines))
    ratio = uniq / total if total else 0
    flag = "" if ratio >= 0.80 else "  <-- LOW: rerun with MODEL=large-v3"
    bad += bool(flag)
    print(f"{srt.name}: {uniq}/{total} ({ratio:.0%}){flag}")
print(f"low-quality: {bad}")
