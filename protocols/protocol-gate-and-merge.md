---
step: 7
title: Gate and merge
---

## Description

Gate the merge with user confirmation and execute the merge.

## Inputs

- `pr_number`: From Step 5

## User Gate

Ask via AskUserQuestion: `"Merge PR #<pr_number> into main?"` 
- Options: **Merge** / **Open in browser** / **Cancel**

## Logic

1. **Open in browser**:
   - Run: `gh pr view <pr_number> --web`
   - Re-ask this gate

2. **Cancel**:
   - Terminate

3. **Merge**:
   - Run: `gh pr merge <pr_number> --squash`
   - Possible errors (report and stop per error-handling rule):
     - Branch protection
     - Failing/pending checks
     - Merge conflicts

## Error Handling

On non-zero exit:
- STOP. Do not proceed to next step.
- Print: `Step 7 failed: <command>`
- Capture and print stderr
- Plain-language causes:
  - *branch protection blocked the merge*
  - *required checks still failing/pending*
  - *merge conflict*

## Outputs

- `pr_merged`: PR successfully merged (boolean)

## Progress

Emit: `Step 7/9 — Gate and merge`
