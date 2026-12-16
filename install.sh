#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=false
PROJECT_DIR=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    --project)
      if [[ $# -lt 2 ]]; then
        echo "Error: --project requires a directory path" >&2
        exit 1
      fi
      PROJECT_DIR="$2"
      shift 2
      ;;
    -h|--help)
      cat <<'EOF'
Usage: ./install.sh [--dry-run] [--project <dir>]

Options:
  --dry-run         Preview symlinks without modifying files
  --project <dir>   Install Cursor (.cursor/rules/agent-workflows.mdc) and Windsurf (.windsurfrules) into <dir>
EOF
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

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

link_dir_entries() {
  local src_dir="$1"
  local dst_dir="$2"

  [[ -d "$src_dir" ]] || return 0
  for entry in "$src_dir"/*; do
    [[ -e "$entry" ]] || continue
    link_item "$entry" "$dst_dir/$(basename "$entry")"
  done
}

if [[ -n "$PROJECT_DIR" ]]; then
  link_item "$REPO_DIR/templates/cursor-agent-workflows.mdc" "$PROJECT_DIR/.cursor/rules/agent-workflows.mdc"
  link_item "$REPO_DIR/templates/.windsurfrules" "$PROJECT_DIR/.windsurfrules"
  echo "Project templates installed in $PROJECT_DIR."
  exit 0
fi

# Global instruction files
link_item "$REPO_DIR/AGENTS.md" "$HOME/.agents/AGENTS.md"
link_item "$REPO_DIR/AGENTS.md" "$HOME/.gemini/AGENTS.md"
link_item "$REPO_DIR/AGENTS.md" "$HOME/.gemini/config/AGENTS.md"
link_item "$REPO_DIR/AGENTS.md" "$HOME/.claude/CLAUDE.md"
link_item "$REPO_DIR/AGENTS.md" "$HOME/.codex/AGENTS.md"
link_item "$REPO_DIR/AGENTS.md" "$HOME/.config/opencode/AGENTS.md"

# Universal ~/.agents
link_dir_entries "$REPO_DIR/agents"   "$HOME/.agents/agents"
link_dir_entries "$REPO_DIR/commands" "$HOME/.agents/commands"
link_dir_entries "$REPO_DIR/rules"    "$HOME/.agents/rules"
link_dir_entries "$REPO_DIR/skills"   "$HOME/.agents/skills"

# Antigravity (~/.gemini, ~/.gemini/config, ~/.gemini/antigravity-cli)
link_dir_entries "$REPO_DIR/agents"   "$HOME/.gemini/agents"
link_dir_entries "$REPO_DIR/commands" "$HOME/.gemini/commands"
link_dir_entries "$REPO_DIR/rules"    "$HOME/.gemini/rules"
link_dir_entries "$REPO_DIR/skills"   "$HOME/.gemini/skills"

link_dir_entries "$REPO_DIR/agents"   "$HOME/.gemini/config/agents"
link_dir_entries "$REPO_DIR/rules"    "$HOME/.gemini/config/rules"
link_dir_entries "$REPO_DIR/skills"   "$HOME/.gemini/config/skills"

link_dir_entries "$REPO_DIR/agents"   "$HOME/.gemini/antigravity-cli/agents"
link_dir_entries "$REPO_DIR/skills"   "$HOME/.gemini/antigravity-cli/skills"

# Claude Code (~/.claude)
link_dir_entries "$REPO_DIR/agents"   "$HOME/.claude/agents"
link_dir_entries "$REPO_DIR/commands" "$HOME/.claude/commands"
link_dir_entries "$REPO_DIR/skills"   "$HOME/.claude/skills"

echo "Done."
