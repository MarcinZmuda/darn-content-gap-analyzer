#!/bin/bash
# Darn — Content Gap Analyzer install script
# https://github.com/MarcinZmuda/darn-content-gap-analyzer

set -euo pipefail

SKILL_NAME="content-gap-analyzer"
FORCE=0
if [ "${1:-}" = "-y" ] || [ "${1:-}" = "--force" ]; then
  FORCE=1
fi
SKILL_DIR="${HOME}/.claude/skills/${SKILL_NAME}"
SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/${SKILL_NAME}"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Darn — Content Gap Analyzer installer"
echo "  v3.3.0"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Check source exists
if [ ! -d "$SOURCE_DIR" ]; then
  echo "❌ Error: source folder not found at $SOURCE_DIR"
  echo "   Run this script from the repository root (where content-gap-analyzer/ lives)."
  exit 1
fi

if [ ! -f "$SOURCE_DIR/SKILL.md" ]; then
  echo "❌ Error: SKILL.md not found in $SOURCE_DIR"
  exit 1
fi

# Existing install check
if [ -d "$SKILL_DIR" ]; then
  if [ "$FORCE" = "1" ]; then
    echo "⚠️  Existing installation found — overwriting (--force)"
  elif [ -t 0 ]; then
    echo "⚠️  Existing installation found at $SKILL_DIR"
    read -p "   Overwrite? (y/n) " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
      echo "   Aborted. No changes made."
      exit 0
    fi
  else
    echo "❌ Existing installation found and no TTY for confirmation."
    echo "   Re-run with -y / --force to overwrite: bash install.sh -y"
    exit 1
  fi
  rm -rf "$SKILL_DIR"
fi

# Create and copy
mkdir -p "${HOME}/.claude/skills"
cp -r "$SOURCE_DIR" "$SKILL_DIR"

# Verify
if [ ! -f "$SKILL_DIR/SKILL.md" ]; then
  echo "❌ Install failed — SKILL.md not copied"
  exit 1
fi

REFS_COUNT=$(find "$SKILL_DIR/references" -name "*.md" 2>/dev/null | wc -l | tr -d ' ')

echo "✅ Installed Darn to $SKILL_DIR"
echo "   SKILL.md + ${REFS_COUNT} reference files"
echo ""
echo "Next steps:"
echo ""
echo "  1. Configure DataForSEO MCP (required)"
echo "     → See references/setup.md for 3 connection options"
echo ""
echo "  2. Optional: connect Google Search Console MCP"
echo "     → See references/gsc-integration.md for 3 GSC MCP options"
echo "     → Works with: AminForou/mcp-gsc, Windsor.ai, Houtini Better Search Console"
echo ""
echo "  3. Optional: fill project-context.md once per project"
echo "     → See references/project-context.md for template"
echo "     → Saves 5 minutes of setup on every analysis"
echo ""
echo "Trigger examples:"
echo ""
echo "  Domain Mode:"
echo "    Odpal Darn na faktura.app vs ifirma.pl, wfirma.pl, infakt.pl"
echo ""
echo "  Topic Mode:"
echo "    Run Darn Topic Mode for 'email marketing automation'"
echo "    Zrób plan contentu dla hasła 'rozwód'"
echo ""
echo "Docs: https://github.com/MarcinZmuda/darn-content-gap-analyzer"
echo "Author: https://marcinzmuda.com"
