# Domain Mode — full workflow reference

Domain Mode is the original Darn workflow for comparing a target domain against competitors to find content gap opportunities. Use when user has both a domain and competitor domains.

**Phases D0 through D5** are Domain Mode specific. Per-call costs quoted below are approximate — `endpoints.md` is the single source of truth for costs. They converge with Topic Mode at shared Phase 6 (clustering and scoring). See `../SKILL.md` for Phase 0 (mode detection) and Phase 6-8 (shared delivery).

---

## Phase D0 — Load project context (always first)

Before any API calls:

### 1. Check if user has a project context

Ask once (skip this step if project context already visible in conversation or previously established):

> "Do you have a project-context filled in for this domain? If yes — paste it now. If no — we'll fill in the 6 key fields together in 2 minutes before starting analysis. The fields we need are: target domain, market, ICP, 3-5 competitors, business goal, budget cap."

### 2. If user pastes context

Extract target domain, market, default competitors, ICP, brand voice, business goal, budget cap. Accept any format — filled template from `project-context.md`, freeform notes, previous analysis output.

### 3. If user has nothing

Walk through the 6 fields in one message (not one question at a time). Use `project-context.md` as reference for what to ask. Offer to save the filled context to a markdown file at end of analysis so user can reuse next time.

### 4. If user has memory enabled

Offer to store project context in memory for future chats — makes subsequent analyses 5 minutes shorter.

### 5. Confirm scope in one turn before moving to Phase D1

**Normalize domains first:** strip `https://`, trailing slash, and usually `www.` from target and competitor domains before any API call (`https://faktura.app/` → `faktura.app`). Labs endpoints expect bare domains — unnormalized input returns empty results that look like "no gaps". See `endpoints.md`.

- Target domain
- Competitors (default from context, can override per analysis)
- Market (`location_code` + `language_code` — default from context)
- Topic focus (optional — whole site or specific cluster)
- Business goal (default from context)
- Budget cap for this analysis

**Note on project-context.md file location:** The template in `project-context.md` is reference material showing what fields to fill. Users don't need to edit files inside the skill folder — they can paste filled context directly into chat, or save it as an artifact/document outside the skill folder for reuse. This works the same in Claude.ai, Claude Desktop, and Claude Code.

**Timing:** With context loaded, Phase D0 takes 30 seconds. Without it, 2-4 minutes for first-time setup.

---

## Phase D1 — Competitor discovery and validation (5–10 min, ~$0.15)

If competitors weren't supplied or context-supplied, discover via:

```
dataforseo_labs_google_competitors_domain:
  target: target_domain
  location_code: 2616         # adapt per market
  language_code: "pl"
  limit: 20
  intersections: true
  order_by: ["intersections,desc"]
```

Validate any supplied competitors — apply 4-check filter (SERP overlap, intent overlap, format overlap, audience overlap). See `competitor-validation.md`.

Confirm 3–5 competitors with user before Phase D2.

---

## Phase D2 — Keyword gap detection (10–15 min, ~$0.10–0.20)

Core Domain Mode operation. Run Domain Intersection per competitor in gap mode.

### Critical semantic note on target1/target2

Per DataForSEO docs, when `intersections: false`, the API returns keywords where **target1 ranks but target2 doesn't**. So:

- `target1` = **competitor** (the one with rankings)
- `target2` = **your domain** (the one we want to find gaps for)

**This is opposite of intuition.** Get it wrong and you'll get your domain's keywords back instead of gap keywords. DataForSEO docs: *"specify the domain you want to find keyword gaps for as target2"*.

### Call template

```
dataforseo_labs_google_domain_intersection:
  target1: competitor_domain      # competitor — has rankings
  target2: your_domain            # you — finding gaps for
  location_code: 2616
  language_code: "pl"
  include_serp_info: true
  intersections: false            # gap mode: target1 ranks, target2 doesn't
  limit: 1000
  filters: [
    ["first_domain_serp_element.rank_group", "<=", 10]
  ]
  order_by: ["first_domain_serp_element.etv,desc"]
```

**Note on the filter:** In gap mode (`intersections: false`), target2's SERP elements are null/empty by API design — that's what "gap" means. So you can't filter on `second_domain_serp_element.rank_group`. The only useful filter here is on `first_domain_serp_element` (competitor's position, volume, ETV, etc.).

