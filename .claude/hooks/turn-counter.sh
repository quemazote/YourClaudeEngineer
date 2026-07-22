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

THRESHOLD=${CLAUDE_TURN_THRESHOLD:-30}
SESSION_FILE="${TMPDIR:-/tmp}/ctg-turns-${SESSION_ID}"
CURRENT=$(( $(cat "$SESSION_FILE" 2>/dev/null || echo 0) + 1 ))
echo "$CURRENT" > "$SESSION_FILE"
say "Turn: $CURRENT"

if [ "$CURRENT" -eq "$THRESHOLD" ]; then
  info "TOKEN GUARD: Turn ${CURRENT} reached. Run /compact before your next task."
fi
if [ "$CURRENT" -gt "$(($THRESHOLD + 5))" ]; then
  info "TOKEN GUARD: Turn ${CURRENT} — context filling up. Run /compact NOW."
fi

echo "$CURRENT"
