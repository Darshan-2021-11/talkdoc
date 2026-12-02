#!/usr/bin/env bash
# Shared setup for talkdoc. Sourced by modules, pipelines and the dispatcher. Not run directly.
TD_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$TD_ROOT/talkdoc.conf"
: "${XDG_CACHE_HOME:=$HOME/.cache}"
: "${TD_CACHE:=$XDG_CACHE_HOME/talkdoc}"
export TD_ROOT TD_CACHE
export PATH="$TD_CACHE/venv/bin:$TD_CACHE/bin:$PATH"

die() { echo "talkdoc: $*" >&2; exit 1; }

# td_bin <name>: print the path of a dependency.
# Order: talkdoc cache -> system PATH -> install into the cache (lib/deps.sh), then retry.
td_bin() {
  local name="$1" installer="" cand=()
  case "$name" in
    yt-dlp)      installer=venv;    cand=("$TD_CACHE/venv/bin/yt-dlp" "$(command -v yt-dlp || true)") ;;
    slidoc)      installer=venv;    cand=("$TD_CACHE/venv/bin/slidoc") ;;
    python)      installer=venv;    cand=("$TD_CACHE/venv/bin/python") ;;
    ffmpeg)      installer=ffmpeg;  cand=("$TD_CACHE/bin/ffmpeg" "$(command -v ffmpeg || true)") ;;
    whisper-cli) installer=whisper; cand=("$TD_CACHE/bin/whisper-cli" "$(command -v whisper-cli || true)") ;;
    model)       installer=model;   cand=("$TD_CACHE/models/ggml-$MODEL.bin" "$HOME/.cache/whisper/ggml-$MODEL.bin") ;;
    *) die "unknown dependency: $name" ;;
  esac
  local c
  for c in "${cand[@]}"; do [ -n "$c" ] && [ -e "$c" ] && { echo "$c"; return 0; }; done
  "$TD_ROOT/lib/deps.sh" "$installer" >&2
  for c in "${cand[@]}"; do [ -n "$c" ] && [ -e "$c" ] && { echo "$c"; return 0; }; done
  die "cannot resolve '$name' (installer: $installer)"
}

# Batch-derived paths. Computed after BATCH is final.
DOC="$BATCH/video-doc"