### Execution

Run once per competitor (swap `target1` each time, `target2` stays as your domain). Merge and dedupe. A keyword appearing in 2+ gap lists = validated demand → priority bonus.

### Partial gaps (optional second pass)

For keywords where target ranks but weakly (position 11-100): a separate pass with `intersections: true`, same target convention as gap mode (`target1` = competitor, `target2` = you), filters `first_domain_serp_element.rank_group <= 10 AND second_domain_serp_element.rank_group >= 11 AND second_domain_serp_element.rank_group <= 100`. See `endpoints.md` Phase 2 for the exact template. Optional second pass — budget permitting.

---

## Phase D2.5 — GSC cross-check (optional, 30 sec, free)

If user has Google Search Console MCP connected (any of 3 options — see `gsc-integration.md`), run this phase. Otherwise skip.

### Detect GSC availability

At the start of the conversation, check if Claude has `gsc_search_analytics` or equivalent tool available. If yes, offer:

> "I see you have GSC connected. Should I cross-check the gap keywords against your actual GSC rankings? This splits the gap list into 'truly new', 'refresh existing', and 'already ranking' — makes recommendations much more actionable. Takes ~30 seconds extra, GSC calls are free. (yes/no)"

### If user says yes

```
gsc.search_analytics(
  siteUrl: target_domain,
  startDate: 90 days ago,
  endDate: today,
  dimensions: ["query", "page"],
  rowLimit: 5000
)
```

### Cross-match with gap keywords from Phase D2

For each keyword in the gap list, look up in GSC data (threshold table below mirrors `gsc-integration.md` — that file is authoritative):

| GSC result | Label | Roadmap action |
|---|---|---|
| Not in GSC | `new_topic` | Stays in gap list, write new article |
| Position 1-10, impressions ≥100 | `already_ranking` | **Drop from gap list** (false positive — DataForSEO didn't see it yet) |
| Position 11-50 | `refresh` | Keep in list with "update existing: [URL]" note |
| Position 51-100 | `weak_presence` | Keep in list with "major rework needed" |
| Position in GSC but <100 impressions | `marginal` | Keep in list as normal new topic (too weak to count as "ranking") |

### Output at end of D2.5

Gap list enriched with 4-way split (New / Refresh / Weak Presence / Already Ranking Skip). This makes Phase 8 report far more actionable because user doesn't waste time on "write new" recommendations for topics they're already covered on.

See `gsc-integration.md` for GSC MCP setup, troubleshooting, and privacy notes.

---

## Phase D3 — Cluster expansion (15–30 min, ~$0.75)

For top 20–30 gap keywords, expand semantic universe via:

- `dataforseo_labs_google_keyword_suggestions` (terms containing seed)
- `dataforseo_labs_google_related_keywords` (semantic neighborhood, depth: 2)

See `endpoints.md` for exact parameters.

---

## Phase D4 — SERP deep inspection with AI Overview (20–30 min, ~$0.20)

For top 30 cluster head terms:

```
serp_organic_live_advanced:
  keyword: "head term"
  location_code: 2616
  language_code: "pl"
  device: "desktop"
  depth: 20
  people_also_ask_click_depth: 2
```

**AI Overview detection requires `depth: 20` or higher.** Shallower depth omits AI Overview items. If you need AIO data specifically, don't cut depth below 20 even for cost savings. AIO presence itself costs no extra — it's returned in the standard SERP response when depth is sufficient.

Parse for:

- `item_types[]` — feature presence (ai_overview, featured_snippet, PAA, video, image)
- AI Overview items → extract `references[]` to detect Dimension 5 (AI visibility gap)
- PAA items → harvest questions for FAQ section of briefs
- Top 10 organic → format and length analysis for Dimensions 3 (format) and 4 (info gain)

---

## Phase D5 — Bulk Keyword Difficulty (5 min, ~$0.01 for 1000 kw)

```
dataforseo_labs_bulk_keyword_difficulty:
  keywords: [up to 1000 keywords]
  location_code: 2616
  language_code: "pl"
```

Returns KD 0–100 per keyword. Cheap, batchable. Always run for all candidates.

---

**→ Domain Mode now converges with Topic Mode. Proceed to shared Phase 6 (cluster, score, prioritize) in main SKILL.md.**
