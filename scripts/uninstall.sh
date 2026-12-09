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

SKILLS="vps-quick-fix vps-full-stack-architect vps-security-hardening ui-craft-anti-slop docs-latex-pdf-studio"
REMOVED_COUNT=0

for skill in $SKILLS;
do
  SKILL_PATH="$TARGET_DIR/.agents/skills/$skill"
  if [ -e "$SKILL_PATH" ]; then
    rm -rf "$SKILL_PATH"
    REMOVED_COUNT=$((REMOVED_COUNT + 1))
  fi
done

echo "Removed $REMOVED_COUNT Vibe Engineer Kit skill(s) from $TARGET_DIR/.agents/skills/"
echo "Note: $TARGET_DIR/AGENTS.md and CODEBASE_MAP.md were left untouched in case you customized them."
