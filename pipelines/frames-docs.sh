#!/usr/bin/env bash
# Pipeline: frames -> align -> docs -> html -> verify. Needs transcripts.
set -e; source "$(dirname "$0")/../lib/common.sh"; M="$TD_ROOT/modules"
"$M/frames/run.sh"; "$M/align/run.sh"
"$(td_bin python)" "$M/docs/build_md.py" "$BATCH"; "$(td_bin python)" "$M/docs/build_html.py" "$BATCH"
"$M/verify/run.sh"
