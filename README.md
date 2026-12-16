# antigravity-workflow

Cross-agent AI workflow, hooks, skills, and custom commands designed for global and project-level use across **Antigravity**, **Claude Code**, **Codex**, **OpenCode**, **Cursor**, and **Windsurf**.

## Features

- **`[git]`** — Structured, topic-grouped Git commit workflow (`agents/gitflow.md`).
- **`[task]`** — Ticket-then-commit Jira + Git workflow (`agents/taskflow.md`). Reads `.agents/jira.yml`, asks for missing site/space/project details, and prompts directly if Jira credentials/MCP are missing.
- **`[docs]`** — Confluence-first documentation workflow (`agents/docsflow.md`). Creates or updates Confluence pages (and related project-local docs) based on your prompt.
- **`setup-jira`** — Interactive command/skill (`commands/setup-jira.md`, `skills/setup-jira/SKILL.md`) to configure `.agents/jira.yml` and verify Atlassian MCP connectivity.

## Installation

Run the idempotent installer to symlink global rules, agents, skills, and commands:

```sh
./install.sh --dry-run   # preview symlinks
./install.sh             # apply symlinks
```

### Supported Global Targets

| Agent | Linked Paths |
| --- | --- |
| **Universal (`.agents`)** | `~/.agents/{AGENTS.md,agents,commands,rules,skills}` |
| **Antigravity** | `~/.gemini/{GEMINI.md,agents,commands,skills}` |
| **Claude Code** | `~/.claude/{CLAUDE.md,agents,commands,skills}` |
| **Codex** | `~/.codex/AGENTS.md` |
| **OpenCode** | `~/.config/opencode/AGENTS.md` |

For **Cursor** / **Windsurf**, copy or symlink `AGENTS.md` to `.cursorrules` / `.windsurfrules` in your project root (or use `templates/`).

## Project Jira/Confluence Config (`.agents/jira.yml`)

```yaml
site_url: https://your-domain.atlassian.net
mcp_server: atlassian
project_key: PROJ
board_id: 1
sprint_id: 1
issue_type: Dev
confluence_space_key: PROJ
confluence_parent_page_id: ""
```
