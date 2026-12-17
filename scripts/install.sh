#!/usr/bin/env bash
set -euo pipefail

# Vibe Engineer Kit — Safe Installer for Antigravity IDE & AGENTS.md Workspaces
# Usage:
#   ./scripts/install.sh [--dry-run] [--with-templates] /path/to/your/workspace

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KIT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
WITH_TEMPLATES=false
DRY_RUN=false
TARGET_DIR=""

for arg in "$@"; do
  case "$arg" in
    --with-templates)
      WITH_TEMPLATES=true
      ;;
    --dry-run)
      DRY_RUN=true
      ;;
    -h|--help)
      echo "Usage: $0 [--dry-run] [--with-templates] <target-workspace-dir>"
      echo ""
      echo "Options:"
      echo "  --dry-run          Simulate installation and preview changes without modifying files."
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

# Pre-flight write permission validation
TEST_PERM_DIR="$TARGET_DIR/.agents"
if [ ! -d "$TEST_PERM_DIR" ]; then
  if ! mkdir -p "$TEST_PERM_DIR" 2>/dev/null; then
    echo "Error: Target directory is not writable (permission denied): $TARGET_DIR"
    exit 1
  fi
  rmdir "$TEST_PERM_DIR" 2>/dev/null || true
else
  if [ ! -w "$TEST_PERM_DIR" ]; then
    echo "Error: Target directory or .agents subfolder is not writable (permission denied): $TARGET_DIR"
    exit 1
  fi
fi

TS="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$TARGET_DIR/.agents/.backup-vibe-kit-$TS"
BACKED_UP=false

backup_if_exists() {
  local src="$1"
  local rel="$2"
  if [ -e "$src" ]; then
    if [ "$DRY_RUN" = true ]; then
      echo "  [dry-run] Would back up existing '$rel' to $BACKUP_DIR/$rel"
    else
      mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
      mv "$src" "$BACKUP_DIR/$rel"
      BACKED_UP=true
      echo "  [backed up] Existing '$rel' safely moved to $BACKUP_DIR/$rel"
    fi
  fi
}

if [ "$DRY_RUN" = true ]; then
  echo "[DRY RUN MODE] Simulating installation into: $TARGET_DIR"
else
  echo "Installing Vibe Engineer Kit into: $TARGET_DIR"
fi

# 1. Back up and install AGENTS.md
backup_if_exists "$TARGET_DIR/AGENTS.md" "AGENTS.md"
if [ "$DRY_RUN" = true ]; then
  echo "  [dry-run] Would copy AGENTS.md -> $TARGET_DIR/AGENTS.md"
else
  cp "$KIT_ROOT/AGENTS.md" "$TARGET_DIR/AGENTS.md"
fi

# 2. Back up and install all 5 modular skills
if [ "$DRY_RUN" != true ]; then
  mkdir -p "$TARGET_DIR/.agents/skills"
fi
SKILLS="vps-quick-fix vps-full-stack-architect vps-security-hardening ui-craft-anti-slop docs-latex-pdf-studio"

for skill in $SKILLS;
do
  backup_if_exists "$TARGET_DIR/.agents/skills/$skill" "skills/$skill"
  if [ "$DRY_RUN" = true ]; then
    echo "  [dry-run] Would copy skill $skill -> $TARGET_DIR/.agents/skills/$skill"
  else
    cp -R "$KIT_ROOT/.agents/skills/$skill" "$TARGET_DIR/.agents/skills/$skill"
  fi
done

# 3. Back up and sync optional cursor-rules/ if present in kit root
if [ -d "$KIT_ROOT/cursor-rules" ]; then
  if [ "$DRY_RUN" != true ]; then
    mkdir -p "$TARGET_DIR/.cursor/rules"
  fi
  for rule_file in "$KIT_ROOT/cursor-rules"/*;
  do
    if [ -f "$rule_file" ]; then
      fname="$(basename "$rule_file")"
      backup_if_exists "$TARGET_DIR/.cursor/rules/$fname" ".cursor/rules/$fname"
      if [ "$DRY_RUN" = true ]; then
        echo "  [dry-run] Would copy rule $fname -> $TARGET_DIR/.cursor/rules/$fname"
      else
        cp "$rule_file" "$TARGET_DIR/.cursor/rules/$fname"
      fi
    fi
  done
fi

# 4. Optional templates synchronization
if [ "$WITH_TEMPLATES" = true ] && [ -d "$KIT_ROOT/templates" ]; then
  for tpl in "$KIT_ROOT/templates"/*;
  do
    if [ -f "$tpl" ]; then
      tname="$(basename "$tpl")"
      target_name="${tname//.template/}"
      target_path="$TARGET_DIR/$target_name"
      if [ ! -e "$target_path" ]; then
        if [ "$DRY_RUN" = true ]; then
          echo "  [dry-run] Would initialize template $tname -> $target_path"
        else
          cp "$tpl" "$target_path"
          echo "  [initialized] Template created: $target_name"
        fi
      else
        if [ "$DRY_RUN" = true ]; then
          echo "  [dry-run] Would skip existing template target: $target_name"
        else
          echo "  [skipped] $target_name already exists; left untouched."
        fi
      fi
    fi
  done
fi

if [ "$DRY_RUN" = true ]; then
  echo "[DRY RUN COMPLETE] No changes were made to $TARGET_DIR."
else
  echo "Vibe Engineer Kit installation successfully completed!"
  if [ "$BACKED_UP" = true ]; then
    echo "Previous workspace files were safely backed up to: $BACKUP_DIR"
  fi
fi
