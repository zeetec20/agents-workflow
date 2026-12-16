#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=false

if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=true
fi

link_item() {
  local src="$1"
  local dst="$2"

  if [[ "$DRY_RUN" == true ]]; then
    echo "[dry-run] ln -sfn $src -> $dst"
    return
  fi

  mkdir -p "$(dirname "$dst")"
  if [[ -L "$dst" ]]; then
    ln -sfn "$src" "$dst"
  elif [[ -e "$dst" ]]; then
    echo "[skip] $dst exists and is not a symlink (back it up manually if you want to replace it)"
    return
  else
    ln -s "$src" "$dst"
  fi
  echo "[linked] $dst -> $src"
}

# Universal ~/.agents
link_item "$REPO_DIR/AGENTS.md" "$HOME/.agents/AGENTS.md"
link_item "$REPO_DIR/agents"    "$HOME/.agents/agents"
link_item "$REPO_DIR/commands"  "$HOME/.agents/commands"
link_item "$REPO_DIR/rules"     "$HOME/.agents/rules"
link_item "$REPO_DIR/skills"    "$HOME/.agents/skills"

# Antigravity (~/.gemini)
link_item "$REPO_DIR/AGENTS.md" "$HOME/.gemini/GEMINI.md"
link_item "$REPO_DIR/agents"    "$HOME/.gemini/agents"
link_item "$REPO_DIR/commands"  "$HOME/.gemini/commands"
link_item "$REPO_DIR/skills"    "$HOME/.gemini/skills"

# Claude Code (~/.claude)
link_item "$REPO_DIR/AGENTS.md" "$HOME/.claude/CLAUDE.md"
link_item "$REPO_DIR/agents"    "$HOME/.claude/agents"
link_item "$REPO_DIR/commands"  "$HOME/.claude/commands"
link_item "$REPO_DIR/skills"    "$HOME/.claude/skills"

# Codex & OpenCode
link_item "$REPO_DIR/AGENTS.md" "$HOME/.codex/AGENTS.md"
link_item "$REPO_DIR/AGENTS.md" "$HOME/.config/opencode/AGENTS.md"

echo "Done."
