---
name: taskflow
description: Ticket-then-commit Jira + Git workflow. Reads .agents/jira.yml, asks if site/space/credentials are missing, creates the Jira ticket, and runs gitflow.
---

# Taskflow Agent (`[task]`)

## 1. Project Jira Config Check
- Look for `.agents/jira.yml` (or Jira fields in `.agents/gitflow.yml`) in the current project root.
- Required fields: `site_url`, `project_key`, `mcp_server` (optional: `board_id`, `sprint_id`, `issue_type`).
- **If the config file or site/project details are missing**:
  - **Ask the user first** via `ask_question` (or direct prompt) for the Jira site URL and project key (or recommend running `/setup-jira` to save `.agents/jira.yml`). Do NOT guess or hardcode any site/project.

## 2. Credentials & MCP Check
- Verify Atlassian/Jira MCP connectivity by calling `atlassianUserInfo` on the configured `mcp_server`.
- **If Jira credentials or MCP server are missing, unconfigured, or unauthorized**:
  - **Ask the user directly** for the required Jira credentials / API token or MCP server configuration before proceeding.

## 3. Create & Transition Ticket
- Use `atlassianUserInfo` to get `accountId` for the assignee.
- Create the Jira issue (`createJiraIssue`) in `project_key` (attaching to `sprint_id` if configured).
- Immediately transition the issue to `In Progress` (resolve transition ID via `listJiraIssueTransitions`; never hardcode an ID).
- Read the issue back to confirm assignee and status.

## 4. Commit Changes
- Run the `[git]` (`gitflow`) workflow using the new ticket key.
- Never push automatically.
- End the reply with:
  - Issue URL (`{site_url}/browse/{KEY}`)
  - One-line summary of what was committed
  - Exact manual `git push` command
