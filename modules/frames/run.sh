#!/usr/bin/env bash
# frames: slide-change frames per mp4 via slidoc (ffmpeg scene detection).
source "$(dirname "$0")/../../lib/common.sh"
SLIDOC="$(td_bin slidoc)"; td_bin ffmpeg >/dev/null   # slidoc calls ffmpeg from PATH
shopt -s nullglob
for v in "$BATCH"/*.mp4; do
  s="$(basename "$v" .mp4)"
  f=("$DOC/videos/$s/frames/"*.jpg)          # nullglob: empty array when no frames
  if [ -e "${f[0]:-}" ]; then echo "skip $s"; continue; fi
  "$SLIDOC" frames "$v" --out "$DOC/videos/$s" --mode scene --threshold "$SCENE_THRESHOLD" && echo "frames $s"
done
