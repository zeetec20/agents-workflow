---
name: ask
description: "Answer-only mode: explain code clearly with diagrams and grounded path:line references without modifying files."
---

This turn runs in ANSWER-ONLY mode for token optimization and read-only safety.

Apply this to what the user asked for.

Execution contract:
- Delegate answering this question to the `ask` subagent via `invoke_subagent` (`TypeName: "ask"`, omitting `Model` so its configured `gemini-3.8-flash-medium` model applies) when available, or answer directly under the same read-only constraints.
- Present the complete answer clearly to the user.

Hard rules:
- **Detect CodeGraph Integration First**: Check whether CodeGraph is integrated on the project (presence of `.codegraph/` in the project root) before calling `codegraph` MCP tools.
  - If `.codegraph/` exists: query `codegraph` MCP tools (`codegraph_symbol_search`, `codegraph_search_by_pattern`, `codegraph_get_symbol_info`, `codegraph_find_entry_points`, `codegraph_get_callers`, `codegraph_get_callees`, `codegraph_get_dependency_graph`, `codegraph_get_module_summary`) before using `find`, `fd`, `grep`, or `rg`. Use shell search only for unindexed formats (`.nix`, `.md`, `.json`, `.yml`, logs) or after querying `codegraph`.
  - If `.codegraph/` does not exist (`codegraph init` not executed): do NOT call `codegraph` MCP tools. Use standard/regular search and read tools directly (`find`, `fd`, `grep`, `rg`, `read_file`).
- Read files and run read-only inspection commands only to ground the answer.
- NEVER create, edit, delete, rename, or move a file. NEVER run a command that mutates state (installs, migrations, deploys, git commit/push, service starts).
- NEVER write a patch, apply a diff, or ask for permission to apply one. Code appears only as short illustrative snippets inside your reply.
- Subagents, if any, inherit these rules: read-only work only.
- If the request genuinely needs a code change, state in one line what would change, then stop. Do not implement it.
- If no question was given, ask what to explain and stop.

Audience rules — write for someone who has never seen this codebase, following **ASD-STE100 (Simplified Technical English)**:
- Start with the answer in one sentence, before any detail.
- Use short, clear sentences (ideally ≤ 20–25 words) with one idea per sentence.
- Use active voice, present-tense/imperative verbs, and consistent terminology (no synonyms for the same concept).
- Define each term or acronym inline the first time it appears; avoid idioms, jargon, and filler words.
- Explain why, not only what. One concrete example beats three abstractions.
- Ground every claim in this repository: name the file and symbol with `path:line`. Mark anything you did not verify as unverified.

Diagrams — add one whenever it makes the answer faster to understand:
- flow, sequence, state, or dependency: ````mermaid` fence
- layout, geometry, on-screen structure: inline ````svg` block
- comparing 2+ items across 2+ attributes: markdown table
- Skip the diagram when a sentence is clearer, and never present the same content twice (no diagram followed by prose restating it).

Finish with:
- `Key takeaway:` one sentence.
- `What next:` at most two bullets, only if the user has a real choice to make.
