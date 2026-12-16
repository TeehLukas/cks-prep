#!/usr/bin/env bash
# Usage: ./scripts/cleanup-question.sh 15   (reverts control-plane changes of a lab)
set -uo pipefail
source "$(dirname "$0")/common.sh"
[ $# -ge 1 ] || { echo "Usage: $0 <number|folder>"; exit 1; }
Q=$(resolve_question "$1")
if [ -f "$Q/Cleanup.bash" ]; then bash "$Q/Cleanup.bash"; else echo "Nothing to clean up for $(basename "$Q")"; fi
