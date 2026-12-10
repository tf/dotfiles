---
name: ww-handoff
description: Start a fresh Claude session in an existing jj workspace in a new Emacs vterm buffer, briefed with a handoff written from the current session
argument-hint: "<workspace>"
---

Start a fresh Claude session in the jj workspace `$ARGUMENTS` and brief it with a handoff.

1. If no workspace name was given, list the directories in `<repo>-workspaces/` and ask the user which one to use.
2. Run ListAgents to learn this session's name, shown in its first line.
3. Write the handoff to `~/.claude/handoffs/<workspace>.md`. It is the new session's first message and its only source of what happened here, so write it for a colleague who has not seen this conversation:
   - **Goal**: what to achieve, with the issue URL if there is one. For a workspace ending in `-gl-<id>`, add that tooling links the issue from the bookmark name, so commit messages and pull or merge request descriptions need not mention it.
   - **Findings**: what was learned, with file paths, code paths and facts verified so far.
   - **Ruled out**: approaches or causes already rejected, and why.
   - **Decisions**: preferences and constraints the user stated.
   - **Next steps** and open questions.
   - A closing line: "The session that wrote this handoff runs in `<this session's directory>` as `<this session's name>`. Ask it with SendMessage when something is missing."

   Be concrete and leave out how this session went, skills, and how the handoff works.
4. Run exactly this command, substituting the workspace name (keep the escaped quotes):

   ```
   emacsclient -e "(ww-handoff-claude-vterm \"$PWD\" \"<workspace>\" \"$HOME/.claude/handoffs/<workspace>.md\")"
   ```

5. Report the buffer name that emacsclient printed.
