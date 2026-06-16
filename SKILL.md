---
name: git-it
description: Ships the current branch to main. Reads branch/remote/tree state, refuses on main (pointing to /kermit), detects or opens a PR, reviews it with diff stats and a plain-language synthesis, gates every side effect on confirmation, merges with error reporting, switches to main, and offers to archive or delete the branch. Invoke via /git-it or natural-language phrases like "ship this branch".
model: claude-sonnet-4-6
allowed_tools:
  - Bash
  - AskUserQuestion
---

## Usage

**Invoke**: `/git-it`

- Slash command `/git-it`
- Natural-language: "ship this branch", "open a PR", "merge to main"
- Context: user is on a non-main branch and wants to create, review, or merge a pull request

## Inputs

| Name | Format | Source |
|------|--------|--------|
| branch name | string | `git branch --show-current` |
| remote config | text | `git remote -v` |
| working tree state | porcelain text | `git status --porcelain` |
| existing PR | JSON array | `gh pr list --head <branch> --state all --json number,state,url,title` |
| diff stat | text | `gh pr diff <number> --stat` |
| change set | text + JSON | `gh pr diff <number>`, `gh pr view <number> --json title,body,commits` |
| user gate responses | choice | AskUserQuestion at each gate |

## Outputs

| Name | Format | Destination |
|------|--------|-------------|
| refusal message | one-line text | shown inline (on main / no remote) |
| stash | git stash entry | local stash (conditional, gated) |
| remote branch | pushed branch | origin remote |
| PR URL | URL string | shown inline |
| PR review | diff stats + numbered synthesis | shown inline |
| merged PR | merged commit | main branch on remote |
| error report | command output + plain-language cause | shown inline on any failure |
| terminal state | active branch = main | local git repo |
| archived/deleted branch | tag or removed ref | local + remote (conditional, gated) |

## Error handling (applies to every side-effecting command below)

Every `git` and `gh` command is state-dependent. After each one, check the exit status. On non-zero:
- STOP. Do not run the next side effect.
- Print `Step N failed: <command>` followed by the captured stderr.
- Add a one-line plain-language cause when recognizable: *not authenticated* (`gh auth login`), *push rejected — pull/rebase first*, *branch protection blocked the merge*, *merge conflict*, *required checks still failing/pending*.

Two steps are explicit exceptions and handle their own non-zero exits inline: **Step 5** (a non-zero `gh pr list`/`gh pr view` means "no PR yet", not an error) and **Step 9** (a "not fully merged" delete is expected after a squash merge).

## Progress emission

Emit `Step X/9 — <title>` at the start of each step, unconditionally.

## Step-by-step protocol

**Step 1 — Read state**
Run `git branch --show-current`, `git remote -v`, and `git status --porcelain`. Produce: branch name, remote-present flag, dirty-tree flag.

**Step 2 — Check refusal conditions**
Read the Step 1 snapshot.
- If the branch is `main` (or `master`): print *"You're on `main` — `/git-it` ships a feature branch, not main. To record your work run `/kermit`, then `git push` to publish main directly."* Terminate.
- If no remote is configured: print *"No GitHub remote configured — add one with `git remote add origin <url>` before shipping."* Terminate.
- Otherwise produce: proceed signal.

**Step 3 — Handle dirty tree**
Read the dirty-tree flag. If clean, skip to Step 4. If dirty, warn *"You have uncommitted changes."* and ask via AskUserQuestion *"Stash them before shipping?"* (options: Stash / Cancel). On Cancel, terminate. On Stash, run `git stash`. Produce: stash applied, or skip signal if clean.

**Step 4 — Push branch**
Run `git push -u origin <branch>`. (A rejected push means the remote has commits you don't — pull/rebase first.) Produce: branch pushed to remote.

**Step 5 — Reconcile PR**
Run `gh pr list --head <branch> --state all --json number,state,url,title`.
- If an **open** PR exists, reuse it and print its URL.
- If only a **merged/closed** PR exists, report that (*"PR #N for this branch is already <state>."*) and ask via AskUserQuestion whether to open a new one (Create / Cancel).
- If **none** exists, ask via AskUserQuestion *"Create a PR from `<branch>` to main?"* (Create / Cancel). On Cancel, terminate. On Create, run `gh pr create --base main --head <branch>` and print the returned URL.

Produce: open PR number + URL.

**Step 6 — Review PR**
Run `gh pr diff <number> --stat` to capture files-changed, additions, and deletions. Read the change set via `gh pr diff <number>` and `gh pr view <number> --json title,body,commits`. Print, inline:
- A stats line: *"<N> files changed, +<additions> / −<deletions>."*
- A numbered synthesis of what merging would do to main, derived from the diff and commits — e.g. *"This PR would: (1) add a navbar to the home screen; (2) refactor the pill component; (3) drop the legacy auth shim."*

This step is informational (no gate); it feeds the Step 7 merge decision. Produce: review shown to user.

**Step 7 — Gate and merge**
Ask via AskUserQuestion *"Merge PR #N into main?"* (options: Merge / Open in browser / Cancel).
- **Open in browser** → run `gh pr view <number> --web`, then re-ask this gate.
- **Cancel** → terminate.
- **Merge** → run `gh pr merge <number> --squash`. (Branch protection, failing/pending checks, or merge conflicts surface here as errors — report and stop per the error-handling rule.)

Produce: PR merged.

**Step 8 — Switch to main**
Run `git checkout main && git pull`. Produce: terminal on main, up to date with remote.

**Step 9 — Gate and clean up branch**
Ask via AskUserQuestion *"Clean up `<branch>` now that it's merged?"* with options:
- **Delete** — standard for a routine squash-merged feature branch. Run `git branch -d <branch>`, then `git push origin --delete <branch>`. Note: after a `--squash` merge git cannot detect the merge, so `git branch -d` may report *"not fully merged"* — the content is already on main via the PR, so re-run as `git branch -D <branch>` and continue.
- **Archive** — preserve history for a long-lived or notable branch. Run `git tag archive/<branch> <branch>` and `git push origin archive/<branch>`, then delete the local and remote branch refs as above. The work stays reachable via the `archive/<branch>` tag.
- **Keep** — leave the branch untouched.

Print a one-line confirmation of the chosen action and the final state (*"Done. Now on `main`. Branch `<branch>` <deleted/archived as archive/branch/kept>."*). Produce: branch archived, deleted, or kept.
