---
step: 5
title: Reconcile PR
---

## Description

Detect existing PR or create a new one for this branch.

## Inputs

- `branch_name`: From Step 1

## Commands

- `gh pr list --head <branch_name> --state all --json number,state,url,title`

## Logic

After running the command, evaluate the result:

1. **Open PR exists**: Reuse it
   - Print: PR URL
   - Produce: `pr_number` and `pr_url`

2. **Only merged/closed PR exists**: 
   - Report: `"PR #N for this branch is already <state>."`
   - Ask via AskUserQuestion: `"Create a new PR from <branch> to main?"` 
     - Options: **Create** / **Cancel**
   - On **Cancel**: Terminate
   - On **Create**: Run `gh pr create --base main --head <branch_name>`
   - Print returned URL

3. **No PR exists**:
   - Ask via AskUserQuestion: `"Create a PR from <branch> to main?"` 
     - Options: **Create** / **Cancel**
   - On **Cancel**: Terminate
   - On **Create**: Run `gh pr create --base main --head <branch_name>`
   - Print returned URL

## Error Handling Exception

Non-zero exit from `gh pr list`/`gh pr view` means "no PR yet", not an error. Handle inline as branch with no PR (case 3).

## Outputs

- `pr_number`: Pull request number (integer)
- `pr_url`: Pull request URL (string)

## Progress

Emit: `Step 5/9 — Reconcile PR`
