#!/usr/bin/env bash
set -euo pipefail

# Vibe Engineer Kit — Safe Installer for Antigravity IDE & AGENTS.md Workspaces
# Usage:
#   ./scripts/install.sh /path/to/your/workspace
#   ./scripts/install.sh --with-templates /path/to/your/workspace

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
KIT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
WITH_TEMPLATES=false
TARGET_DIR=""

for arg in "$@"; do
  case "$arg" in
    --with-templates)
      WITH_TEMPLATES=true
      ;;
    -h|--help)
      echo "Usage: $0 [--with-templates] <target-workspace-dir>"
      echo ""
      echo "Options:"
      echo "  --with-templates   Also copy CODEBASE_MAP.template.md if CODEBASE_MAP.md does not exist."
      echo "  -h, --help         Show this help message."
      exit 0
      ;;
    *)
      TARGET_DIR="$arg"
      ;;
  esac
done

if [ -z "$TARGET_DIR" ]; then
  read -r -p "Enter your project/workspace folder path (or '.' for current dir): " TARGET_DIR
fi

# Expand leading tilde if provided
TARGET_DIR="${TARGET_DIR/#\~/$HOME}"

if [ ! -d "$TARGET_DIR" ]; then
  echo "Error: Target directory does not exist: $TARGET_DIR"
  exit 1
fi

TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"

# Pre-flight write permission check on target directory and .agents if present
if [ ! -w "$TARGET_DIR" ]; then
  echo "Error: Target directory is not writable: $TARGET_DIR"
  exit 1
fi

AGENTS_SUBDIR="$TARGET_DIR/.agents"
if [ -d "$AGENTS_SUBDIR" ] && [ ! -w "$AGENTS_SUBDIR" ]; then
  echo "Error: Target .agents directory is not writable: $AGENTS_SUBDIR"
  exit 1
fi

TS="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$TARGET_DIR/.agents/.backup-vibe-kit-$TS"
BACKED_UP=false

# Track manifests for summary reporting
UPDATED_FILES=()
CREATED_FILES=()

backup_if_exists() {
  local src="$1"
  local rel="$2"
  if [ -e "$src" ]; then
    mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
    if ! mv "$src" "$BACKUP_DIR/$rel"; then
      echo "Error: Failed to move existing file to backup: $src"
      exit 1
    fi
    BACKED_UP=true
    UPDATED_FILES+=("$rel")
  else
    CREATED_FILES+=("$rel")
  fi
}

echo "Installing Vibe Engineer Kit into: $TARGET_DIR"

# 1. Back up and install AGENTS.md
backup_if_exists "$TARGET_DIR/AGENTS.md" "AGENTS.md"
cp "$KIT_ROOT/AGENTS.md" "$TARGET_DIR/AGENTS.md"

# 2. Back up and install all 5 modular skills
mkdir -p "$TARGET_DIR/.agents/skills"
SKILLS_LIST="vps-quick-fix vps-full-stack-architect vps-security-hardening ui-craft-anti-slop docs-latex-pdf-studio"

for skill in $SKILLS_LIST; do
  backup_if_exists "$TARGET_DIR/.agents/skills/$skill" "skills/$skill"
  cp -R "$KIT_ROOT/.agents/skills/$skill" "$TARGET_DIR/.agents/skills/$skill"
done

# Ensure executable bit propagation on scripts directory if present in target workspace
if [ -d "$TARGET_DIR/scripts" ]; then
  find "$TARGET_DIR/scripts" -type f -name "*.sh" -exec chmod +x {} \;
fi

if [ "$WITH_TEMPLATES" = true ] && [ ! -e "$TARGET_DIR/CODEBASE_MAP.md" ]; then
  cp "$KIT_ROOT/templates/CODEBASE_MAP.template.md" "$TARGET_DIR/CODEBASE_MAP.md"
  CREATED_FILES+=("CODEBASE_MAP.md")
  echo "Created starter CODEBASE_MAP.md"
fi

echo ""
echo "=== Installation Complete ==="
echo "Installed AGENTS.md and modular skills into $TARGET_DIR"

echo ""
echo "Manifest Summary:"
if [ ${#CREATED_FILES[@]} -gt 0 ]; then
  echo "  Newly Created Components:"
  for f in "${CREATED_FILES[@]}"; do
    echo "    - $f"
  done
fi

if [ ${#UPDATED_FILES[@]} -gt 0 ]; then
  echo "  Updated / Replaced Components:"
  for f in "${UPDATED_FILES[@]}"; do
    echo "    - $f"
  done
fi

if [ "$BACKED_UP" = true ]; then
  echo ""
  echo "Previous conflicting files backed up to:"
  echo "  $BACKUP_DIR"
  echo "Rollback Instructions:"
  echo "  To revert, restore items from the backup directory above into $TARGET_DIR."
fi

echo ""
echo "Next steps:"
echo "  1. Open a brand-new chat (+) in Antigravity IDE."
