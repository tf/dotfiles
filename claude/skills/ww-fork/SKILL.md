---
name: ww-fork
description: Fork the current Claude session into an existing jj workspace in a new Emacs vterm buffer once the current turn ends
argument-hint: "<workspace>"
hooks:
  Stop:
    - hooks:
        - type: command
          command: "~/.claude/skills/ww-fork/fork-on-stop.sh"
          once: true
---

Fork this session into the jj workspace `$ARGUMENTS` once this turn ends.

1. If no workspace name was given, list the directories in `<repo>-workspaces/` and ask the user which one to use.
2. Run exactly this command, substituting the workspace name:

   ```
   mkdir -p ~/.claude/pending-forks && echo "<workspace>" > ~/.claude/pending-forks/$CLAUDE_CODE_SESSION_ID
   ```

3. Tell the user the fork will open as a vterm buffer when this turn ends. If you were invoked as part of a larger task, finish that task first; the fork then includes it.
