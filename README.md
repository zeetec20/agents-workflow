# agent-workflows

Cross-agent AI workflow, hooks, rules, skills, and custom commands designed for global and project-level use across **Antigravity**, **Claude Code**, **Codex**, **OpenCode**, **Cursor**, and **Windsurf**.

## Features

- **`[git]`** — Structured, topic-grouped Git commit workflow (`agents/gitflow.md`).
- **`[task]`** — Ticket-then-commit Jira + Git workflow (`agents/taskflow.md`). Reads `.agents/atlassian.yml` (or `.agents/jira.yml`), asks first if site/project details are missing, and stops with `/setup-atlassian` if project-scoped Atlassian credentials/MCP are not connected.
- **`[docs]`** — Confluence-first documentation workflow (`agents/docsflow.md`). Creates or updates Confluence pages (and related project-local docs) based on your prompt.
- **`/setup-atlassian`** — One-shot or interactive command/skill (`commands/setup-atlassian.md`, `skills/setup-atlassian/SKILL.md`) to configure project-scoped Atlassian MCP (`.agents/plugins/atlassian/` + `.mcp.json`), repository-local OAuth credentials (`.agents/atlassian-auth/`), and `.agents/atlassian.yml` from a Jira/Confluence URL.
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

## Project Atlassian Config (`.agents/atlassian.yml`)

Each repository has its own project-scoped `atlassian` MCP server (`.agents/plugins/atlassian/` for Antigravity, `.mcp.json` for OMP/Claude Code) and repository-local OAuth storage (`.agents/atlassian-auth/`, gitignored), so credentials never collide or leak globally.

Run `/setup-atlassian` with a Jira or Confluence URL for zero-prompt setup:

```sh
/setup-atlassian https://acme.atlassian.net/jira/software/projects/ACME/boards/1?sprint=
```

Metadata saved in `.agents/atlassian.yml` (see `templates/atlassian.example.yml`):

```yaml
site_url: https://acme.atlassian.net
mcp_server: atlassian
project_key: ACME
board_id: 1
sprint_id: 1
issue_type: Dev
confluence_space_key: ACME
confluence_parent_page_id: ""
```
