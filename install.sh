#!/bin/bash
set -e

SKILLS_DIR="$HOME/.claude/skills"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/skills"

echo ""
echo "=== Agent Spears & Agent Woods Installer ==="
echo ""

# Check source exists
if [ ! -d "$SOURCE_DIR" ]; then
  echo "ERROR: skills/ directory not found. Run this script from the repo root."
  exit 1
fi

# Create skills directory if needed
mkdir -p "$SKILLS_DIR"

# Count skills
SKILL_COUNT=$(find "$SOURCE_DIR" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')

echo "Installing $SKILL_COUNT skills to $SKILLS_DIR ..."
echo ""

# Copy all skill folders
INSTALLED=0
for skill_dir in "$SOURCE_DIR"/*/; do
  skill_name=$(basename "$skill_dir")
  if [ -f "$skill_dir/SKILL.md" ]; then
    cp -r "$skill_dir" "$SKILLS_DIR/"
    echo "  + $skill_name"
    INSTALLED=$((INSTALLED + 1))
  fi
done

echo ""
echo "Done! $INSTALLED skills installed to $SKILLS_DIR"
echo ""
echo "=== Next Steps ==="
echo ""
echo "1. Copy CLAUDE-TEMPLATE.md to ~/.claude/CLAUDE.md and customize it:"
echo "   cp \"$SCRIPT_DIR/CLAUDE-TEMPLATE.md\" \"$HOME/.claude/CLAUDE.md\""
echo ""
echo "2. Open Claude Code and try:"
echo "   \"Elle, size the US residential solar market\""
echo "   \"Brit, build me a simple REST API\""
echo ""
