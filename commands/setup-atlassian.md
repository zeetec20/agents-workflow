# /setup-atlassian

Configure project-scoped Atlassian MCP (`atlassian`), repository-local OAuth credentials, and `.agents/atlassian.yml` for `[task]` and `[docs]`.

## Usage
- **One-shot URL mode** (no follow-up questions):
  `/setup-atlassian https://refisera.atlassian.net/jira/software/projects/DU/boards/2?filter=&groupBy=none&sprint=`
- **Interactive mode** (when invoked without a URL):
  `/setup-atlassian`

## Steps
1. Resolve `<repo_root>` (`git rev-parse --show-toplevel`, falling back to the current working directory).
2. **Parse input**:
   - If a Jira or Confluence URL is provided, extract without asking follow-up questions:
     - `site_url`: URL origin (`https://<host>`)
     - `project_key`: from `/projects/<KEY>` (including `/jira/software/c/projects/<KEY>/...`) or `/browse/<KEY>-<NUM>`
     - `board_id`: from `/boards/<ID>` (if present)
     - `sprint_id`: from query param `sprint=<ID>` when non-empty (omit if empty)
     - `confluence_space_key`: from `/wiki/spaces/<SPACE>` (if present)
     - `confluence_parent_page_id`: from `/pages/<ID>` under `/wiki/spaces/...` (if present)
     - Defaults: `issue_type: Dev`, `mcp_server: atlassian`
   - If no URL (or an unparseable URL) is provided, inspect `.agents/atlassian.yml` (or legacy `.agents/jira.yml`) if it exists, show current values, and ask the user for the Atlassian Jira/Confluence URL (or individual fields: `site_url`, `project_key`, `confluence_space_key`, `issue_type`, optional `board_id`, `sprint_id`, `confluence_parent_page_id`).
3. Write `<repo_root>/.agents/atlassian.yml` containing the non-secret project settings (`site_url`, `mcp_server: atlassian`, `project_key`, optional `board_id`/`sprint_id`/`issue_type`/`confluence_space_key`/`confluence_parent_page_id`).
4. Ensure `<repo_root>/.gitignore` excludes credential and machine-local MCP files (append only missing entries; if `.mcp.json` is already git-tracked, warn before ignoring it):
   ```gitignore
   .agents/atlassian-auth/
   .agents/plugins/atlassian/
   .mcp.json
   ```
5. Create `<repo_root>/.agents/atlassian-auth/` (`chmod 700`) and configure the project-scoped `atlassian` MCP server pointing `MCP_REMOTE_CONFIG_DIR` to `<repo_root>/.agents/atlassian-auth`:
   - `<repo_root>/.agents/plugins/atlassian/plugin.json` (Antigravity CLI / IDE / App):
     ```json
     {
       "name": "atlassian",
       "version": "1.0.0"
     }
     ```
   - `<repo_root>/.agents/plugins/atlassian/mcp_config.json` (Antigravity):
     ```json
     {
       "mcpServers": {
         "atlassian": {
           "command": "npx",
           "args": [
             "-y",
             "mcp-remote",
             "https://mcp.atlassian.com/v2/mcp"
           ],
           "env": {
             "MCP_REMOTE_CONFIG_DIR": "<repo_root>/.agents/atlassian-auth"
           }
         }
       }
     }
     ```
   - `<repo_root>/.mcp.json` (OMP & Claude Code; preserve any existing non-Atlassian `mcpServers` entries when updating): same `mcpServers.atlassian` object.
6. Run `antigravity plugin validate <repo_root>/.agents/plugins/atlassian` if `antigravity` / `agy` is available.
7. Verify connectivity:
   - If the project `atlassian` MCP server is already loaded in the current session, call `atlassianUserInfo` and `getAccessibleAtlassianResources` (or pass `site_url` as `cloudId`).
   - Otherwise, report the created files and instruct the user to reload/restart the agent session (or run `MCP_REMOTE_CONFIG_DIR="<repo_root>/.agents/atlassian-auth" npx -p mcp-remote@latest mcp-remote-client https://mcp.atlassian.com/v2/mcp` once to authorize this repository's `site_url` immediately).
