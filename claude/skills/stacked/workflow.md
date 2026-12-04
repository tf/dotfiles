# Building the stack

## Before starting: check current state

Run `jj stack` and `jj diff` to understand where you are:

- **If the current change (`@`) is empty:** use it as your first
  working change. Do NOT call `jj new` — you are already on a fresh
  change.
- **If `@` has uncommitted work:** understand what it contains before
  deciding whether to continue in it or start a new change.

## Planning phase (new stack)

Skip this phase in `-e` and `-n` mode — the user already has a stack
and knows where the new work goes.

Before writing code, identify the logical units the feature breaks
into. List them bottom (foundational) to top (depends on things below).
Typical units:

- Migration + model changes + model spec
- Controller / API endpoint + controller spec
- Frontend API client + client tests
- React component + component spec + translations
- Wiring / integration that ties pieces together

Present this breakdown to the user as a numbered list of planned
changes and wait for confirmation before starting. The list does not
need to be perfect — units can be added or adjusted as you go.

## Per-unit workflow

For each unit, in order from bottom to top:

1. **Start a new change:** Check whether `@` is already empty before
   calling `jj new`. Only call `jj new` if the current change
   contains work.
2. **Follow TDD** (use the /tdd skill): write a test → watch it
   fail → implement → green → refactor. Include all artifacts that
   belong to this unit (translations, types, configuration).
3. **Describe the change:** `jj describe -m "<what this unit does>"`.
4. **Sanity-check:** `jj diff -r @` — verify the diff is a coherent,
   self-contained unit.

### Completeness checkpoint

**Do not `jj new` to start the next unit until the current one has:**

- Passing tests covering its behavior
- All related artifacts (translations, types, etc.)
- A meaningful description via `jj describe`

If you find yourself wanting to move on without tests "to come back
later" — stop. Write them now, in this change.

## Finishing up

When all units are complete, call `jj new` on the tip of the stack
so the user is left on a fresh empty change. This keeps the completed
stack clean and ready for review.

If any changes were added to the stack during this run, call `jj tug`
to move the bookmark forward to the closest non-empty, described
change. Skip this step if no new changes were added (e.g. edit mode
that only amended existing changes without creating new ones).

## Fixing a previous change

When you realize something in an earlier change needs adjustment:

### Via jj edit (preferred for small fixes)

```
jj stack                    # find the change ID (e.g. xulqrvzr)
jj edit xulqrvzr            # switch to that change
# make the fix — it goes directly into that change
# descendants are automatically rebased by jj
jj new <tip-change-id>      # return to the stack tip to continue
```

### Via jj squash (move misplaced work)

If something ended up in the wrong change, move it:

```
jj squash --into <target-change-id> path/to/file
```

This moves only the specified file's diff from the current change
into the target. Descendants are automatically rebased.

## Checking the stack

Run `jj stack` periodically. Verify:

- Each change has a description
- The stack reads as a logical progression
- No change is doing two unrelated things

If a change grew too large or mixes concerns, use `jj split` to
break it apart.

## Anti-patterns

- **Horizontal slicing** — all tests in one change, all implementation
  in another. Each change must be a vertical unit.
- **Kitchen-sink changes** — unrelated modifications lumped together.
