#!/usr/bin/env bash
# Pipeline: transcribe all audio in parallel, then quality check.
set -e; source "$(dirname "$0")/../lib/common.sh"; M="$TD_ROOT/modules"
"$M/transcribe/run.sh"; python3 "$M/transcribe/check.py" "$BATCH"
