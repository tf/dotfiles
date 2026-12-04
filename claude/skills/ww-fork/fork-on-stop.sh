#!/bin/bash
set -euo pipefail

input=$(cat)
session_id=$(jq -r .session_id <<< "$input")
cwd=$(jq -r .cwd <<< "$input")
marker="$HOME/.claude/pending-forks/$session_id"

[ -f "$marker" ] || exit 0

workspace=$(head -n1 "$marker")
lisp=$(printf '(ww-fork-claude-vterm "%s" "%s" "%s")' "$session_id" "$cwd" "$workspace")
buffer=$(emacsclient -e "$lisp" | tr -d '"')
rm "$marker"

jq -n --arg msg "Forked into $buffer" '{systemMessage: $msg}'
