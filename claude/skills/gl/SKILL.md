---
name: gl
description: Create a GitLab issue in pageflow/issues describing the work started in the current session and add a -gl-<id> suffix to the closest jj bookmark, or, when run in the main repo root, set up a <name>-gl-<id> ww workspace and start a fresh session there, briefed with a handoff when the first argument is handoff, or a fork of this session when it is fork. Pass -t for triage mode, which only creates the issue. Pass #<id> to start work on an existing issue instead of creating one. Pass -f <freshdesk-ticket-url> [context] to add a follow-up reminder to the issue.
argument-hint: "[handoff | fork] [-t | #id] [-r revision] [-f freshdesk-ticket-url [context]]"
---

Arguments: $ARGUMENTS

If the arguments contain `-t`, run in **triage mode**: do Steps 2 and 3 only and leave every bookmark untouched.

If the arguments contain `#<id>` (or a bare issue number), **start an existing issue** as described in the section of that name instead of Steps 1–5.

Outside triage mode, check whether the session runs in the **main repo root** of a repository with ww workspaces: `jj root` succeeds and the name of its parent directory does not end in `-workspaces`. Then do not touch bookmarks there. Instead, after the issue exists, **set up a workspace** as described in the section of that name, which replaces Steps 1 and 4 and step 4 of starting an existing issue. Assume the session so far did not change files in the main repo root. An optional first argument `handoff` or `fork` chooses how work continues in the workspace; without it, a fresh session starts there and waits for the user's first prompt.

If the arguments contain `-f <url>` with a Freshdesk ticket URL (`https://pageflow.freshdesk.com/a/tickets/<ticket-id>`), end the issue description with a separate follow-up paragraph. Any text after the URL is context for the follow-up, such as what to tell the customer; rephrase it into the paragraph:

```
Follow up on Freshdesk ticket [#<ticket-id>](<url>).
```

```
Follow up on Freshdesk ticket [#<ticket-id>](<url>): <context>.
```

The Pageflow Board agent drafts the reply to the customer from this paragraph once the issue is deployed, so keep what the user said to tell the customer. If the user pasted text from the ticket into the session or the arguments, add it below the paragraph as a blockquote, word for word, so the draft can answer it. Leave out greetings, signatures and contact details. Never quote ticket text the user did not paste.

## Step 1: Check the closest bookmark

Run `jj log -r 'closest_bookmark(@)' -T 'bookmarks' --no-graph` and take the first name, stripping a trailing `*` or `@<remote>`.

Decide what to do before creating the issue, so nothing has to be undone later:

- **Bookmark without a `-gl-<n>` suffix**: plan to rename it to `<bookmark>-gl-<id>`. No question needed.
- **Bookmark already ending in `-gl-<n>`**: warn that it already refers to GL-<n>, which will not match the new issue. Use AskUserQuestion to offer:
  - If `-f` was given: add the follow-up line to issue <n> instead of creating a new issue (Recommended). Append it to the existing description: read it with `glab issue view <n> -R pageflow/issues -F json | jq -r .description`, then write it back with `glab issue update <n> -R pageflow/issues --description "<description>"`. Skip Steps 2–4.
  - Create a new bookmark `<suggested-name>-gl-<id>` at `closest_pushable(@)`
  - Only create the issue, leave bookmarks alone
- **Bookmark is `master` (or `main`), or there is no bookmark**: warn about it and use AskUserQuestion to offer the same two options.

Suggest new bookmark names as short lowercase kebab-case derived from the session's work (e.g. `fix-upload-timeout`), and let the user adjust the name through the question's "Other" option.

## Step 2: Draft the issue

From the work started in this session, write:

- **Title**: a single emoji that captures the topic (e.g. 🐛 for a bug, 💬 for comments, 📚 for fragment libraries), a space, then a short summary in the imperative, like a commit subject.
- **Description**: two to five sentences in plain Markdown, stating the problem or goal and the approach taken so far. No headings, no task lists, no mention of Claude or the session.
- **Labels**: one per place the work has to happen, judged from the work itself rather than only the current directory:
  - `pageflow`: the pageflow gem (`~/code/pageflow`) or its plugin gems (`~/code/pageflow-*`)
  - `hosted`: `~/code/hosted_pageflow`
  - `faq`: the help center articles in `~/code/pageflow_freshdesk_faqs`

  Outside triage mode, also add `Started`, which puts the issue in the board's Started column.
