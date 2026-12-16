# /setup-jira

Interactive setup for Jira and Confluence in the current project.

## Steps
1. Check if `.agents/jira.yml` already exists; if so, show current values and ask whether to update or overwrite.
2. Ask the user for:
   - **Atlassian Site URL** (e.g., `https://acme.atlassian.net`)
   - **Site ID / Profile** (e.g., `acme` — used to scope `mcp_server: atlassian-<site_id>` and avoid credential conflicts across sites)
   - **Jira Project Key** (e.g., `ACME`)
   - **Confluence Space Key** (e.g., `ACME`)
   - **Default Issue Type** (e.g., `Dev` or `Task`)
   - **MCP Server Name** (default: `atlassian-<site_id>`)
   - Optional: `board_id`, `sprint_id`, `confluence_parent_page_id`
3. Write `.agents/jira.yml` in the project root.
4. Test connectivity by calling `atlassianUserInfo` on `mcp_server`. If not connected, guide the user to configure `atlassian-<site_id>` (or store site-scoped credentials in `~/.agents/jira-credentials/<site_id>.env` with `chmod 600`).
