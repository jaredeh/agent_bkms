#!/usr/bin/env bash
# PreToolUse on Bash: ROADMAP.md is a local queue and docs/reports/ is
# local review material; neither goes into git. Refuse a `git add` that
# names either or forces it past .gitignore.
set -u
input=$(cat)
command -v jq >/dev/null 2>&1 || exit 0
cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // ""')
case "$cmd" in
  *git*add*) ;;
  *) exit 0 ;;
esac
# Only the arguments of a `git add` itself count, not a commit message or
# other text in the same command: split on shell separators and newlines,
# keep the pieces that are a `git add` (optionally `git -C <dir> add`).
adds=$(printf '%s\n' "$cmd" | tr ';&|' '\n\n\n' |
  grep -E '^[[:space:]]*git([[:space:]]+-C[[:space:]]+[^[:space:]]+)?[[:space:]]+add([[:space:]]|$)' || true)
[ -n "$adds" ] || exit 0
if printf '%s' "$adds" | grep -Eq '(^|[[:space:]/])ROADMAP\.md([[:space:]]|$)'; then
  jq -n '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:"orch: ROADMAP.md is a local work queue and is never committed. Leave it out of git add."}}'
  exit 0
fi
if printf '%s' "$adds" | grep -Eq '(^|[[:space:]/])docs/reports(/|[[:space:]]|$)'; then
  jq -n '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:"orch: docs/reports/ holds local step reports for review and is never committed. Leave it out of git add."}}'
fi
exit 0
