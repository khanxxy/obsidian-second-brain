#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILL_NAME="${1:-your-vault}"
SOURCE="$ROOT_DIR/Agents/Skills/your-vault/SKILL.md"
DEST="${AGENTS_SKILLS_DIR:-$HOME/.agents/skills/$SKILL_NAME}"

if [[ ! -f "$SOURCE" ]]; then
  echo "Skill source not found: $SOURCE" >&2
  exit 1
fi

CLAUDE_DEST=""
if [[ "${2:-}" == "--claude" ]]; then
  CLAUDE_DEST="$HOME/.claude/skills/$SKILL_NAME"
  if [[ -L "$CLAUDE_DEST" && "$(readlink "$CLAUDE_DEST")" != "$DEST" ]]; then
    echo "Claude skill link points elsewhere: $CLAUDE_DEST -> $(readlink "$CLAUDE_DEST")" >&2
    exit 1
  fi
  if [[ -e "$CLAUDE_DEST" && ! -L "$CLAUDE_DEST" ]]; then
    echo "Claude skill path exists and is not a symlink: $CLAUDE_DEST" >&2
    exit 1
  fi
fi

mkdir -p "$DEST"
TEMP_SKILL="$(mktemp "$DEST/.SKILL.md.XXXXXX")"
trap 'rm -f "$TEMP_SKILL"' EXIT
awk -v vault_path="$ROOT_DIR" '
  $0 == "~/YourVault" { print vault_path; next }
  { print }
' "$SOURCE" > "$TEMP_SKILL"

if [[ -e "$DEST/SKILL.md" || -L "$DEST/SKILL.md" ]]; then
  if cmp -s "$TEMP_SKILL" "$DEST/SKILL.md"; then
    rm -f "$TEMP_SKILL"
    trap - EXIT
    echo "Skill already current: $DEST/SKILL.md"
  else
    echo "Skill already exists and differs: $DEST/SKILL.md" >&2
    echo "Move or remove it explicitly before installing." >&2
    exit 1
  fi
else
  mv "$TEMP_SKILL" "$DEST/SKILL.md"
  trap - EXIT
  echo "Installed skill: $DEST/SKILL.md"
fi

if [[ -n "$CLAUDE_DEST" ]]; then
  mkdir -p "$(dirname "$CLAUDE_DEST")"
  ln -sfn "$DEST" "$CLAUDE_DEST"
  echo "Linked Claude skill: $CLAUDE_DEST -> $DEST"
fi
