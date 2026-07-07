#!/bin/bash
# Consistency and spec validation for darn-content-gap-analyzer.
# Run from repo root: bash scripts/validate.sh
set -euo pipefail

FAIL=0
err() { echo "❌ $1"; FAIL=1; }
ok()  { echo "✅ $1"; }

SKILL=content-gap-analyzer/SKILL.md

# 1. Version consistency (source of truth: SKILL.md frontmatter)
VERSION=$(grep -m1 '^  version:' "$SKILL" | sed 's/.*"\(.*\)".*/\1/')
[ -n "$VERSION" ] || { err "version not found in SKILL.md frontmatter"; exit 1; }
ok "SKILL.md version: $VERSION"

grep -q "skill-v${VERSION}-blue" README.md            || err "README badge version != $VERSION"
grep -q "Current version: \*\*v${VERSION}\*\*" README.md || err "README footer version != $VERSION"
grep -q "v${VERSION}" install.sh                       || err "install.sh banner version != $VERSION"
grep -q "\"version\": \"${VERSION}\"" evals/test-queries.json || err "evals version != $VERSION"
grep -q "## \[${VERSION}\]" CHANGELOG.md               || err "CHANGELOG missing entry for $VERSION"
grep -q "\"version\": \"${VERSION}\"" .claude-plugin/plugin.json || err "plugin.json version != $VERSION"
[ "$FAIL" = 0 ] && ok "version consistent across README/install.sh/evals/CHANGELOG/plugin.json"

# 2. Anthropic spec limits
DESC_LEN=$(awk '/^description:/{print length($0)-13; exit}' "$SKILL")
[ "$DESC_LEN" -lt 1024 ] && ok "description length: $DESC_LEN (<1024)" || err "description too long: $DESC_LEN chars (max 1024)"
LINES=$(wc -l < "$SKILL")
[ "$LINES" -lt 500 ] && ok "SKILL.md lines: $LINES (<500)" || err "SKILL.md too long: $LINES lines (max 500)"

# 3. JSON validity
for f in evals/test-queries.json .claude-plugin/plugin.json .claude-plugin/marketplace.json; do
  python3 -m json.tool "$f" > /dev/null && ok "$f valid JSON" || err "$f invalid JSON"
done

# 4. Banned MCP tool names (must match official DataForSEO server naming)
if grep -rn --include="*.md" -E "dataforseo_labs_[a-z_]+_live\b|serp_google_organic_live_advanced|dataforseo_labs_google_bulk_keyword_difficulty" content-gap-analyzer/ SETUP-CLAUDE-AI.md README.md 2>/dev/null | grep -v AUDIT.md; then
  err "found outdated MCP tool names (see lines above)"
else
  ok "no outdated MCP tool names"
fi

# 5. Reference files linked from SKILL.md exist
MISSING=0
for ref in $(grep -o 'references/[a-z-]*\.md' "$SKILL" | sort -u); do
  [ -f "content-gap-analyzer/$ref" ] || { err "SKILL.md references missing file: $ref"; MISSING=1; }
done
[ "$MISSING" = 0 ] && ok "all reference files linked from SKILL.md exist"

# 6. Eval trigger count matches frontmatter
TRIGGERS=$(sed -n '/triggers:/,/^---/p' "$SKILL" | grep -c '^\s*- ' || true)
EVAL_COUNT=$(python3 -c "import json; print(json.load(open('evals/test-queries.json'))['scoring_notes']['trigger_count'])")
[ "$TRIGGERS" = "$EVAL_COUNT" ] && ok "trigger count consistent: $TRIGGERS" || err "trigger count mismatch: frontmatter=$TRIGGERS evals=$EVAL_COUNT"

echo ""
if [ "$FAIL" = 1 ]; then echo "VALIDATION FAILED"; exit 1; else echo "ALL CHECKS PASSED"; fi
