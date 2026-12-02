#!/usr/bin/env bash
# Pipeline: everything, playlist to HTML. Each step skips finished work, so re-running after a failure is safe.
# Excludes the optional steps: fetch/captions and prompt (LLM cleanup).
set -e; source "$(dirname "$0")/../lib/common.sh"; M="$TD_ROOT/modules"
"$M/fetch/list.sh"; "$M/fetch/download.sh"; "$M/audio/run.sh"; "$M/transcribe/run.sh"
python3 "$M/transcribe/check.py" "$BATCH"
"$M/frames/run.sh"; "$M/align/run.sh"
"$(td_bin python)" "$M/docs/build_md.py" "$BATCH"; "$(td_bin python)" "$M/docs/build_html.py" "$BATCH"
"$M/verify/run.sh"
