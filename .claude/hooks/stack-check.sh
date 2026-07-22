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
FILE=$(printf '%s' "$PAYLOAD" | node -e \
  "let d='';process.stdin.on('data',c=>d+=c).on('end',()=>{try{process.stdout.write(JSON.parse(d).tool_input?.file_path||'')}catch{}})" 2>/dev/null)

[ -z "$FILE" ] && exit 0
BASENAME=$(basename "$FILE")
say "Checking: $BASENAME"

# Pattern-matched (globs) so variants are caught: requirements-dev.txt,
# Dockerfile.prod, docker-compose.prod.yml, svelte.config.ts, tsconfig.app.json…
# Lock files (package-lock.json, uv.lock, Cargo.lock, go.sum) are intentionally
# excluded — they churn on every install and would make this hook noisy.
RESULT="clean"
case "$BASENAME" in
  # Dependencies / packaging
  package.json|requirements*.txt|pyproject.toml|Pipfile|Cargo.toml|go.mod|setup.py|setup.cfg|environment.yml) RESULT="stack-change" ;;
  # Containers / build
  Dockerfile|Dockerfile.*|docker-compose*.yml|docker-compose*.yaml|Makefile) RESULT="stack-change" ;;
  # Framework / build configs
  next.config.*|vite.config.*|svelte.config.*|tailwind.config.*|postcss.config.*|tsconfig*.json) RESULT="stack-change" ;;
  # Runtime version pins
  .nvmrc|.python-version|.tool-versions) RESULT="stack-change" ;;
  # Env template
  .env.example) RESULT="stack-change" ;;
esac

# CI pipeline changes (matched on path, not basename)
case "$FILE" in
  */.github/workflows/*) RESULT="stack-change" ;;
esac

if [ "$RESULT" = "stack-change" ]; then
  info "STACK CHANGE: $BASENAME modified — update README.md and .claude/rules/stack.md"
fi

echo "$RESULT"
