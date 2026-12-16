---
name: setup-jira
description: Interactively configure .agents/jira.yml for Jira ([task]) and Confluence ([docs]) in the current project and verify Atlassian MCP credentials.
---

# Setup Jira & Confluence

1. Inspect `.agents/jira.yml` in the current project root if it exists.
2. Ask the user (via `ask_question` or direct prompt) for any missing details:
   - `site_url` (e.g., `https://your-domain.atlassian.net`)
   - `project_key` (Jira project key)
   - `confluence_space_key` (Confluence space key)
   - `issue_type` (default `Dev`)
   - `mcp_server` (default `atlassian`)
   - Optional: `board_id`, `sprint_id`, `confluence_parent_page_id`
3. Write `.agents/jira.yml`.
4. Call `atlassianUserInfo` on `mcp_server` to verify credentials. If missing or unauthorized, ask the user directly to provide/configure their Atlassian credentials or MCP server.
