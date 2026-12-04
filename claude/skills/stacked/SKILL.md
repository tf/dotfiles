---
name: stacked
description: >
  Develop features as a stack of JJ changes where each change is a
  self-contained reviewable unit with implementation, tests, and
  related artifacts. Use when implementing medium-sized features that
  touch multiple layers. Composes with /tdd.
allowed-tools:
  - Read
  - Bash(jj new:*)
  - Bash(jj describe:*)
  - Bash(jj edit:*)
  - Bash(jj resolve:*)
  - Bash(jj squash:*)
  - Bash(jj split:*)
  - Bash(jj stack:*)
  - Bash(jj tug:*)
---

# Stacked Changes Development

Arguments: $ARGUMENTS

These rules hold in every mode:

- **One cohesive unit per change** — an implementation together with
  its tests and related artifacts (translations, configuration), so
  the reviewer reads one logical unit instead of a large combined
  diff.
- **A change is not done until its tests are in it.** Never move on
  from a unit intending to add the tests later.
- **Never** include "Co-Authored-By: Claude" or "Generated with
  Claude Code" trailers in commit messages.

## Dispatch

The mode files live in `/home/tfischbach/.claude/skills/stacked/`.
Parse the flags from $ARGUMENTS and read the matching files before
touching anything else — they hold the instructions to follow.

- `-f` — read `feedback.md`, and nothing else. This mode executes
  nothing, so `workflow.md` and `amend.md` do not apply.
- `-e` — read `workflow.md` and `amend.md`. New work is squashed
  into existing changes.
- `-n` — read `workflow.md` and `amend.md`. New work lands mostly in
  a new change on top of the existing stack.
- No flags — read `workflow.md`. If you presented a feedback-mode
  plan earlier in this conversation, a bare `/stacked` confirms it:
  execute that plan, and read `amend.md` too if any part of it lands
  in an existing change. Otherwise this is a new stack — start with
  the planning phase.
