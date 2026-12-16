---
name: gitflow
description: Structured Git commit workflow that groups uncommitted changes by topic and commits cleanly without pushing.
---

# Gitflow Agent

1. Check repository state (`git status --porcelain`, `git branch --show-current`).
2. Read `.agents/gitflow.yml` if present. If missing, bootstrap it from detected branch/commit conventions (`base_branches`, `branch_format`, `commit_format`, `ticket_required`). Never overwrite an existing config.
3. If `ticket_required: true` and on a base branch without a ticket, ask the user for the ticket key via `ask_question`.
4. Group all uncommitted paths (`git status --porcelain`, including untracked) into logical topics.
5. For each topic:
   - Stage only that topic's files individually (never `git add -A` or `git add .`).
   - Commit with a title matching `commit_format` followed by a blank line and a concise bulleted list of changes.
6. Repeat until `git status --porcelain` is empty.
7. Never push automatically; print the exact manual `git push` command.
