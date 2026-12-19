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
      echo "  --dry-run          Simulate installation, pre-scan conflicts, and preview changes without modifying files."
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

# Pre-scan list of candidate installation items
# Format: source_path|relative_destination_path
CANDIDATES=(
  "$KIT_ROOT/AGENTS.md|AGENTS.md"
  "$KIT_ROOT/.agents/skills/vps-quick-fix/SKILL.md|.agents/skills/vps-quick-fix/SKILL.md"
  "$KIT_ROOT/.agents/skills/vps-full-stack-architect/SKILL.md|.agents/skills/vps-full-stack-architect/SKILL.md"
  "$KIT_ROOT/.agents/skills/vps-security-hardening/SKILL.md|.agents/skills/vps-security-hardening/SKILL.md"
  "$KIT_ROOT/.agents/skills/ui-craft-anti-slop/SKILL.md|.agents/skills/ui-craft-anti-slop/SKILL.md"
  "$KIT_ROOT/.agents/skills/docs-latex-pdf-studio/SKILL.md|.agents/skills/docs-latex-pdf-studio/SKILL.md"
)

if [ "$WITH_TEMPLATES" = true ]; then
  CANDIDATES+=("$KIT_ROOT/templates/CODEBASE_MAP.template.md|CODEBASE_MAP.template.md")
fi

echo "=================================================="
echo " Vibe Engineer Kit — Pre-Installation Conflict Manifest"
echo "=================================================="
echo "Target Workspace: $TARGET_DIR"
echo "Execution Mode:   $( [ "$DRY_RUN" = true ] && echo "DRY-RUN (Simulated)" || echo "LIVE INSTALL" )"
echo "--------------------------------------------------"

CONFLICT_COUNT=0
NEW_COUNT=0

for item in "${CANDIDATES[@]}"; do
  src="${item%%|*}"
  rel="${item##*|}"
  dest="$TARGET_DIR/$rel"
  
  if [ -e "$dest" ]; then
    CONFLICT_COUNT=$((CONFLICT_COUNT + 1))
    echo "  [CONFLICT] Existing item will be backed up: $rel"
  else
    NEW_COUNT=$((NEW_COUNT + 1))
    echo "  [NEW]      Fresh file will be installed: $rel"
  fi
done

echo "--------------------------------------------------"
echo "Manifest Summary: $CONFLICT_COUNT conflict(s) to back up, $NEW_COUNT new file(s) to create."
echo "=================================================="
echo ""

if [ "$DRY_RUN" = true ]; then
  echo "[DRY-RUN] Simulating installation steps into: $TARGET_DIR"
else
  echo "Installing Vibe Engineer Kit into: $TARGET_DIR"
fi

backup_if_exists() {
  local src_file="$1"
  local rel_path="$2"
  local target_dest="$TARGET_DIR/$rel_path"
  if [ -e "$target_dest" ]; then
    if [ "$DRY_RUN" = true ]; 
    then
      echo "  [dry-run] Would back up existing '$rel_path' to $BACKUP_DIR/$rel_path"
    else
      mkdir -p "$BACKUP_DIR/$(dirname "$rel_path")"
      mv "$target_dest" "$BACKUP_DIR/$rel_path"
      BACKED_UP=true
      echo "  [backed up] Existing '$rel_path' safely moved to $BACKUP_DIR/$rel_path"
    fi
  fi
}

install_item() {
  local src_file="$1"
  local rel_path="$2"
  local target_dest="$TARGET_DIR/$rel_path"
  
  backup_if_exists "$src_file" "$rel_path"
  
  if [ "$DRY_RUN" = true ]; then
    echo "  [dry-run] Would install '$rel_path' from $(basename "$src_file")"
  else
    mkdir -p "$(dirname "$target_dest")"
    cp "$src_file" "$target_dest"
    echo "  [installed] '$rel_path'"
  fi
}

# Execute installation across all candidate items
for item in "${CANDIDATES[@]}"; do
  src="${item%%|*}"
  rel="${item##*|}"
  install_item "$src" "$rel"
done

echo ""
echo "=================================================="
if [ "$DRY_RUN" = true ]; then
  echo " DRY-RUN COMPLETED SUCCESSFULLY"
  echo " No changes were made to $TARGET_DIR."
  echo " Run without --dry-run to perform live installation."
else
  echo " INSTALLATION COMPLETED SUCCESSFULLY"
  if [ "$BACKED_UP" = true ]; then
    echo " Existing files were safely backed up to:"
    echo "   $BACKUP_DIR"
  fi
  echo " Antigravity IDE and AGENTS.md workspace are ready."
fi
echo "=================================================="
