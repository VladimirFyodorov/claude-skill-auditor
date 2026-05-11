#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET=""
while [[ "${1:-}" != "" ]]; do
  case "$1" in
    --target) TARGET="${2:-}"; shift 2 ;;
    *) echo "Unknown: $1" >&2; exit 1 ;;
  esac
done
TARGET="${TARGET:-$HOME/.claude/skills/auditor}"
echo "Installing claude-skill-auditor to: $TARGET"
mkdir -p "$TARGET"
cp "$SCRIPT_DIR/SKILL.md" "$TARGET/SKILL.md"
echo "  ✓ SKILL.md"
echo ""; echo "Done. Use: /auditor"
