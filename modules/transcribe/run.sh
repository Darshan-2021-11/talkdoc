#!/usr/bin/env bash
# transcribe: Whisper, WORKERS files in parallel, THREADS threads each. Skips existing SRTs.
source "$(dirname "$0")/../../lib/common.sh"
WHISPER_CLI="$(td_bin whisper-cli)"
MODEL_FILE="$(td_bin model)"
OUT="$DOC/subtitles"; LOGS="$BATCH/logs"; mkdir -p "$OUT" "$LOGS"
find "$BATCH/audio" -name '*.wav' -print0 | xargs -0 -P "$WORKERS" -I{} bash -c '
  w="$1"; out="$2"; logs="$3"; model="$4"; bin="$5"; threads="$6"; lang="$7"
  s="$(basename "$w" .wav)"
  [ -s "$out/$s.srt" ] && { echo "skip $s"; exit 0; }
  "$bin" -m "$model" -t "$threads" -l "$lang" -osrt -of "$out/$s" "$w" >"$logs/$s.log" 2>&1 \
    && echo "done $s" || echo "FAIL $s (see $logs/$s.log)"
' _ {} "$OUT" "$LOGS" "$MODEL_FILE" "$WHISPER_CLI" "$THREADS" "$LANG_CODE"
