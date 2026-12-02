#!/usr/bin/env bash
# align: pair frames with transcript time windows -> videos/<stem>/raw_segments.json (slidoc align).
source "$(dirname "$0")/../../lib/common.sh"
SLIDOC="$(td_bin slidoc)"
"$SLIDOC" align "$DOC"
