#!/usr/bin/env bash
set -euo pipefail

quiet=false
for arg in "$@"; do
  case "$arg" in
    --quiet) quiet=true ;;
  esac
done
say()  { $quiet || echo "$@"; }
info() { echo "$@" >&2; }

PAYLOAD=$(cat)
SESSION_ID=$(printf '%s' "$PAYLOAD" | node -e \
  "let d='';process.stdin.on('data',c=>d+=c).on('end',()=>{try{process.stdout.write(JSON.parse(d).session_id||'')}catch{}})" 2>/dev/null)
[ -z "$SESSION_ID" ] || [ "$SESSION_ID" = "null" ] && SESSION_ID='default'

SOURCE=$(printf '%s' "$PAYLOAD" | node -e \
  "let d='';process.stdin.on('data',c=>d+=c).on('end',()=>{try{process.stdout.write(JSON.parse(d).source||'')}catch{}})" 2>/dev/null)

SESSION_FILE="${TMPDIR:-/tmp}/ctg-turns-${SESSION_ID}"
if [ "$SOURCE" = 'startup' ] || [ "$SOURCE" = 'clear' ]; then
  rm -f "$SESSION_FILE"
  say "Turn counter reset."
fi

echo "ok"
