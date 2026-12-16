#!/usr/bin/env bash
# resolve "5", "05" or "Question-05-..." to a question directory
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
resolve_question() {
  local arg="$1" d
  if [ -d "$arg" ]; then (cd "$arg" && pwd); return; fi
  if [ -d "$REPO_ROOT/$arg" ]; then echo "$REPO_ROOT/$arg"; return; fi
  if [[ "$arg" =~ ^[0-9]+$ ]]; then
    d=$(ls -d "$REPO_ROOT"/Question-"$(printf '%02d' "$((10#$arg))")"-* 2>/dev/null | head -1)
    [ -n "$d" ] && { echo "$d"; return; }
  fi
  echo "Question '$arg' not found. Available:" >&2
  for d in "$REPO_ROOT"/Question-*; do basename "$d" >&2; done
  exit 1
}
