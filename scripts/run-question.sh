#!/usr/bin/env bash
# Usage: ./scripts/run-question.sh 5      (or the folder name)
set -euo pipefail
source "$(dirname "$0")/common.sh"
[ $# -ge 1 ] || { echo "Usage: $0 <number|folder>"; exit 1; }
Q=$(resolve_question "$1")
echo "==> Running lab setup for $(basename "$Q")"
bash "$Q/LabSetUp.bash"
echo
echo "==> Question"
cat "$Q/Questions.bash"
echo
echo "Check your work: ./scripts/verify-question.sh $1"
echo "Solution:        cat \"$(basename "$Q")/SolutionNotes.bash\""
