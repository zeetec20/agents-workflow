# /setup-jira

Interactive setup for Jira and Confluence in the current project.

## Steps
1. Check if `.agents/jira.yml` already exists; if so, show current values and ask whether to update or overwrite.
2. Ask the user for:
   - **Atlassian Site URL** (e.g., `https://your-domain.atlassian.net`)
   - **Jira Project Key** (e.g., `PROJ`)
   - **Confluence Space Key** (e.g., `PROJ`)
   - **Default Issue Type** (e.g., `Dev` or `Task`)
   - **MCP Server Name** (default: `atlassian`)
   - Optional: `board_id`, `sprint_id`, `confluence_parent_page_id`
3. Write `.agents/jira.yml` in the project root.
4. Test connectivity by calling `atlassianUserInfo` on the configured MCP server. If credentials or MCP are missing, guide the user directly on what to configure.
