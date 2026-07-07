# Topic Mode — full workflow reference

Topic Mode builds a content plan from a single seed keyword. Use when user doesn't have a specific domain to compare against or wants to scope a new topic cluster from scratch.

**Phases T0 through T5** are Topic Mode specific. They converge with Domain Mode at shared Phase 6. See `../SKILL.md` for Phase 0 (mode detection) and Phase 6-8 (shared delivery). For the article-worthiness filter detail (Tier 1/2/3 logic), see `topic-mode-filtering.md`.

---

## Phase T0 — Scope confirmation (30 seconds, no API cost)

Confirm 4 fields in one message:

1. **Seed keyword** (the topic, e.g. `rozwód`, `email marketing automation`)
2. **Market** — `location_code` + `language_code` (default from project-context if available, else ask; default PL = 2616 + "pl")
3. **Budget cap** — default $1.50, since Topic Mode is cheap
4. **Angle/filter preference** (optional) — if user mentions specific audience or format intent ("B2B only", "blog posts not commercial pages"), note it for Phase T3 filtering

Project-context.md is **not required** for Topic Mode (no target domain needed). If it exists, use it for brand voice and info-gain angles — otherwise skip.

Confirm and proceed:

> "Analyzing topic `[seed]` in [market]. Will pull top 15 ranking pages, extract their full keyword footprints, filter article-worthy topics, cluster them into a content plan. Estimated cost: ~$0.40. Proceed? (yes/no)"

---

## Phase T1 — SERP snapshot: who rules this topic (1 min, ~$0.002)

Pull top 15 organic results for the seed keyword with AI Overview detection:

```
serp_organic_live_advanced:
  keyword: [seed]
  location_code: [market]
  language_code: [lang]
  device: "desktop"
  depth: 20
  people_also_ask_click_depth: 2
```

### Extract

- **Top 15 organic URLs** (exact URL-level, not domains) with their positions
- **Domain of each URL** (may repeat — one domain can have multiple pages in top 15)
- **AI Overview references** if present (cited sources are bonus data)
- **PAA questions** (keep for later — these are ready-made article angles)
- **Item types per organic result** (video, images, etc. — signals format winners)

Store the top 15 URLs as the "page universe" — these are the pages whose keyword footprints we'll mine in Phase T2.

### Sanity check before Phase T2

- If fewer than 5 organic results returned → seed keyword too obscure or SERP dominated by non-organic features. Flag to user, suggest broader seed.
- If top 15 are all from 2-3 domains → topic dominated by a few players (note this, still proceed).
- If top 15 include product/category/shopping pages (not blog posts) → topic is transactional-heavy. Warn user that Topic Mode works best for informational topics; may want to reframe seed.

---

## Phase T2 — Extract ranked keywords per page (5-8 min, ~$0.30)

For each of the top 15 URLs, pull **all keywords that specific URL ranks for** (not the whole domain — the specific page):

```
dataforseo_labs_google_ranked_keywords:
  target: [exact URL from Phase T1]
  location_code: [market]
  language_code: [lang]
  load_rank_absolute: true
  limit: 500
  filters: [
    ["ranked_serp_element.serp_item.rank_group", "<=", 30],
    "and",
    ["keyword_data.keyword_info.search_volume", ">=", 50]
  ]
  order_by: ["keyword_data.keyword_info.search_volume,desc"]
```

**Important parameter note:** Use `target: URL` (not domain) — the **full URL including protocol**, exactly as returned in Phase T1. DataForSEO detects URL-level targets automatically when given a full URL. Filtering volume ≥ 50 **in the API call** (not after) keeps responses small and cheap.

**Cost:** ~$0.02 per URL × 15 URLs = ~$0.30.

**Storage:** For each URL store a list of `{keyword, volume, position, intent, cpc, serp_features}` tuples.

### Filters already applied in the API call

- Volume < 50 excluded (low-value noise) — via `search_volume >= 50` filter
- Positions > 30 excluded (too far to signal topic authority) — via `rank_group <= 30` filter

After Phase T2, you should have **15 URL-to-keyword maps**, typically 50-200 keywords per URL → 1000-3000 total (pre-dedupe).

---

## Phase T2.5 — GSC exclusion (optional, 30 sec, free)

If user has GSC MCP connected AND has provided their own domain (optional in Topic Mode — ask if they want to), cross-check the extracted keyword universe against user's GSC data.

### Prompt user at start of Topic Mode (or at Phase T2.5 if not asked earlier)

> "Do you have a domain where you want to publish this content? If yes and you have GSC connected, I can exclude topics you already rank well for and flag topics where you'd just need to refresh an existing page. Makes the plan much more actionable. (yes + domain / no)"

### If user provides domain + GSC available

```
gsc.search_analytics(
  siteUrl: user_domain,
  startDate: 90 days ago,
  endDate: today,
  dimensions: ["query", "page"],
  rowLimit: 5000
)
```

### Cross-match every keyword from Phase T2 universe against GSC data

Use the threshold table in `gsc-integration.md` (authoritative — same for both modes):

| GSC result | Label |
|---|---|
| Not in GSC | `new_topic` — truly new content opportunity |
| Position 1-10, impressions ≥ 100 | `already_ranking` — drop from plan |
| Position 11-50 | `refresh` — update existing URL (URL captured) |
| Position 51-100 | `weak_presence` — major rework if worth it |
| In GSC, impressions < 100 | `marginal` — treat as normal new topic |

