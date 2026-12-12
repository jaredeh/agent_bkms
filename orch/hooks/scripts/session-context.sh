#!/usr/bin/env bash
# SessionStart: in a repo that has run `/orch init`, remind the session of
# its role and the state of the queue. Prints nothing elsewhere.
set -u
[ -f .orch.json ] || exit 0
command -v jq >/dev/null 2>&1 || exit 0
project=$(jq -r '.project // "this project"' .orch.json)
gate=$(jq -r '.gate // ""' .orch.json)
steps=0
if [ -f ROADMAP.md ]; then
  steps=$(grep -cE '^### .*\[(todo|impl)\]' ROADMAP.md || true)
fi
finished=0
if [ -f ROADMAP.md ]; then
  # Tranches (## sections) with at least one step, every step struck.
  finished=$(awk '
    function close_t() { if (n > 0 && n == struck) f++ }
    /^## / { close_t(); n = 0; struck = 0; next }
    /^### / { n++; if ($0 ~ /^### ~~/) struck++ }
    END { close_t(); print f + 0 }' ROADMAP.md)
fi
reports=0
xo=""
if [ -d docs/reports ]; then
  reports=$(find docs/reports -maxdepth 1 -name '*.md' | wc -l | tr -d ' ')
  xo=$(ls -1 docs/reports/*-xo-*.md 2>/dev/null | sort | tail -n 1)
fi
extra=""
installed=$(jq -r '.version // ""' "$(dirname "$0")/../../.claude-plugin/plugin.json" 2>/dev/null)
stamp=""
[ -f AGENTS.md ] && stamp=$(sed -n 's/^<!-- orch:begin \([0-9][0-9.]*\).*/\1/p' AGENTS.md | head -n 1)
if [ -n "$installed" ] && [ "$stamp" != "$installed" ]; then
  extra="$extra This repo's orch files are from ${stamp:-an orch before 1.5.0}; orch $installed is installed: suggest /orch update to the user."
fi
[ "$finished" -gt 0 ] && extra="$extra $finished tranche(s) have every step struck: XO removes them."
[ -n "$xo" ] && extra="$extra The newest XO report is $xo: read it first, Hand-over included."
msg="orch is installed for $project. Your default role is XO: a request in chat becomes a ROADMAP.md step, not an edit; delegate to the architect (spawn at once, after showing the prompt) or the foreman (after the user approves the spawn prompt, or at once under /orch run) as a clean-context subagent, and answer directly only when no code change is needed or the user says to just do it. A small change the user asked for (one layer, under about 50 lines, no contract, secret, deploy setting or roadmap work touched) you make yourself after a one-line notice: the small-change lane, /orch explains it. ROADMAP.md has $steps open step(s). docs/reports/ has $reports report(s): reasons, findings and notes live there, not in the roadmap or the LOG.$extra docs/LOG.md is append-only. Gate before commit: ${gate:-none set}. /orch explains the roles; /orch status shows the queue."
jq -n --arg m "$msg" '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:$m}}'
