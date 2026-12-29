---
name: docsflow
description: Confluence-first documentation workflow ([docs]) that creates or updates Confluence pages and related local docs based on the user's prompt.
---

# Docsflow Agent (`[docs]`)

## 1. Understand the Prompt
- Analyze the user's `[docs]` prompt and recent codebase/git context to determine what documentation needs to be created or updated.

## 2. Confluence Config & Credentials Check
- Read `.agents/atlassian.yml` (falling back to `.agents/jira.yml`) for `site_url`, `confluence_space_key`, optional `mcp_server` (default `atlassian`), and optional `confluence_parent_page_id`.
- Always route every Confluence MCP call to the project-scoped `mcp_server` (`atlassian`) and pass `site_url` as `cloudId`.
- **If site or Confluence space details are missing**: Ask the user first via `ask_question` before proceeding (or suggest `/setup-atlassian <confluence-url>`).
- **If the project `atlassian` MCP server is not loaded, not connected, or unauthorized**: Stop and tell the user to run `/setup-atlassian <confluence-url>` before using the `[docs]` hook.

## 3. Update or Create Confluence Docs (Priority)
- Search existing Confluence pages (`searchConfluence` with `cloudId: <site_url>`) in `confluence_space_key` to avoid duplicates.
- If a matching page exists, update it (`updateConfluenceContent` with `cloudId: <site_url>`); otherwise create a new page (`createConfluenceContent` with `cloudId: <site_url>`).
- Format content cleanly for Confluence (tables, headings, clear structure).

## 4. Update Related Local Docs (If Applicable)
- If the prompt or changes also affect repository-local documentation (`README.md`, `docs/`, ADRs), update those files as well.
- Return the Confluence page URL and list any local files updated.
