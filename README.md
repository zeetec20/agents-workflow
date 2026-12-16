# agent-workflows

Cross-agent AI workflow, hooks, rules, skills, and custom commands designed for global and project-level use across **Antigravity**, **Claude Code**, **Codex**, **OpenCode**, **Cursor**, and **Windsurf**.

## Features

- **`[git]`** — Structured, topic-grouped Git commit workflow (`agents/gitflow.md`).
- **`[task]`** — Ticket-then-commit Jira + Git workflow (`agents/taskflow.md`). Reads `.agents/jira.yml`, asks first if site/project details are missing, and stops with `/setup-jira` if Jira credentials/MCP are not connected.
- **`[docs]`** — Confluence-first documentation workflow (`agents/docsflow.md`). Creates or updates Confluence pages (and related project-local docs) based on your prompt.
- **`/setup-jira`** — Interactive command/skill (`commands/setup-jira.md`, `skills/setup-jira/SKILL.md`) to configure site-scoped `.agents/jira.yml` and verify Atlassian MCP connectivity.
- **`/ask`** — Read-only code explanation (`commands/ask.md`, `skills/ask/SKILL.md`, `agents/ask.md`) formatted in **ASD-STE100 (Simplified Technical English)**.
- **Linting & Code Smells** — Global rules (`AGENTS.md`, `rules/code-quality.md`) prioritizing Biome/Oxlint for TS/JS and idiomatic linters for Python, Rust, Go, and Nix.

## Installation

### 1. Symlink Installer (`install.sh`)
Links individual agents, commands, rules, and skills into existing global directories without overwriting unrelated files:

```sh
./install.sh --dry-run             # preview global symlinks
./install.sh                       # install globally
./install.sh --project /path/repo  # install Cursor & Windsurf rules into a project
```

### Supported Targets

| Agent | Linked Paths |
| --- | --- |
| **Universal (`.agents`)** | `~/.agents/{AGENTS.md,agents/*,commands/*,rules/*,skills/*}` |
| **Antigravity** | `~/.gemini/{AGENTS.md,agents/*,commands/*,rules/*,skills/*}`, `~/.gemini/config/*`, `~/.gemini/antigravity-cli/*` |
| **Claude Code** | `~/.claude/{CLAUDE.md,agents/*,commands/*,skills/*}` |
| **Codex** | `~/.codex/AGENTS.md` |
| **OpenCode** | `~/.config/opencode/AGENTS.md` |
| **Cursor / Windsurf** | `./install.sh --project <dir>` (links `templates/cursor-agent-workflows.mdc` & `templates/.windsurfrules`) |

### 2. Nix Home Manager (`flake.nix`)
Reusable directly from `~/.config` or any Home Manager configuration via `homeManagerModules.default` (`nix/home-module.nix`).

## Project Jira/Confluence Config (`.agents/jira.yml`)

Each project has its own `.agents/jira.yml` pinned to a unique `site_id` and `mcp_server` (e.g. `atlassian-<site_id>`) so multiple Jira/Confluence sites never share or conflict on credentials (see `templates/jira.example.yml`):

```yaml
site_id: acme
site_url: https://acme.atlassian.net
mcp_server: atlassian-acme
project_key: ACME
board_id: 1
sprint_id: 1
issue_type: Dev
confluence_space_key: ACME
confluence_parent_page_id: ""
```
