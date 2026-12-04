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

if [ ! -d "$TARGET_DIR" ]; then
  echo "Error: Target directory does not exist: $TARGET_DIR"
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
  fi
}

echo "Installing Vibe Engineer Kit into: $TARGET_DIR"

# 1. Back up and install AGENTS.md
backup_if_exists "$TARGET_DIR/AGENTS.md" "AGENTS.md"
cp "$KIT_ROOT/AGENTS.md" "$TARGET_DIR/AGENTS.md"

# 2. Back up and install all 5 modular skills
mkdir -p "$TARGET_DIR/.agents/skills"
SKILLS=(
  "vps-quick-fix"
  "vps-full-stack-architect"
  "vps-security-hardening"
  "ui-craft-anti-slop"
  "docs-latex-pdf-studio"
)

for skill in "${SKILLS[@]}"; do
  backup_if_exists "$TARGET_DIR/.agents/skills/$skill" "skills/$skill"
  cp -R "$KIT_ROOT/.agents/skills/$skill" "$TARGET_DIR/.agents/skills/$skill"
done

# 3. Optional starter templates
if [ "$WITH_TEMPLATES" = true ] && [ ! -f "$TARGET_DIR/CODEBASE_MAP.md" ]; then
  cp "$KIT_ROOT/templates/CODEBASE_MAP.template.md" "$TARGET_DIR/CODEBASE_MAP.md"
  echo "Created starter CODEBASE_MAP.md (edit or ask Antigravity to populate it)."
fi

echo ""
echo "=== Installation Complete ==="
echo "Installed: $TARGET_DIR/AGENTS.md"
echo "Installed 5 skills in: $TARGET_DIR/.agents/skills/"
for skill in "${SKILLS[@]}"; do
  echo "  - $skill"
done

if [ "$BACKED_UP" = true ]; then
  echo "Previous conflicting files were safely backed up to:"
  echo "  $BACKUP_DIR"
fi

echo ""
echo "Next steps:"
echo "  1. Open a brand-new chat (+) in Antigravity IDE inside this workspace."
echo "  2. Run the CODEBASE_MAP.md generator prompt from templates/PROMPTS.md."
echo "  3. Disable unused IDE plugins & MCP servers to maximize token savings."