### Output at end of T2.5

Keyword universe enriched with label + existing URL (if any). Phase T3 filtering and Phase 6 clustering use these labels — the final roadmap has 4 buckets instead of 3 tiers × 0 GSC awareness.

Final roadmap bucket split (with GSC):

- **Write new** — Tier 1/2/3 × new_topic
- **Refresh existing** — any tier × refresh (URL listed for user to go update)
- **Major rework** — any tier × weak_presence (URL listed, user decides)
- **Skip — already ranking** — any tier × already_ranking (URL listed, user verifies)

**Without GSC:** Topic Mode proceeds normally, all topics treated as potentially new. Output is useful but user has to manually verify "do I already cover this?" for each.

See `gsc-integration.md` for GSC MCP setup details.

---

## Phase T3 — Filter for article-worthy topics (2 min, no API cost)

Raw extraction returns everything including branded, navigational, local, and pure transactional keywords. Filter to keep only topics where a blog article is the right format.

### Soft filter — EXCLUDE these (hard exclusions)

- **Branded keywords** — contains a specific brand/company name that isn't generic industry vocabulary. Examples to exclude: "kancelaria kowalski rozwód", "infor rozwody", "deel alternative". Keep generic terms: "kancelaria prawna rozwód" (industry vocab, not a brand).
- **Local/geo keywords** — contains city, region, or country qualifier when this makes the keyword too narrow for a broad article. Examples: "rozwód warszawa", "adwokat rozwodowy kraków". Keep: "rozwód w Polsce 2026" (country-level often useful for articles).
- **Pure navigational** — contains "logowanie", "kontakt", "panel", "moj konto", "login", "signup", domain names as searches, etc.
- **Pure download/document requests** — "wzór pozwu rozwodowego pdf", "formularz 500+ pdf download". These need a downloadable resource, not an article. (But "jak napisać pozew o rozwód" → article-worthy.)
- **Branded product searches** — "iphone 15 pro max cena" (too narrow, needs product page).
- **Misspellings and typos** — keep only canonical forms.

### Tier assignment — classify remaining keywords into 3 tiers

**Tier 1 — High-confidence article topics** (typically 60-70% of filtered results):

Criteria (all three must match — `topic-mode-filtering.md` is the authoritative definition):

- Intent: `informational` (from DataForSEO `main_intent`)
- AND one of:
  - Question-based pattern (starts with: `jak`, `ile`, `czy`, `co`, `kiedy`, `gdzie`, `dlaczego`, `how`, `what`, `why`, `when`, `where`, `which`)
  - Or long-tail (≥4 words)
  - Or SERP dominated by blog/guide format (from Phase T1 item analysis)
- AND volume ≥ 100/mo OR co-occurrence ≥ 3 (appears in 3+ of the top-15 URL footprints)

Examples: "ile trwa rozwód", "rozwód z orzeczeniem winy jak przebiega", "co się dzieje z kredytem po rozwodzie"

User action: **write article immediately, high confidence it'll fit**.

**Tier 2 — Commercial-informational hybrid** (typically 20-25%):

Criteria:

- Intent: `commercial` OR mixed commercial+informational
- Topic has both educational and purchase-decision framing
- Examples: "ile kosztuje rozwód 2026", "rozwód adwokat czy radca prawny", "pozew rozwodowy wzór"

User action: **write article combining education with CTA/commercial angle** (pricing guide, service comparison, explainer that converts).

**Tier 3 — Manual review** (typically 5-10%):

Criteria:

- Unclear intent, borderline branded/local/navigational that passed soft filter
- Edge cases: "rozwód kancelaria" (potentially local but could be generic), "rozwód adwokat" (could be service page OR educational guide)

User action: **check SERP manually, decide case by case**.

### Dedupe across URLs

Same keyword appearing in multiple URL footprints = strong signal. Count co-occurrence: keyword appearing in N of 15 URLs = priority bonus (validated topic demand).

**Output of Phase T3:** filtered keyword universe (typically 300-800 keywords after dedup) with tier assigned and co-occurrence count.

For detailed filter logic, brand detection rules, and edge cases, see `topic-mode-filtering.md`.

---

## Phase T4 — Bulk Keyword Difficulty (2 min, ~$0.01)

For all filtered keywords from Phase T3, run bulk KD:

```
dataforseo_labs_bulk_keyword_difficulty:
  keywords: [list of filtered keywords, up to 1000]
  location_code: [market]
  language_code: [lang]
```

Attach KD score to each keyword. Used in Phase 6 (cluster winnability scoring).

---

## Phase T5 — SERP feature scan for top candidates (3-5 min, ~$0.05)

For the top 20-30 keywords (by volume × tier) from Phase T3-T4, pull SERP Advanced to detect AI Overviews, featured snippets, PAA, and format winners:

```
serp_organic_live_advanced:
  keyword: [head keyword]
  location_code: [market]
  language_code: [lang]
  depth: 20
  people_also_ask_click_depth: 2
```

Extract per keyword:

- AIO presence + cited domains
- SERP feature mix
- Top 3 URL format analysis (blog? calculator? video? comparison table?)

This informs Phase 6 scoring (AIO opportunity, format gap) and Phase 8 delivery (format recommendations per cluster).

---

**→ Topic Mode now converges with Domain Mode. Proceed to shared Phase 6 (cluster, score, prioritize) in main SKILL.md.**
