#!/bin/bash
cd "$CLAUDE_PROJECT_DIR" || exit 2
input=$(cat)

base=$(git merge-base HEAD origin/HEAD 2>/dev/null || git rev-parse HEAD 2>/dev/null)
if [ -z "$(git status --porcelain 2>/dev/null)" ] && git diff --quiet "$base" HEAD 2>/dev/null; then
  exit 0
fi

session=$(printf '%s' "$input" | sed -n 's/.*"session_id"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
tries_file="${TMPDIR:-/tmp}/claude-stop-check-${session:-default}"
tries=$(cat "$tries_file" 2>/dev/null || echo 0)
if [ "$tries" -ge 3 ]; then
  rm -f "$tries_file"
  exit 0
fi

if bash scripts/check.sh >&2; then
  rm -f "$tries_file"
  exit 0
fi

echo $((tries + 1)) > "$tries_file"
echo "Checks failed: fix them, or say plainly why they cannot pass" >&2
exit 2
