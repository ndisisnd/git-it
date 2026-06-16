---
step: 9
title: Gate and clean up branch
---

## Description

Gate branch cleanup (delete, archive, or keep) with user confirmation.

## Inputs

- `branch_name`: From Step 1

## User Gate

Ask via AskUserQuestion: `"Clean up <branch_name> now that it's merged?"` 
- Options: **Delete** / **Archive** / **Keep**

## Logic

### Delete (standard for routine squash-merged feature branch)

1. Run: `git branch -d <branch_name>`
2. Run: `git push origin --delete <branch_name>`

**Note**: After a `--squash` merge, git cannot detect the merge, so `git branch -d` may report *"not fully merged"* — the content is already on main via the PR. If this occurs:
   - Re-run as: `git branch -D <branch_name>` (force delete)
   - Continue

### Archive (preserve history for long-lived or notable branches)

1. Run: `git tag archive/<branch_name> <branch_name>`
2. Run: `git push origin archive/<branch_name>`
3. Delete local and remote branch refs (as in Delete case above)
4. Note: The work stays reachable via the `archive/<branch_name>` tag

### Keep (leave the branch untouched)

- No action taken

## Confirmation Message

Print one-line confirmation of the chosen action and final state:
- `"Done. Now on main. Branch <branch_name> <deleted/archived as archive/<branch_name>/kept>."`

## Error Handling Exception

Non-zero exit from `git branch -d` when trying to delete after a `--squash` merge is expected. Re-run with `-D` (force) and continue.

## Outputs

- `branch_cleaned`: Branch deleted, archived, or kept (string: "deleted" | "archived" | "kept")

## Progress

Emit: `Step 9/9 — Gate and clean up branch`
