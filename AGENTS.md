# Global Agent Guidelines & Workflows

Cross-agent configuration for Antigravity, Claude Code, Codex, OpenCode, Cursor, and Windsurf.

## 1. Workflow Triggers

### `[git]` Trigger Directive
- **Context**: Structured Git workflow management.
- **Workflow**:
  - Delegate execution to the `gitflow` agent (`agents/gitflow.md`) or execute directly adhering to repo conventions.
  - Bootstrap `.agents/gitflow.yml` if missing; never overwrite an existing config.
  - Group uncommitted paths into logical topics; stage files individually (never `git add -A` or `git add .`).
  - Commit each topic using Conventional Commits or the repo's configured `commit_format`.
  - Never push automatically; print the exact manual `git push` command.

### `[task]` Trigger Directive
- **Context**: Ticket-then-commit workflow (Jira + Git).
- **Workflow**:
  - Delegate execution to the `taskflow` agent (`agents/taskflow.md`).
  - **Project Config Check**: Read `.agents/atlassian.yml` (or `.agents/jira.yml` / `.agents/gitflow.yml`) for `site_url`, `project_key`, optional `mcp_server` (default `atlassian`), `board_id`, `sprint_id`, and `issue_type`. Always route MCP calls to the project-scoped `atlassian` server with `cloudId: <site_url>`.
  - If the project has no config detailing the Jira site or project, **ask the user first** before proceeding (or suggest running `/setup-atlassian <jira-url>`).
  - **Credentials / MCP Check**: Verify project-scoped `atlassian` MCP availability (`atlassianUserInfo`). If credentials or MCP are not ready or not connected, **stop and tell the user to run `/setup-atlassian <jira-url>`** before using the `[task]` hook.
  - Create the Jira issue, transition it to `In Progress` (`transitionJiraIssue`), and run `[git]` with the new ticket key.
  - End with the issue URL, a one-line summary, and the manual `git push` command.

### `[docs]` Trigger Directive
- **Context**: Confluence-first documentation workflow driven by the user's prompt.
- **Workflow**:
  - Delegate execution to the `docsflow` agent (`agents/docsflow.md`).
  - Prioritize creating or updating **Confluence** pages via Atlassian MCP (`createConfluenceContent` / `updateConfluenceContent` with `cloudId: <site_url>`) based on the user's prompt.
  - If `.agents/atlassian.yml` (or `.agents/jira.yml`) lacks `site_url` or `confluence_space_key`, **ask the user first**. If project-scoped `atlassian` credentials/MCP are not ready or not connected, **stop and tell the user to run `/setup-atlassian <confluence-url>`** before using the `[docs]` hook.
  - Update project-local docs (`README.md`, `docs/`, ADRs) as well when directly related to the prompt.

## 2. Code Quality & Verification Discipline
- Prefer static analysis, type checking, diff inspection, and targeted unit tests.
- Never run production builds, background dev servers, or live database mutations unless explicitly requested.
- Clean up one-off temporary scripts before finishing.
- Never push to remote repositories without an explicit request.

### Linting & Code Smells
- **Linter-First**: Always detect and run the project's configured linter/formatter before finishing:
  - **TypeScript / JavaScript**: Prefer **Biome** (`biome check`) or **Oxlint** (`oxlint`) when configured (or ESLint/Prettier if already in the repo).
  - **Python**: `ruff check` / `ruff format`
  - **Rust**: `cargo clippy` / `cargo fmt --check`
  - **Go**: `golangci-lint run` / `gofmt`
  - **Nix**: `statix` / `nixfmt`
- **Universal Code-Smell Guardrails** (especially when no linter is configured):
  - Keep functions small, single-purpose, and shallowly nested (use early returns).
  - Never duplicate logic; extract shared helpers or parameterize differences.
  - Prefer `const` arrow functions or idiomatic declarations consistent with the repo's linter.
  - Avoid dead code, unused imports, and overly clever abstractions.
