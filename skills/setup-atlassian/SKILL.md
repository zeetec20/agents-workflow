---
name: setup-atlassian
description: Configure project-scoped Atlassian MCP, repository-local OAuth credentials, and .agents/atlassian.yml (supports one-shot setup from a Jira or Confluence URL) for [task] and [docs].
---

# Setup Atlassian (Project-Scoped)

1. Resolve `<repo_root>` (`git rev-parse --show-toplevel`, falling back to CWD).
2. **One-shot URL mode** (when a Jira or Confluence URL is provided, e.g. `/setup-atlassian https://refisera.atlassian.net/jira/software/projects/DU/boards/2?filter=&groupBy=none&sprint=`):
   - Parse without asking follow-up questions:
     - `site_url`: origin (`https://<host>`)
     - `project_key`: `/projects/<KEY>` or `/browse/<KEY>-<NUM>`
     - `board_id`: `/boards/<ID>` (if present)
     - `sprint_id`: non-empty `?sprint=<ID>` (omit when empty; never prompt)
     - `confluence_space_key`: `/wiki/spaces/<SPACE>` (if present)
     - `confluence_parent_page_id`: `/pages/<ID>` under `/wiki/spaces/...` (if present)
     - Defaults: `issue_type: Dev`, `mcp_server: atlassian`
3. **Interactive mode** (only when no URL or an unparseable URL is provided):
   - Inspect `.agents/atlassian.yml` (or legacy `.agents/jira.yml`) if it exists and display current values.
   - Ask via `ask_question` or direct prompt for a Jira/Confluence URL or missing fields (`site_url`, `project_key`, `confluence_space_key`, `issue_type`, optional `board_id`, `sprint_id`, `confluence_parent_page_id`).
4. Write `<repo_root>/.agents/atlassian.yml` with the parsed/provided values and `mcp_server: atlassian`.
5. Update `<repo_root>/.gitignore` to ignore `.agents/atlassian-auth/`, `.agents/plugins/atlassian/`, and `.mcp.json` (append missing lines only; if `.mcp.json` is already git-tracked for other servers, warn the user before adding `.mcp.json` to `.gitignore`).
6. Create `<repo_root>/.agents/atlassian-auth/` (`chmod 700`) and write the project-scoped `atlassian` MCP server files using `<repo_root>/.agents/atlassian-auth` for `MCP_REMOTE_CONFIG_DIR`:
   - `<repo_root>/.agents/plugins/atlassian/plugin.json`: `{"name": "atlassian", "version": "1.0.0"}`
   - `<repo_root>/.agents/plugins/atlassian/mcp_config.json`: `mcpServers.atlassian` running `npx -y mcp-remote https://mcp.atlassian.com/v2/mcp` with `env.MCP_REMOTE_CONFIG_DIR`
   - `<repo_root>/.mcp.json`: merge `mcpServers.atlassian` (preserving any existing `mcpServers` entries)
7. Run `antigravity plugin validate <repo_root>/.agents/plugins/atlassian` if `antigravity` / `agy` is installed.
8. Verify connectivity:
   - If `atlassian` MCP is already active in this session, call `atlassianUserInfo` and `getAccessibleAtlassianResources` to confirm access to `site_url`.
   - Otherwise, summarize what was written and tell the user to reload/restart the session (or run `MCP_REMOTE_CONFIG_DIR="<repo_root>/.agents/atlassian-auth" npx -p mcp-remote@latest mcp-remote-client https://mcp.atlassian.com/v2/mcp` to complete browser OAuth for this repo now).
