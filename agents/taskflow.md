---
name: taskflow
description: Ticket-then-commit Jira + Git workflow. Reads .agents/atlassian.yml (or .agents/jira.yml), asks if site/project/credentials are missing, creates the Jira ticket via project-scoped atlassian MCP, and runs gitflow.
---

# Taskflow Agent (`[task]`)

## 1. Project Atlassian Config Check
- Look for `.agents/atlassian.yml` (falling back to `.agents/jira.yml` or Jira fields in `.agents/gitflow.yml`) in the current project root.
- Required fields: `site_url`, `project_key` (optional: `mcp_server` defaulting to `atlassian`, `board_id`, `sprint_id`, `issue_type` defaulting to `Dev`).
- Always route every Jira MCP call to the project-scoped `mcp_server` (`atlassian`) and pass `site_url` as `cloudId`.
- **If the config file or site/project details are missing**:
  - **Ask the user first** via `ask_question` (or direct prompt) to run `/setup-atlassian <jira-url>` (or provide the Jira board/project URL) before proceeding. Do NOT guess or hardcode any site/project.

## 2. Credentials & MCP Check
- Verify Atlassian/Jira MCP connectivity by calling `atlassianUserInfo` on `mcp_server` (`atlassian`).
- **If the project `atlassian` MCP server is not loaded, not connected, or unauthorized**:
  - **Stop and tell the user to run `/setup-atlassian <jira-url>`** (and reload/authorize the project session) before using the `[task]` hook.

## 3. Create & Transition Ticket
- Use `atlassianUserInfo` to get `accountId` for the assignee.
- Create the Jira issue (`createJiraIssue`) with `cloudId: <site_url>` in `project_key` (attaching to `sprint_id` if configured, or `assignToSprint: "active"` when `board_id` is configured without `sprint_id`).
- Immediately transition the issue to `In Progress` via `transitionJiraIssue` (`cloudId: <site_url>`, `targetStatus: { name: "In Progress" }`, or resolve transition ID via `executeRead` `listJiraIssueTransitions`).
- Read the issue back (`getJiraIssue` with `cloudId: <site_url>`) to confirm assignee and status.

## 4. Commit Changes
- Run the `[git]` (`gitflow`) workflow using the new ticket key.
- Never push automatically.
- End the reply with:
  - Issue URL (`{site_url}/browse/{KEY}`)
  - One-line summary of what was committed
  - Exact manual `git push` command
