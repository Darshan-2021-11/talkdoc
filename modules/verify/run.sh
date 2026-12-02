#!/usr/bin/env bash
# verify: count outputs per stage. Read-only; needs no dependencies.
source "$(dirname "$0")/../../lib/common.sh"
shopt -s nullglob
count() { local n=0; for _ in "$@"; do n=$((n+1)); done; echo "$n"; }
frames=0; for d in "$DOC"/videos/*/; do f=("$d"frames/*.jpg); [ -e "${f[0]:-}" ] && frames=$((frames+1)); done
echo "videos (mp4):                $(count "$BATCH"/*.mp4)"
echo "audio (wav):                 $(count "$BATCH"/audio/*.wav)"
echo "transcripts (srt):           $(count "$DOC"/subtitles/*.srt)"
echo "talks with frames:           $frames"
echo "aligned (raw_segments.json): $(count "$DOC"/videos/*/raw_segments.json)"
echo "docs (video-doc.md):         $(count "$DOC"/videos/*/video-doc.md)"
echo "html (video-doc.html):       $(count "$DOC"/videos/*/video-doc.html)"
echo "index.html:                  $([ -f "$DOC/index.html" ] && echo yes || echo no)"
