# DataForSEO endpoints reference

Every endpoint the workflow uses, with exact parameters and typical costs. Polish defaults shown — swap codes for other markets. **This file is the single source of truth for per-call costs** — phase overviews elsewhere reference these numbers.

## Tool naming note

Tool names below match the **official DataForSEO MCP server** (`mcp.dataforseo.com`): no `_live` suffix, and SERP is exposed as `serp_organic_live_advanced`. Other MCP server builds (e.g. the `dataforseo-mcp-server` npm package) may name tools slightly differently — if a call fails, list available tools and match by the endpoint part of the name.

## Target normalization (do this before every call)

- **Domain-level targets** (`competitors_domain`, `domain_intersection`, domain-mode `ranked_keywords`): pass the bare domain — strip `https://`, trailing slash, and usually `www.` (`https://faktura.app/` → `faktura.app`).
- **URL-level targets** (Topic Mode `ranked_keywords`): pass the **full URL including protocol**, exactly as returned by the SERP call.

Getting this wrong returns empty results or API errors that look like "no gaps found".

## Locations and languages

See the codes table in `market-specifics.md` (single source of truth — 17 markets). Full list: [DataForSEO locations endpoint](https://docs.dataforseo.com/v3/serp/google/locations/).

---

## Phase 1 — Competitor discovery

### `dataforseo_labs_google_competitors_domain`

```
target: "example.pl"
location_code: 2616
language_code: "pl"
limit: 20
intersections: true
order_by: ["intersections,desc"]
```

**Cost:** ~$0.01 per call (returns up to 1000).

**Output fields:** `intersections` (keyword overlap count), `avg_position`, `intersections_percentage`, `organic_keywords_count`, `paid_keywords_count`, `ftv_organic` (estimated monthly traffic value USD).

---

## Phase 2 — Keyword gap (CORE)

### `dataforseo_labs_google_domain_intersection`

**Gap-mode semantics (CRITICAL):** when `intersections: false`, the API returns keywords where **target1 ranks but target2 doesn't**. Counterintuitive, easy to get wrong.

Per DataForSEO official docs: *"specify the domain you want to find keyword gaps for as target2."*

So in gap mode:
- `target1` = competitor (has rankings)
- `target2` = your domain (we're finding its gaps)

**Gap-mode parameters (the correct pattern):**

```
target1: "competitor.pl"          # competitor — has rankings
target2: "your-domain.pl"         # you — finding gaps for
location_code: 2616
language_code: "pl"
include_serp_info: true
include_clickstream_data: false
intersections: false              # gap mode
limit: 1000
filters: [
  ["first_domain_serp_element.rank_group", "<=", 10]
]
order_by: ["first_domain_serp_element.etv,desc"]
```

**Filter caveat:** In `intersections: false` mode, `second_domain_serp_element` is null/empty (that's what "gap" means — target2 has no SERP element). You can't filter on it. The useful filters are all on `first_domain_serp_element` (competitor's position, volume, ETV).

**Cost:** ~$0.01 per call.

**Output per keyword:** `keyword_data.keyword`, `keyword_data.keyword_info.search_volume`, `keyword_data.keyword_info.cpc`, `keyword_data.keyword_info.competition`, `keyword_data.keyword_info.keyword_difficulty`, `keyword_data.keyword_info.main_intent`, `first_domain_serp_element` (competitor's position, URL, ETV), `second_domain_serp_element` = null in gap mode, `keyword_data.serp_info.serp_features` (AIO, FS, PAA presence).

**Strategy:** Run once per competitor (swap target1 each time, keep target2 as your domain). Merge, dedupe. Keyword in 2+ competitors' gap lists = stronger signal.

**Optional second pass for partial gaps** (your domain ranks weakly — position 11-100). Keeps the same target convention as gap mode (`target1` = competitor, `target2` = you):

```
target1: "competitor.pl"           # competitor — ranks top 10
target2: "your-domain.pl"          # you — rank 11-100 (weak)
intersections: true                # where BOTH rank
filters: [
  ["first_domain_serp_element.rank_group", "<=", 10],
  "and",
  ["second_domain_serp_element.rank_group", ">=", 11],
  "and",
  ["second_domain_serp_element.rank_group", "<=", 100]
]
order_by: ["first_domain_serp_element.etv,desc"]
```

Reveals "weak position" gaps where refresh/optimize could push to top 10 (easy wins).

---

## Phase 3 — Cluster expansion

### `dataforseo_labs_google_keyword_suggestions`

```
keyword: "head term"
location_code: 2616
language_code: "pl"
include_serp_info: true
include_seed_keyword: true
limit: 100
filters: [["keyword_data.keyword_info.search_volume", ">=", 50]]
order_by: ["keyword_data.keyword_info.search_volume,desc"]
```

**Cost:** ~$0.02 per call.

### `dataforseo_labs_google_related_keywords`

```
keyword: "head term"
location_code: 2616
language_code: "pl"
depth: 2
include_seed_keyword: false
limit: 200
```

**Cost:** ~$0.03 at depth 2.

### `dataforseo_labs_google_keyword_ideas`

```
keywords: ["seed1", "seed2", "seed3"]
location_code: 2616
language_code: "pl"
include_serp_info: true
limit: 100
```

**Cost:** ~$0.05 with 10 seeds.

---

## Phase 4 — SERP deep inspection

### `serp_organic_live_advanced`

```
keyword: "head term"
location_code: 2616
language_code: "pl"
device: "desktop"
os: "windows"
depth: 20
people_also_ask_click_depth: 2
```

**Cost:** ~$0.002 per call base. **PAA click depth adds a charge per expansion level** (roughly one extra SERP-page cost per click level), so `people_also_ask_click_depth: 2` can double-to-triple the per-call cost. Keep at 2 by default; raise to 3-4 only when FAQ harvesting for briefs justifies it and budget allows.

**Output:** complete SERP with `items[]` (every result with type), `item_types[]`. For `type == "ai_overview"`: `text` (AIO content), `references[]` (cited domains/URLs). For `type == "people_also_ask"`: `items[]` with question and answer.

**Dimension 5 detection (pseudocode):**
```
aio = next((i for i in items if i.type == "ai_overview"), None)
if aio:
    cited_domains = [ref.domain for ref in aio.references]
    target_cited = target_domain in cited_domains
    competitors_cited = [c for c in competitors if c in cited_domains]
```

---

## Phase 5 — Bulk Keyword Difficulty

### `dataforseo_labs_bulk_keyword_difficulty`

```
keywords: ["kw1", "kw2", ..., "kw1000"]
location_code: 2616
language_code: "pl"
```

**Cost:** ~$0.01 for whole batch (regardless of count up to 1000). Very cheap; always run.

---

## Topic Mode — ranked keywords per URL (the core Topic Mode operation)

Unlike Domain Mode (which compares domains), Topic Mode extracts every keyword that a specific **URL** ranks for. This is the mechanism that turns "top 15 pages for keyword X" into "complete content landscape around topic X".

### `dataforseo_labs_google_ranked_keywords` — URL mode

```
target: "https://example.pl/specific-article-url"   # FULL URL, not domain
location_code: 2616
language_code: "pl"
load_rank_absolute: true
limit: 500
filters: [
  ["ranked_serp_element.serp_item.rank_group", "<=", 30],
  "and",
  ["keyword_data.keyword_info.search_volume", ">=", 50]
]
order_by: ["keyword_data.keyword_info.search_volume,desc"]
```

**Critical:** `target` must be the full URL (including protocol). DataForSEO auto-detects URL-level vs domain-level queries based on the target format.

**Filters used:**
- `rank_group <= 30` — only keywords where the URL ranks top 30 (position 31+ is noise, not signal of authority)
- `search_volume >= 50` — skip low-volume keywords (saves processing, they're rarely worth targeting)

**Cost:** ~$0.02 per URL. Running on 15 URLs = ~$0.30 total.

**Output fields per keyword:**
- `keyword_data.keyword` — the query
- `keyword_data.keyword_info.search_volume`
- `keyword_data.keyword_info.keyword_difficulty`
- `keyword_data.keyword_info.cpc`
- `keyword_data.keyword_info.main_intent`
- `keyword_data.keyword_info.foreign_intent[]`
- `ranked_serp_element.serp_item.rank_group` — URL's position for this keyword
- `ranked_serp_element.serp_item.rank_absolute`
- `ranked_serp_element.serp_item.etv` — estimated traffic value
- `ranked_serp_element.serp_info.serp_features` — AIO/PAA/FS presence on this keyword's SERP

**Usage pattern for Topic Mode Phase T2:**

```python
# Pseudocode
top_urls = phase_t1_serp_results[:15]  # top 15 URLs from SERP

url_keyword_maps = {}
for url in top_urls:
    result = ranked_keywords(target=url, ...)
    url_keyword_maps[url] = [
        {
            "keyword": item.keyword,
            "volume": item.search_volume,
            "position": item.rank_group,
            "intent": item.main_intent,
            "serp_features": item.serp_features,
        }
        for item in result.items
    ]

# Dedupe across URLs + track co-occurrence
all_keywords = {}
for url, kw_list in url_keyword_maps.items():
    for kw in kw_list:
        if kw.keyword not in all_keywords:
            all_keywords[kw.keyword] = {**kw, "urls": [], "cooccurrence": 0}
        all_keywords[kw.keyword]["urls"].append(url)
        all_keywords[kw.keyword]["cooccurrence"] += 1
```

**Why URL-level (not domain-level) for Topic Mode:**

Domain-level `ranked_keywords` returns all keywords the domain ranks for across all its pages (thousands). URL-level returns only keywords that **this specific page** ranks for (dozens to hundreds). Since we're asking "what topics does this article cover?", URL-level is the correct answer. Domain-level would return "what topics does this site cover?" — too broad for content planning around a single seed keyword.

---

## Optional — Ranked keywords for target (easy wins detection)

Used in SKILL.md Phase 6 (cluster scoring) to identify pages ranking 11-30 that can be pushed to top 10 with refresh/optimization. Cheapest ROI in the whole workflow.

### `dataforseo_labs_google_ranked_keywords`

```
target: "your-domain.pl"
location_code: 2616
language_code: "pl"
load_rank_absolute: true
limit: 1000
filters: [
  ["ranked_serp_element.serp_item.rank_group", "<=", 30],
  "and",
  ["ranked_serp_element.serp_item.rank_group", ">=", 11]
]
order_by: ["keyword_data.keyword_info.search_volume,desc"]
```

**Cost:** ~$0.02. These are refresh-and-optimize candidates — fastest ROI.

---

## Filter syntax cheat-sheet

```
# Volume minimum
[["keyword_data.keyword_info.search_volume", ">=", 50]]

# Volume range
[
  ["keyword_data.keyword_info.search_volume", ">=", 100],
  "and",
  ["keyword_data.keyword_info.search_volume", "<=", 5000]
]

# KD ceiling
[["keyword_data.keyword_info.keyword_difficulty", "<=", 30]]

# Intent
[["keyword_data.keyword_info.main_intent", "in", ["commercial", "transactional"]]]

# Exclude branded
[["keyword_data.keyword_info.keyword", "not_like", "%competitor_brand%"]]

# Multi-condition with OR
[
  [["a", "=", "x"], "or", ["a", "=", "y"]],
  "and",
  ["b", ">", 100]
]
```

---

## Cost budgets

| Project | Competitors | Keywords | Total |
|---|---|---|---|
| Small blog | 3 | ~500 | $0.80-1.50 |
| Mid SaaS | 4 | ~2 000 | $1.50-3.00 |
| Large publisher | 5 | ~10 000 | $4-10 |
| Enterprise e-commerce | 5+ | 30 000+ | $15-30+ |

Always confirm cost upfront. Show running total per phase.
