#!/usr/bin/env bash
# Pipeline: list -> download -> audio -> verify. First setup, or new talks in the playlist.
set -e; source "$(dirname "$0")/../lib/common.sh"; M="$TD_ROOT/modules"
"$M/fetch/list.sh"; "$M/fetch/download.sh"; "$M/audio/run.sh"; "$M/verify/run.sh"
