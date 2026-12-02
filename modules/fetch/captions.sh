#!/usr/bin/env bash
# fetch/captions: YouTube captions only (no video). Optional reference; the transcript path uses Whisper.
source "$(dirname "$0")/../../lib/common.sh"
[ -n "$PLAYLIST_URL" ] || die "set PLAYLIST_URL in talkdoc.conf or env"
YTDLP="$(td_bin yt-dlp)"
"$YTDLP" --skip-download --write-auto-sub --sub-format srt --sub-langs "$LANG_CODE" --convert-subs srt \
  --download-archive "$BATCH/.archive-captions.txt" \
  -o "$BATCH/captions/%(playlist_index)02d-%(title).60B.%(ext)s" "$PLAYLIST_URL"
