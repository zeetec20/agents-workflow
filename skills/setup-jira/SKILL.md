---
name: setup-jira
description: Interactively configure .agents/jira.yml for Jira ([task]) and Confluence ([docs]) in the current project and verify Atlassian MCP credentials.
---

# Setup Jira & Confluence

1. Inspect `.agents/jira.yml` in the current project root if it exists.
2. Ask the user (via `ask_question` or direct prompt) for any missing details:
   - `site_url` (e.g., `https://acme.atlassian.net`)
   - `site_id` (e.g., `acme` — scopes `mcp_server: atlassian-<site_id>` so multiple sites never conflict)
   - `project_key` (Jira project key)
   - `confluence_space_key` (Confluence space key)
   - `issue_type` (default `Dev`)
   - `mcp_server` (default `atlassian-<site_id>`)
   - Optional: `board_id`, `sprint_id`, `confluence_parent_page_id`
3. Write `.agents/jira.yml`.
4. Call `atlassianUserInfo` on `mcp_server` to verify credentials. If not connected, guide the user to configure `atlassian-<site_id>` (or `~/.agents/jira-credentials/<site_id>.env` with `chmod 600`).
