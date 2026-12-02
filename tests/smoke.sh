#!/usr/bin/env bash
# Smoke test: runs the offline steps (audio, transcribe, check, frames, align, docs, html) on a tiny generated talk.
# No YouTube access needed. Missing cache tools are installed; first run downloads MODEL (default base, ~140 MB).
# Usage: tests/smoke.sh          KEEP=1 keeps the temp batch dir.   MODEL=medium uses the default model.
set -euo pipefail
TD_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
cleanup() { if [ -z "${KEEP:-}" ]; then rm -rf "$TMP"; else echo "kept: $TMP"; fi; }
trap cleanup EXIT

export BATCH="$TMP/batch" MODEL="${MODEL:-base}" LANG_CODE=en WORKERS=1 THREADS=4
mkdir -p "$BATCH"
source "$TD_ROOT/lib/common.sh"          # resolves cache tools; BATCH/DOC come from the env above
M="$TD_ROOT/modules"

fail()  { echo "SMOKE FAIL: $*" >&2; exit 1; }
check() { [ "$1" ] || fail "$2"; echo "ok   $2"; }

# 1. Input: 8 s red slide, 8 s blue slide, speech from whisper.cpp's public-domain sample.
JFK="$TD_CACHE/src/whisper.cpp/samples/jfk.wav"
if [ ! -s "$JFK" ]; then JFK="$TMP/jfk.wav"; curl -fsSL -o "$JFK" https://github.com/ggerganov/whisper.cpp/raw/master/samples/jfk.wav; fi
FFMPEG="$(td_bin ffmpeg)"
"$FFMPEG" -v error -y -f lavfi -i color=red:s=640x360:d=8 -f lavfi -i color=blue:s=640x360:d=8 -i "$JFK" \
  -filter_complex "[0:v][1:v]concat=n=2:v=1:a=0[v]" -map "[v]" -map 2:a -shortest \
  -c:v mpeg4 -q:v 5 -c:a aac "$BATCH/01-smoke-talk.mp4"
check "$(test -s "$BATCH/01-smoke-talk.mp4" && echo y)" "generated input video"

# 2. Pipeline steps, in order.
run() { local name="$1"; shift; "$@" >"$TMP/$name.log" 2>&1 || { cat "$TMP/$name.log"; fail "$name step"; }; }
run audio      "$M/audio/run.sh"
run transcribe "$M/transcribe/run.sh"
run check      python3 "$M/transcribe/check.py" "$BATCH"
run frames     "$M/frames/run.sh"
run align      "$M/align/run.sh"
run docs       "$(td_bin python)" "$M/docs/build_md.py" "$BATCH"
run html       "$(td_bin python)" "$M/docs/build_html.py" "$BATCH"

# 3. Assertions on the outputs.
STEM="01-smoke-talk"
check "$(test -s "$BATCH/audio/$STEM.wav" && echo y)"                                    "audio wav written"
check "$(grep -q -- '-->' "$DOC/subtitles/$STEM.srt" 2>/dev/null && echo y)"            "srt has timestamped segments"
n=$(ls "$DOC/videos/$STEM/frames/"*.jpg 2>/dev/null | wc -l)
check "$([ "$n" -ge 1 ] && echo y)"                                                      "slide frames >= 1 (got $n; scene detect skips the t=0 slide)"
check "$(test -s "$DOC/videos/$STEM/raw_segments.json" && echo y)"                       "raw_segments.json written"
check "$(grep -q '!\[slide\]' "$DOC/videos/$STEM/video-doc.md" 2>/dev/null && echo y)"  "video-doc.md has slide images"
check "$(grep -q '<img' "$DOC/videos/$STEM/video-doc.html" 2>/dev/null && echo y)"       "video-doc.html has slide images"
check "$(test -s "$DOC/index.html" && echo y)"                                            "index.html written"

echo "SMOKE PASS"