- **Milestone**: list the active milestones with `glab api 'projects/pageflow%2Fissues/milestones?state=active&per_page=100' | jq -r '.[] | "\(.title): \(.description // "")"'`. Pick one only if the work clearly belongs to it; otherwise leave the milestone out.

## Step 3: Create the issue

```
glab issue create -R pageflow/issues --title "<title>" --description "<description>" --label "<labels, comma-separated>" [--milestone "<milestone title>"] --yes
```

Take the issue id from the URL glab prints (`.../-/issues/<id>`).

## Step 4: Update the bookmark

xSkip this step in triage mode or when the user chose to leave bookmarks alone.

- Rename: `jj bookmark rename <bookmark> <bookmark>-gl-<id>`. If the old bookmark was already pushed (`jj bookmark list <bookmark> --all-remotes` shows an `@origin` entry), tell the user the old remote branch still exists and needs deleting separately.
- New bookmark: `jj bookmark create <name>-gl-<id> -r 'closest_pushable(@)'`.

## Step 5: Report

Print the issue URL, the labels, the assigned milestone if any, and, if changed, the bookmark name.

## Set up a workspace

1. Name the workspace `<name>-gl-<id>`, with `<name>` short lowercase kebab-case derived from the session's work, or from the issue title when the session has no work yet.
2. Create the workspace and its bookmark without the slow post-add commands, based on the revision given with `-r <revision>` in the arguments, or on master otherwise: `ww add --no-setup -r <revision> <name>-gl-<id>`.
3. Run the post-add commands in an Emacs buffer next to the forked session. The buffer closes itself when setup succeeds and stays open with the error when it fails:

   ```
   emacsclient -e "(ww-setup-vterm \"$PWD\" \"<name>-gl-<id>\")"
   ```

4. Continue in the workspace, as the first argument chose:
   - None: start a fresh session there without a prompt:

     ```
     emacsclient -e "(ww-claude-vterm \"$PWD\" \"<name>-gl-<id>\")"
     ```

   - `handoff`: invoke the `ww-handoff` skill with `<name>-gl-<id>` as argument. It starts a fresh session there, briefed with what this session found.
   - `fork`: invoke the `ww-fork` skill with `<name>-gl-<id>` as argument. It forks this session into the workspace when this turn ends.
5. Report the issue URL, its labels and milestone, the workspace's full path and the buffer names. The session in the workspace works on the issue; the session in the main repo root stops here.

If `emacsclient` fails in step 3, for example because no Emacs server runs, tell the user to run `ww setup <name>-gl-<id>` themselves. Without a first argument, tell the user to start `claude` in the workspace. `ww-fork` retries the fork at the end of each turn until Emacs is reachable; for `ww-handoff`, tell the user to start the session later with `claude "$(cat ~/.claude/handoffs/<name>-gl-<id>.md)"` in the workspace.

## Start an existing issue

1. Read the issue: `glab issue view <id> -R pageflow/issues -F json | jq '{title, state, labels, description}'`. If it is closed, stop and say so. If it is labeled `Deployed`, warn that work on it was already deployed and use AskUserQuestion to confirm moving it back to Started.
2. Label it Started: `glab issue update <id> -R pageflow/issues --label Started --unlabel Stalled,Deployed`.
3. If `-f` was given, append the follow-up paragraph (and any pasted quotes) to the description: write the description from step 1 back with `glab issue update <id> -R pageflow/issues --description "<description>"`.
4. In the main repo root, set up a workspace instead. Otherwise set up the bookmark, checked as in Step 1:
   - **Bookmark without a `-gl-<n>` suffix**: rename it to `<bookmark>-gl-<id>` as in Step 4.
   - **Bookmark already ending in `-gl-<id>`**: nothing to do.
   - **Bookmark ending in another `-gl-<n>`, `master` (or `main`), or no bookmark**: warn and use AskUserQuestion to offer creating a new bookmark `<name>-gl-<id>` at `closest_pushable(@)` (Recommended) or leaving bookmarks alone. Derive the suggested name from the issue title when the session has no work yet.
5. Report the issue URL and title, its labels and, if changed, the bookmark name.
