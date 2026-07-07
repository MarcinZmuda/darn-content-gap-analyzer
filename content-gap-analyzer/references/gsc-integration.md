# GSC integration (optional)

Google Search Console integration is an **optional enhancement** in Darn. If user has GSC MCP connector enabled and their site verified in GSC, Darn can cross-check findings against their real ranking data — showing what they already rank for, what needs refresh, and what's genuinely new.

Without GSC, Darn works normally (based on DataForSEO estimates). With GSC, output gets a third dimension: **New / Refresh / Already ranking**.

## Why GSC matters for content gap analysis

DataForSEO gives you what the **market** looks like (SERP positions, volumes, KD). GSC gives you what **your site** looks like from Google's perspective (your actual queries, impressions, CTR, positions). Combining them:

- Domain Mode: Phase D2 finds keywords competitors rank for that "you don't" — but "you don't" is inferred from DataForSEO domain crawl. GSC gives **exact ground truth** (you might rank position 47 on a keyword DataForSEO didn't index for you yet). This turns weak "write new article" recommendations into strong "refresh this existing page" recommendations when GSC shows you're already at position 15 with 340 impressions.

- Topic Mode: Phase T3 finds 518 article topics around "rozwód". Without GSC, user has to manually check "do I already have an article about this?" for each topic. With GSC, Darn automatically categorizes:
  - **New** — no query in GSC → truly new content
  - **Refresh** — query exists but position >10, low CTR → existing article needs update
  - **Already ranking** — position 1-10 with decent CTR → skip, don't waste writing effort

## Connector options (user chooses one)

Darn works with any MCP that exposes GSC `search_analytics` endpoint. Three popular options as of 2026:

### Option 1 — AminForou/mcp-gsc (open source, free)

- GitHub: `github.com/AminForou/mcp-gsc`
- 20 built-in tools (quick wins, content decay, cannibalization, CTR analysis, etc.)
- OAuth browser flow
- Install via `uvx mcp-search-console`
- **Best for:** users who want full feature set, don't mind one-time CLI setup
- Works in Claude Desktop (not Claude.ai web — local server)

### Option 2 — Windsor.ai (paid, no-code)

- URL: `mcp.windsor.ai`
- No-code OAuth flow, works in Claude.ai web
- $0.99 first month trial, then subscription
- Also gives access to Google Ads, GA4, LinkedIn Ads, etc.
- **Best for:** Claude.ai web users, agencies managing multiple clients, users who want to combine GSC with other data sources

### Option 3 — Houtini Better Search Console (open source, free)

- GitHub: `github.com/houtini-ai/better-search-console`
- Local SQLite cache — no 1000-row limit
- 16 pre-built insights + SQL querying
- Claude Desktop only
- **Best for:** large sites (>1000 ranking queries), SEO professionals who want SQL flexibility

Other MCP servers work too — Darn just needs `search_analytics` endpoint.

## How Darn uses GSC data

### Phase D2.5 (Domain Mode — after gap detection)

After Phase D2 (Domain Intersection) produces gap keywords, Darn calls GSC for the target domain to get its real query list:

```
gsc.search_analytics(
  siteUrl: target_domain,
  startDate: 90 days ago,
  endDate: today,
  dimensions: ["query", "page"],
  rowLimit: 5000
)
```

Then cross-matches with gap keywords from Phase D2. **This table is the single source of truth for GSC thresholds — both modes (D2.5 and T2.5) use it:**

| GSC result | Label | Action |
|---|---|---|
| Not in GSC | `new_topic` | Stays in gap list / plan — write new article |
| Position 1-10 AND impressions ≥ 100 | `already_ranking` | **Drop** (false positive — DataForSEO's database lags) |
| Position 11-50 | `refresh` | Keep, flag "update existing: [URL]" |
| Position 51-100 | `weak_presence` | Keep, flag "major rework needed" |
| In GSC but impressions < 100 | `marginal` | Treat as normal new topic (too weak to count as "ranking") |

The `impressions ≥ 100` qualifier matters: a position-8 query with 12 impressions is not "already ranking" — dropping it would discard a real opportunity.

Output: gap list enriched with 5-way labels (in practice 4 roadmap buckets — `marginal` folds into `new_topic`). Refresh bucket includes the actual URL currently ranking, so user can go update it directly.

### Phase T2.5 (Topic Mode — after keyword extraction)

After Phase T2 (extract keywords per top 15 URLs) and before Phase T3 (filtering), Darn cross-checks user's site against the extracted keyword universe.

Prerequisite: user provided their domain (optional in Topic Mode — if they haven't, skip this phase).

```
gsc.search_analytics(
  siteUrl: user_domain,
  startDate: 90 days ago,
  endDate: today,
  dimensions: ["query", "page"],
  rowLimit: 5000
)
```

For each keyword in the filtered universe, check if user ranks for it — using the same threshold table as Phase D2.5 above (`new_topic` / `already_ranking` / `refresh` / `weak_presence` / `marginal`).

Final content plan has 4 buckets:
- **Write new** (most roadmap items)
- **Refresh existing** (URL listed — user goes to that URL and expands it)
- **Weak presence, major rework** (URL listed — not worth refresh, might rewrite)
- **Already ranking well, skip** (URL listed — informational only, dropped from plan)

## How to enable in Darn

User has two prerequisites:

1. **GSC MCP connected to Claude** (any of the 3 options above, or another)
2. **Site verified in their GSC account** — property ownership confirmed

In conversation, Darn detects GSC availability:

> "Do you have Google Search Console data for [your-domain]? If yes, I can cross-check the gap keywords against your actual rankings to identify refresh candidates and avoid recommending content you already rank for. Takes ~30 seconds extra, adds a 'New / Refresh / Already Ranking' split to the output."

User can answer:
- "Yes, use GSC" → Darn calls the GSC MCP
- "No GSC" → Darn proceeds without this phase
- "I don't have GSC set up" → Darn suggests installing (links to this reference)

## Cost

GSC API calls are **free** (Google's own service, no usage costs). User only pays for:
- DataForSEO queries (as normal)
- GSC MCP subscription if using Windsor.ai ($0.99-$29/mo)

Open-source options (AminForou, Houtini) are $0 infrastructure cost.

## Privacy note

GSC data is **your own site's data**. Darn reads it in your session only, doesn't store or transmit to third parties. Stay in MCP security model — same as DataForSEO access.

## Troubleshooting

### "GSC MCP connected but returns empty"

- Site not verified for this Google account — check `siteUrl` matches what GSC has
- Property type mismatch — `sc-domain:example.com` vs `https://example.com/` — try both
- Site too new (<16 days) — GSC needs data collection window

### "Darn says my domain doesn't match any GSC property"

- User owns `example.com` but GSC has `sc-domain:example.com` — fuzzy match. Confirm with user.
- Multiple properties in GSC (www vs non-www, http vs https) — pick the one that gets traffic

### "GSC shows thousands of keywords, too many to process"

- Darn by default pulls top 5000 by impressions (90-day window)
- If site bigger, narrow date range or filter by topic in query dimension
- Consider using Houtini option (SQLite cache handles 100k+ rows without API limit)

### "Output shows 'refresh' for a URL I already deleted"

- GSC data has 2-3 day lag
- Redirects pass query history to new URL but GSC still shows old
- Manual verification always wins over tool output

## Integration checklist for users

Before running Darn with GSC:

- [ ] GSC MCP connector added to Claude (one of 3 options)
- [ ] Claude can see `gsc_search_analytics` or similar tool in its tool list (ask Claude to "list available GSC tools" to verify)
- [ ] Your site is verified in GSC
- [ ] You know your site's `siteUrl` format (with or without protocol, domain prefix)

If all checked, mention in your Darn prompt: "Use GSC for [my-domain.pl] to cross-check."
