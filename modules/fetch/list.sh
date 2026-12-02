#!/usr/bin/env bash
# fetch/list: playlist entries, metadata only (nothing downloaded).
source "$(dirname "$0")/../../lib/common.sh"
[ -n "$PLAYLIST_URL" ] || die "set PLAYLIST_URL in talkdoc.conf or env"
YTDLP="$(td_bin yt-dlp)"
mkdir -p "$BATCH"
"$YTDLP" --flat-playlist --print "%(playlist_index)02d | %(id)s | %(title)s | %(duration)s" "$PLAYLIST_URL" | tee "$BATCH/playlist.txt"
