#!/usr/bin/env bash
# fetch/download: videos. Android client + format 18 (360p muxed) first; resumable via archive file.
source "$(dirname "$0")/../../lib/common.sh"
[ -n "$PLAYLIST_URL" ] || die "set PLAYLIST_URL in talkdoc.conf or env"
YTDLP="$(td_bin yt-dlp)"
mkdir -p "$BATCH"
ARGS=(--extractor-args "youtube:player_client=android" --yes-playlist
      --download-archive "$BATCH/.archive.txt" --sleep-requests 1 --sleep-interval 2 --retries 10
      -f "18/bv*[height<=$HEIGHT]+ba/b" --merge-output-format mp4
      -o "$BATCH/%(playlist_index)02d-%(title).60B.%(ext)s")
# The Android client skips cookies; only add them when configured.
[ -n "$COOKIES_BROWSER" ] && ARGS+=(--cookies-from-browser "$COOKIES_BROWSER")
"$YTDLP" "${ARGS[@]}" "$PLAYLIST_URL"
