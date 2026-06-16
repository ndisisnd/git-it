# Changelog

All notable changes to this project will be documented here.

## 2026-06-16

Added the `git-it` skill — a 9-step protocol for shipping a feature branch to main. The skill reads branch, remote, and tree state; refuses on main; handles dirty trees via stash; pushes the branch; reconciles an open, closed, or missing PR; presents a diff review with stats and a plain-language synthesis; gates the merge; switches to main; and offers branch cleanup (archive tag or delete). Every side-effecting command is gated on user confirmation and reports errors with a plain-language cause on failure.

Files added: `SKILL.md`, `.gitignore`.

Added cURL installer (`install.sh`) pointing at `ndisisnd/git-it`, three step-level protocol files for PR reconciliation, gated merge, and branch cleanup, and kermit init config.
