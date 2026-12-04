#!/usr/bin/env bash
set -euo pipefail

# Vibe Engineer Kit — Clean Uninstaller
# Usage: ./scripts/uninstall.sh /path/to/your/workspace

TARGET_DIR="${1:-}"
if [ -z "$TARGET_DIR" ]; then
  read -r -p "Enter workspace folder path to uninstall from: " TARGET_DIR
fi
TARGET_DIR="${TARGET_DIR/#\~/$HOME}"

if [ ! -d "$TARGET_DIR" ]; then
  echo "Error: Target directory does not exist: $TARGET_DIR"
  exit 1
fi

SKILLS=(
  "vps-quick-fix"
  "vps-full-stack-architect"
  "vps-security-hardening"
  "ui-craft-anti-slop"
  "docs-latex-pdf-studio"
)

for skill in "${SKILLS[@]}"; do
  rm -rf "$TARGET_DIR/.agents/skills/$skill"
done

echo "Removed the 5 Vibe Engineer Kit skills from $TARGET_DIR/.agents/skills/"
echo "Note: $TARGET_DIR/AGENTS.md and CODEBASE_MAP.md were left untouched in case you customized them."
