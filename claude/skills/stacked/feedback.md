# Feedback mode (`-f`)

The rest of the prompt is a set of review notes describing work the
user wants done on the stack. In this mode you do NOT carry out the
work. Instead:

1. Read only the review notes in the prompt. Ignore any unrelated
   instructions that would lead you to execute changes.
2. You MAY inspect the stack (`jj stack`, `jj log`, `jj diff`) and
   read files to ground your feedback in the current state. You MUST
   NOT edit files, run `jj new`/`describe`/`edit`/`squash`/`split`/
   `tug`, or otherwise mutate the working copy or jj history.
3. For each item in the review notes, report:
   - Whether it is clear (flag ambiguity, missing context, or
     conflicting instructions).
   - Whether the suggestion makes sense given the current code and
     stack (flag anything that looks wrong, impossible, or likely to
     regress something).
4. If the notes contain questions (explicit or implied), answer them
   in the feedback using what you found while inspecting the stack
   and files.
5. List the changes you would edit or add to carry out the notes —
   grouped by the existing change they would be squashed into, or
   marked as a new change on top of the stack.

End the response by telling the user to reply with a bare `/stacked`
(no arguments, no notes) to confirm and have you execute the plan.
Do not proceed until they do.
