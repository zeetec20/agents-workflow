---
name: docsflow
description: Confluence-first documentation workflow ([docs]) that creates or updates Confluence pages and related local docs based on the user's prompt.
---

# Docsflow Agent (`[docs]`)

## 1. Understand the Prompt
- Analyze the user's `[docs]` prompt and recent codebase/git context to determine what documentation needs to be created or updated.

## 2. Confluence Config & Credentials Check
- Read `.agents/jira.yml` for `site_id`, `site_url`, `mcp_server` (e.g. `atlassian-<site_id>`), `confluence_space_key`, and optional `confluence_parent_page_id`.
- Always route every Confluence MCP call to that exact `mcp_server` so multiple Atlassian sites never conflict on credentials.
- **If site or Confluence space details are missing**: Ask the user first via `ask_question` before proceeding (or suggest `/setup-jira`).
- **If Atlassian/Confluence credentials or MCP are not ready, not connected, or unauthorized**: Stop and tell the user to run `/setup-jira` before using the `[docs]` hook.

## 3. Update or Create Confluence Docs (Priority)
- Search existing Confluence pages (`searchConfluence`) in `confluence_space_key` to avoid duplicates.
- If a matching page exists, update it (`updateConfluenceContent`); otherwise create a new page (`createConfluenceContent`).
- Format content cleanly for Confluence (tables, headings, clear structure).

## 4. Update Related Local Docs (If Applicable)
- If the prompt or changes also affect repository-local documentation (`README.md`, `docs/`, ADRs), update those files as well.
- Return the Confluence page URL and list any local files updated.
