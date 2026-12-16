#!/usr/bin/env bash
# Usage: ./scripts/verify-question.sh 5
set -uo pipefail
source "$(dirname "$0")/common.sh"
[ $# -ge 1 ] || { echo "Usage: $0 <number|folder>"; exit 1; }
Q=$(resolve_question "$1")
echo "==> Verifying $(basename "$Q")"
bash "$Q/Verify.bash"
