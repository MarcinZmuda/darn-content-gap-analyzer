# Changelog

All notable changes to **Darn** (content-gap-analyzer skill) are documented here. Follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) format and [Semantic Versioning](https://semver.org/).

## [3.3.0] — 2026-07-07

Audit-driven fix release. Full audit in [AUDIT.md](./AUDIT.md).

### Fixed

- **MCP tool names** aligned with the official DataForSEO MCP server (removed `_live` suffixes; `serp_organic_live_advanced`, `dataforseo_labs_bulk_keyword_difficulty`) across all reference files
- **Phase cost estimates unified** — `domain-mode-workflow.md` phase costs matched to `endpoints.md`/SKILL.md (were inconsistent by up to 40×); `endpoints.md` is now the single source of truth for costs
- **Install paths**: README Option B (manual clone) no longer nests the skill one level too deep; Option C (plugin marketplace) now works — added `.claude-plugin/plugin.json` and `marketplace.json`
- **`allowed-tools` removed** from SKILL.md frontmatter — the previous whitelist omitted the DataForSEO/GSC MCP tools the skill depends on and could block core functionality in clients that enforce it
- **Tier 1 criteria unified** between `topic-mode-workflow.md` and `topic-mode-filtering.md` (volume/co-occurrence criterion was missing from the workflow)
- **Scoring bonuses consolidated** into a single Domain/Topic table in `prioritization.md`; graduated co-occurrence bonus (+5 / +10) now consistent everywhere
- **GSC thresholds unified** in `gsc-integration.md` (5-label table incl. `marginal` and the `impressions ≥ 100` qualifier, both modes)
- **Partial-gaps second pass** — consistent target convention (target1 = competitor) and position range 11-100 in both `endpoints.md` and `domain-mode-workflow.md`
- **`serp_overlap` pseudocode** in `prioritization.md` (set slicing bug, hardcoded denominator)
- **Cloudflare Worker proxy** — root-path requests no longer forward a trailing slash; hardening switched to a secret path segment (custom headers can't be set in Claude.ai connectors)
- Version strings, trigger count in evals, README claims (~20× → ~3-5×), worked-example inconsistencies

### Changed

- **`people_also_ask_click_depth` default lowered 4 → 2** (each PAA expansion level adds a per-call charge; depth 4 could triple SERP costs)
- Topic Mode T2 volume filter (`search_volume >= 50`) moved into the API call instead of client-side post-filtering
- Added target normalization rules (bare domain vs full URL) to `endpoints.md` and both workflows
- Added "Labs data is not live" caveat to Honesty rules
- Added CI validation workflow (version consistency, spec limits, JSON validity, banned tool names)

## [3.2.3] — 2026-04-20

Initial public release. (Versions 3.0-3.2.2 were internal pre-release iterations; 3.0 → 3.1 fixed a critical `target1`/`target2` semantic bug in Domain Intersection gap mode.)

Production-grade content gap analysis skill for Claude. Multi-language — works in any market DataForSEO supports (200+), with English and Polish as first-class supported languages.

### Features

- **Two auto-detected modes:**
  - **Domain Mode** — your domain vs 2-5 competitors. 5-dimensional gap analysis (keyword, topic cluster, format, information gain, AI visibility), funnel mapping, 12-week content calendar. Cost: $1-5 per standard analysis.
  - **Topic Mode** — single seed keyword → full content plan built from top 15 ranking pages. 3-tier article-worthiness filter. Cost: $0.40-1.50 per analysis.
- **Optional GSC cross-check** — splits findings into New / Refresh / Already-ranking / Rework buckets (requires Google Search Console MCP connected)
- **Real DataForSEO API data** — exact search volumes, keyword difficulty, SERP features, AI Overview citations
- **17 reference files** covering workflows, endpoint docs, scoring, information gain angles, market specifics, setup for all Claude clients
- **4 worked examples** (2 English primary + 2 Polish multi-language demo)
- **Anthropic spec compliant** — SKILL.md under 500 lines, description under 1024 chars, `allowed-tools` declared

### Distribution

- MIT license
- Claude Desktop, Claude Code, and Claude.ai (via Cloudflare Worker proxy) supported
- `install.sh` for one-command setup

[3.3.0]: https://github.com/MarcinZmuda/darn-content-gap-analyzer/releases/tag/v3.3.0
[3.2.3]: https://github.com/MarcinZmuda/darn-content-gap-analyzer/releases/tag/v3.2.3
