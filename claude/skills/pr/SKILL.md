---
name: pr
description: Create a pull request for the closest jj bookmark of the current workspace
---

## Step 1: Determine the bookmark

Run `jj log -r 'closest_bookmark(@)' -T 'bookmarks' --no-graph`.

If there is no bookmark, stop and tell the user to create one. Never
create a bookmark.

## Step 2: Title and description

Read the change descriptions with
`jj log --no-graph --reversed -r 'trunk()..<bookmark>' -T 'description ++ "\n"'`.

Use a short, capitalized PR title.

If the bookmark contains exactly one change relative to trunk, use only
that change's description paragraph as the PR description. Do not add
headings, test summaries, bullet lists, or thread links. If it contains
multiple changes, write one short paragraph summarizing the changes and
their intended effect.

## Step 3: Labels and milestone

Skip this step if the repository has no `.pr_log.yml`.

Read `.pr_log.yml` before assigning labels. Assign exactly two changelog
labels:

- `scrolled` if the change mainly concerns `entry_types/scrolled`;
  otherwise `core`.
- The single best matching topical label from the second
  `label_headings` group in `.pr_log.yml`.

Assign the latest open version milestone of the upstream repository
(`gh api 'repos/{owner}/{repo}/milestones?state=open' --jq '.[].title'`).

If the latest milestone or the appropriate topical label is ambiguous,
ask before choosing.

## Step 4: Open the pull request

Run:

```
jj pr <bookmark> --title "<title>" --body "<description>" --label <label> --label <label> --milestone "<milestone>"
```

Omit `--label` and `--milestone` if Step 3 was skipped. `jj pr` pushes
the bookmark and opens the prefilled pull request form in the browser.
