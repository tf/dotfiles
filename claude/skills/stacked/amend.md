# Existing-stack modes (`-e`, `-n`)

Both modes start from a stack that already exists. Run `jj stack` and
`jj log` to understand the existing changes before doing anything.
Skip the planning phase in `workflow.md` and go straight to the
per-unit workflow.

For the mechanics of amending an existing change, use the recipes in
`workflow.md` under "Fixing a previous change".

## Edit mode (`-e`)

Amend the existing changes rather than extending the stack: squash
new work into the change it belongs to.

If you find that some of the new work does not belong in any existing
change and should be a separate new change, **ask the user first**
before creating it. Explain which pieces you think belong together
and why they do not fit the existing changes.

## New-on-top mode (`-n`)

Extend the stack: create a new change on the current stack tip and
land most of the implementation there.

- If something in an earlier change needs a small fix to support the
  new work, amend that change, then return to the new change to
  continue.
- If the new work naturally breaks into multiple units, you may
  create additional changes on top — follow the normal per-unit
  workflow for those.
