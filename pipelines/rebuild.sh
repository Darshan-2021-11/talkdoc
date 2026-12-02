#!/usr/bin/env bash
# Pipeline: align -> docs -> html -> verify. No downloads, no transcription.
set -e; source "$(dirname "$0")/../lib/common.sh"; M="$TD_ROOT/modules"
"$M/align/run.sh"
"$(td_bin python)" "$M/docs/build_md.py" "$BATCH"; "$(td_bin python)" "$M/docs/build_html.py" "$BATCH"
"$M/verify/run.sh"
