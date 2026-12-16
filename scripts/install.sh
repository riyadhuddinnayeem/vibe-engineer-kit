#!/usr/bin/env bash
set -euo pipefail

# Vibe Engineer Kit — Safe Installer for Antigravity IDE & AGENTS.md Workspaces
# Usage:
#   ./scripts/install.sh /path/to/your/workspace
#   ./scripts/install.sh --with-templates /path/to/your/workspace

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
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

# Robust target validation supporting absolute and relative paths
if [ ! -d "$TARGET_DIR" ]; then
  echo "Error: Target directory does not exist or is not a directory: $TARGET_DIR"
  exit 1
fi

TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"
TS="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$TARGET_DIR/.agents/.backup-vibe-kit-$TS"
BACKED_UP=false

backup_if_exists() {
  local src="$1"
  local rel="$2"
  if [ -e "$src" ]; then
    mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
    mv "$src" "$BACKUP_DIR/$rel"
    BACKED_UP=true
    echo "  [backed up] Existing '$rel' safely moved to $BACKUP_DIR/$rel"
  fi
}

echo "Installing Vibe Engineer Kit into: $TARGET_DIR"

# 1. Back up and install AGENTS.md
backup_if_exists "$TARGET_DIR/AGENTS.md" "AGENTS.md"
cp "$KIT_ROOT/AGENTS.md" "$TARGET_DIR/AGENTS.md"

# 2. Back up and install all 5 modular skills using portable space-delimited string
mkdir -p "$TARGET_DIR/.agents/skills"
SKILLS="vps-quick-fix vps-full-stack-architect vps-security-hardening ui-craft-anti-slop docs-latex-pdf-studio"

for skill in $SKILLS;
do
  backup_if_exists "$TARGET_DIR/.agents/skills/$skill" "skills/$skill"
  cp -R "$KIT_ROOT/.agents/skills/$skill" "$TARGET_DIR/.agents/skills/$skill"
done

# 3. Back up and sync optional cursor-rules/ if present in kit root
if [ -d "$KIT_ROOT/cursor-rules" ]; then
  mkdir -p "$TARGET_DIR/.cursor/rules"
  for rule_file in "$KIT_ROOT/cursor-rules"/*;
  do
    if [ -f "$rule_file" ]; then
      rname="$(basename "$rule_file")"
      backup_if_exists "$TARGET_DIR/.cursor/rules/$rname" "cursor-rules/$rname"
      cp "$rule_file" "$TARGET_DIR/.cursor/rules/$rname"
    fi
  done
fi

# 4. Optional templates synchronization
if [ "$WITH_TEMPLATES" = true ]; then
  if [ ! -f "$TARGET_DIR/CODEBASE_MAP.md" ] && [ -f "$KIT_ROOT/templates/CODEBASE_MAP.template.md" ]; then
    cp "$KIT_ROOT/templates/CODEBASE_MAP.template.md" "$TARGET_DIR/CODEBASE_MAP.md"
    echo "Installed CODEBASE_MAP.md from template."
  fi
  if [ ! -f "$TARGET_DIR/PROGRESS.md" ] && [ -f "$KIT_ROOT/templates/PROGRESS.template.md" ]; then
    cp "$KIT_ROOT/templates/PROGRESS.template.md" "$TARGET_DIR/PROGRESS.md"
    echo "Installed PROGRESS.md from template."
  fi
fi

if [ "$BACKED_UP" = true ]; then
  echo ""
  echo "✅ Pre-existing files backed up successfully to:"
  echo "   $BACKUP_DIR"
fi

echo "✨ Vibe Engineer Kit installed successfully into $TARGET_DIR!"
