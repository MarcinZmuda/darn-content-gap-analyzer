# Changelog

All notable changes to **Darn** (content-gap-analyzer skill) are documented here. Follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) format and [Semantic Versioning](https://semver.org/).

## [3.2.3] — 2026-04-20

Initial public release.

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

[3.2.3]: https://github.com/MarcinZmuda/darn-content-gap-analyzer/releases/tag/v3.2.3
