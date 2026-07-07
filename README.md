# Darn — Content Gap Analyzer

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Skill version](https://img.shields.io/badge/skill-v3.3.0-blue)](./CHANGELOG.md)
[![DataForSEO](https://img.shields.io/badge/DataForSEO-MCP-green)](https://dataforseo.com/apis)

**Darn** — production-grade content gap analysis as a Claude Skill. Uses the DataForSEO MCP server to return real search volumes, keyword difficulty, SERP features including AI Overview detection, and automatic keyword gap detection — not guesses from training data.

> **Naming:** "Darn" is the product name. The skill folder and skill ID is `content-gap-analyzer` (for install and search compatibility across skill registries).

Works in Claude.ai (web/mobile), Claude Desktop, and Claude Code. Multi-language — works in any market DataForSEO supports (200+), with English and Polish as first-class supported languages.

## What Darn does

Two operating modes, auto-detected from input:

### Domain Mode — "my site vs competitors" ($1-5/analysis)

1. **Load project context** — ICP, competitors, brand voice (saves 5 minutes of setup every run)
2. **Competitor discovery and validation** — 4-check filter for SERP competitors
3. **Keyword gap detection** — Domain Intersection per competitor
4. **GSC cross-check** (optional) — splits findings into New / Refresh / Already Ranking
5. **Cluster expansion** — semantic universe via Keyword Suggestions + Related Keywords
6. **SERP deep inspection with AI Overview detection** — Dimension 5 (AI visibility) analysis
7. **Bulk keyword difficulty** — KD 0-100 for all candidates
8. **Cluster, score, prioritize** — 4-axis scoring (Demand × Value × Winnability × Funnel Need)
9. **Information gain angle for top clusters** — required field (clusters without angle get demoted)
10. **Delivery** — report + 12-week content calendar + article briefs

### Topic Mode — "plan content from a keyword" ($0.40-1.50/analysis)

1. **SERP snapshot** — top 15 URLs ranking for your seed keyword
2. **Extract ranked keywords per URL** — complete keyword footprint for each top-15 page
3. **GSC exclusion** (optional) — drop topics you already rank for
4. **Article-worthiness filter** — 3-tier classification (T1: high-confidence blog topics; T2: commercial-info hybrid; T3: manual review)
5. **Bulk keyword difficulty** + **SERP inspection** on top candidates
6. **Cluster, score, prioritize** with co-occurrence bonus (validated topic demand)
7. **Delivery** — page-level landscape + 3-tier content plan + pillar/supporting architecture

Use Domain Mode when you have an established site + competitors. Use Topic Mode for pre-launch research, new topic cluster scoping, or niche evaluation.

## What makes Darn different

Most content gap skills/tools fall into one of three camps:

- **Vague**: "find content gaps" → generic blog post ideas with no data
- **Shallow**: return keyword lists without clustering, prioritization, or business context
- **Expensive**: require Ahrefs/Semrush subscriptions ($99-299/month)

Darn:

- **Two entry points** — Domain Mode (vs competitors) OR Topic Mode (from a keyword). Most tools force you into one or the other.
- **Real API calls, real numbers** — DataForSEO returns exact search volumes and competitor positions, not estimates. Pay-as-you-go ($0.40-5 per typical analysis vs $129/month Ahrefs).
- **5 gap dimensions** — keyword gap, topic cluster gap, format gap, information gain gap, AI visibility gap. Most tools only cover dimension #1.
- **Information gain required** — Google's 2022 information-gain patent and AI Overviews both reward unique contributions. Clusters without identified angle (first-party data, expert quote, contrarian stance, framework, niche, or freshness) get demoted from the roadmap.
- **Funnel stage mapping** — Awareness / Consideration / Decision / Retention as orthogonal axis. Often reveals bigger gaps than keyword analysis alone.
- **GSC integration (optional)** — cross-check findings against your actual rankings. Drops "write new" recommendations for topics you already cover, flags refresh candidates with exact URLs.
- **GEO/AI Visibility section** — explicit analysis of AI Overview citations.
- **12-week content calendar** in the deliverable, not just a keyword list.
- **Multi-language out of the box** — works in any market DataForSEO supports (200+). English and Polish as first-class tested languages; German, Spanish, French, Japanese, etc. all work. Claude matches output language to market language — Polish analysis produces Polish briefs, English analysis produces English briefs. Repo ships with Polish reference defaults (author is Poland-based) but all market settings are overridable per analysis.

## Install (Claude.ai)

1. Download or clone this repo
2. Zip the `content-gap-analyzer/` folder (or grab [releases](../../releases) if available)
3. Claude.ai → Settings → Customize → Skills → **Create skill** → upload zip
4. Enable the skill in any conversation

Alternative: copy the `content-gap-analyzer/` folder content into Claude Code's skills directory.

## Install (Claude Desktop / Claude Code)

**Option A — install.sh script (recommended):**

```bash
git clone https://github.com/MarcinZmuda/darn-content-gap-analyzer.git
cd darn-content-gap-analyzer
bash install.sh
```

The script copies the skill to `~/.claude/skills/content-gap-analyzer` and prints next steps (MCP setup, project context, trigger examples).

**Option B — manual git clone:**

The skill lives in the `content-gap-analyzer/` subfolder of this repo — clone to a temp location and copy the subfolder (cloning the repo root directly into `~/.claude/skills/` would nest SKILL.md one level too deep and the skill wouldn't be detected):

```bash
git clone --depth 1 https://github.com/MarcinZmuda/darn-content-gap-analyzer.git /tmp/darn
mkdir -p ~/.claude/skills
cp -r /tmp/darn/content-gap-analyzer ~/.claude/skills/content-gap-analyzer
rm -rf /tmp/darn
```

**Option C — Claude Code plugin marketplace:**

```
/plugin marketplace add MarcinZmuda/darn-content-gap-analyzer
```

## Prerequisites

1. **DataForSEO account** — [sign up](https://dataforseo.com/register) ($1 free credit, $50 minimum first deposit for production use)
2. **API credentials** from [API Access tab](https://app.dataforseo.com/api-access) (NOT dashboard login)
3. **MCP connection to Claude:**
   - Claude Desktop / Claude Code: see [references/setup.md](./content-gap-analyzer/references/setup.md)
   - Claude.ai: needs a Cloudflare Worker proxy because Claude.ai custom connectors don't support Basic Auth yet ([workaround in SETUP-CLAUDE-AI.md](./SETUP-CLAUDE-AI.md))

## Configure for your project

Copy [`content-gap-analyzer/references/project-context.md`](./content-gap-analyzer/references/project-context.md) → fill in your domain, ICP, competitors, brand voice, goals, budget. The skill loads this first and skips setup questions on subsequent runs.

Template covers:
- Target domain + market + language
- ICP (ideal customer profile)
- Direct competitors + SERP competitors + noise domains to exclude
- Brand voice rules
- Business goal + KPIs
- Current content stack
- DataForSEO budget per analysis
- First-party data and expert voices available (for information-gain angles)

## Quick start prompts

```
Run content gap analysis for [your-domain.com] vs [competitor1.com], [competitor2.com]
```

```
Znajdź luki contentowe dla [domena.pl] względem [konkurent1.pl], [konkurent2.pl]
```

```
What topics should I cover that competitor.com ranks for and I don't?
```

With `project-context.md` filled:

```
Run content gap analysis on the standard competitor set
```

## Cost

**Domain Mode:**

| Project size | Competitors | Keywords analyzed | Typical total |
|---|---|---|---|
| Small blog | 3 | ~500 | $0.80-1.50 |
| Mid SaaS | 4 | ~2,000 | $1.50-3.00 |
| Large publisher | 5 | ~10,000 | $4-10 |
| Enterprise e-commerce | 5+ | 30,000+ | $15-30+ |

**Topic Mode:**

| Scope | Top URLs pulled | Keywords analyzed | Typical total |
|---|---|---|---|
| Narrow keyword | 10 | ~400 | $0.30-0.50 |
| Standard keyword | 15 | ~1,200 | $0.40-0.80 |
| Broad keyword | 15-20 | ~2,500 | $0.60-1.50 |

Topic Mode is typically ~3-5× cheaper than Domain Mode (and ~20× cheaper than enterprise-scale Domain Mode runs) — you can run 10+ Topic Mode analyses per day on trivial budget. The skill always confirms cost with user before first paid call and shows running total per phase.

## Structure

```
darn-content-gap-analyzer/
├── .claude-plugin/
│   └── marketplace.json                # Plugin manifest (version, skills, MCP deps)
├── README.md
├── AUDIT.md                            # Full code & pipeline audit
├── CHANGELOG.md                        # Keep-a-Changelog, semver
├── CONTRIBUTING.md
├── LICENSE                             # MIT
├── SETUP-CLAUDE-AI.md                  # Cloudflare Worker proxy guide for Claude.ai
├── install.sh                          # One-command install to ~/.claude/skills/
├── evals/
│   └── test-queries.json               # 20 trigger accuracy eval queries
├── .github/workflows/
│   └── validate.yml                    # CI: version/spec/consistency checks
├── scripts/
│   └── validate.sh                     # Local runner for the same checks
└── content-gap-analyzer/
    ├── SKILL.md                        # 470 lines — mode detection + shared Phase 6-8
    └── references/
        ├── domain-mode-workflow.md     # Phase D0-D5 full workflow
        ├── topic-mode-workflow.md      # Phase T0-T5 full workflow
        ├── topic-mode-filtering.md     # Tier 1/2/3 article-worthiness filter
        ├── gsc-integration.md          # Optional GSC cross-check (Phase D2.5/T2.5)
        ├── market-specifics.md         # Per-market aggregator filtering (PL/US/UK/DE/ES/FR)
        ├── worked-examples.md          # 4 walkthroughs (2 EN + 2 PL multi-language demo)
        ├── troubleshooting.md          # Common issues and fixes
        ├── project-context.md          # TEMPLATE — fill per project
        ├── setup.md                    # DataForSEO MCP connection
        ├── dimensions.md               # 5 gap dimensions explained
        ├── funnel-analysis.md          # Funnel stage mapping
        ├── endpoints.md                # DataForSEO API reference (both modes)
        ├── competitor-validation.md    # 4-check SERP competitor filter
        ├── prioritization.md           # Clustering + 4-axis scoring
        ├── information-gain.md         # Six angles + LLM prompts
        ├── report-template.md          # Deliverable structure
        └── api-templates.md            # curl/Python fallback (no MCP)
```

Total: ~4000 lines across 17 reference files + ~460-line SKILL.md skeleton. Anthropic-spec compliant (SKILL.md under 500 lines, description under 1024 chars).

## For developers

**Test trigger accuracy:**

The repo includes `evals/test-queries.json` — 20 queries (17 should-trigger × 2 modes + 3 should-not-trigger). Use these to verify description quality after any frontmatter edit. Format follows Anthropic skill-creator eval pattern.

**Code and pipeline audit:**

A full audit of the codebase and analysis pipeline (bugs found and fixed, consistency rules, optimization backlog) lives in [AUDIT.md](./AUDIT.md).

**Contributing to structure:**

- New phase content → add to `references/domain-mode-workflow.md` or `references/topic-mode-workflow.md`, not SKILL.md
- New worked example → extend `references/worked-examples.md`
- New troubleshooting entry → extend `references/troubleshooting.md`
- Keep SKILL.md body under 500 lines

## Author

Built by **[Marcin Żmuda](https://marcinzmuda.com)** — SEO practitioner based in Poland. More work, writing, and contact info at [marcinzmuda.com](https://marcinzmuda.com).

For bug reports and PRs, use [GitHub issues](https://github.com/MarcinZmuda/darn-content-gap-analyzer/issues).

## License

MIT — see [LICENSE](./LICENSE). Use it, fork it, improve it. PRs welcome.

## Contributing

See [CONTRIBUTING.md](./CONTRIBUTING.md). Bug reports and PRs are especially welcome in three areas:

- **Market defaults** — PRs for other countries beyond Poland (German, French, Spanish etc.)
- **DataForSEO endpoint updates** — DataForSEO ships new endpoints regularly
- **Information gain angles** — more prompt templates for specific industries

## Changelog

See [CHANGELOG.md](./CHANGELOG.md). Current version: **v3.3.0**.
