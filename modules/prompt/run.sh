#!/usr/bin/env bash
# prompt: print slidoc's LLM-cleanup prompts (optional; template is in Chinese).
source "$(dirname "$0")/../../lib/common.sh"
SLIDOC="$(td_bin slidoc)"
"$SLIDOC" prompt "$DOC"
