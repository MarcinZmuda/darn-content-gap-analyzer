# The five gap dimensions

A modern content gap analysis (2026) examines five dimensions, not just one. Reporting only keyword gaps misses where the real opportunities live, especially in an AI-search environment.

In addition, **Funnel Stage gap** is treated as an orthogonal axis — see `funnel-analysis.md`. Together: 5 dimensions × 4 funnel stages = 20-cell matrix for a full picture.

---

## 1. Keyword gap

**Definition:** Specific search queries competitors rank for in top 10, target does not rank for in top 20.

**DataForSEO detection:** `dataforseo_labs_google_domain_intersection_live` with `intersections: false` in gap mode, where **target1 = competitor** (has rankings) and **target2 = your domain** (where we look for gaps). Filter on `first_domain_serp_element.rank_group <= 10`. See `endpoints.md` Phase 2 for exact parameters and the critical semantic note.

**Sub-types:**
- **Total miss** — competitor ranks top 10, your domain absent from SERP (default output of gap mode)
- **Weak page** — your domain ranks 11-100 (reveal via optional second pass with `intersections: true`)
- **Wrong page** — your domain ranks but for wrong intent (check `main_intent` and compare URL purpose)

**Limitation:** A single-keyword gap is weak signal; a keyword gap inside a cluster gap is strong.

---

## 2. Topic cluster gap

**Definition:** Competitors cover an entire subject area with pillar + supporting pages (topical authority); target has 0–2 shallow pages.

**DataForSEO detection:**
- Run Domain Intersection across multiple seed variations of the topic
- 10+ related keywords all showing competitor ranking while target doesn't = cluster gap
- `dataforseo_labs_google_related_keywords_live` to map full topical neighborhood
- Supplementary check: `site:competitor.com "subtopic"` via Google (5+ pages = cluster coverage)

**Why it matters in 2026:**
- Google's topical authority system rewards depth
- AI models predict follow-up questions ("Query Fan-Out") — sites with cluster coverage get cited more
- Pillar + 12 supporting articles consistently beats one long guide

**Winning requires:** pillar page + 5–15 supporting articles + internal linking + 3–6 months sustained publishing. Not a single article.

---

## 3. Format gap

**Definition:** Competitors use content formats target doesn't — and those formats win the SERP.

**Common format gaps:**
- Interactive calculator / tool
- Comparison table (schema-marked)
- Video (embedded YouTube)
- Template / downloadable
- Original research report
- Data visualization (interactive chart, map)
- Structured FAQ with schema
- Step-by-step with screenshots

**DataForSEO detection:** SERP Advanced response includes `item_types` per result. Patterns:
- Top 3 share same `type` value → format standardized
- `featured_snippet.snippet_source` type = "table" → table snippet opportunity
- `video` in `item_types` → video format winning
- `images` pack with one competitor dominant → visual format gap

**Why it matters:** Format mismatch beats content-quality mismatch. A competitor's 800-word page with a calculator outranks target's 3,000-word guide without one.

---

## 4. Information gain gap

**Definition:** Top 10 SERP results are all consensus/skyscraper content saying same things; no one offers unique data, perspective, or framework. **2026-specific opportunity.**

**Detection (semi-automated):**
- DataForSEO gives you top 10 URLs and titles
- Read top 3 (fetch HTML if needed)
- Check: same stats? Same outline? Same thesis?
- Yes → information gain gap (opportunity for differentiation)
- No → one of them has proprietary data; differentiate against that specifically

**Why it matters:** Google's information-gain patent (2022) and AI Overviews both reward content that adds to conversation, not repeats it. Industry research consistently shows that sites publishing original data rank better than content aggregators.

**Six angles** (detail in `information-gain.md`):
1. First-party data
2. Expert interview / quote
3. Contrarian stance
4. Framework / mental model
5. Specific niche
6. Temporal gain (freshness)

**Why this is often highest-value:** Can be won without outranking high-authority competitors. Small site with unique data can get cited in AIO while ranking #7 for the head term.

**Required field for top-10 clusters in roadmap.**

---

## 5. AI visibility gap

**Definition:** Competitors appear in AI-powered search surfaces (Google AI Overview, ChatGPT, Perplexity, Gemini, Claude); target doesn't.

**DataForSEO detection:**
- `serp_google_organic_live_advanced` with `depth >= 20` captures AIO presence
- Look for items where `type == "ai_overview"`
- The `references[]` array inside AIO item lists cited domains
- If target NOT in `references[]` but competitor IS — AI visibility gap confirmed

**Manual supplementary checks (different AI engines):**
- ChatGPT (with web search): ask question target should be authority on; note cited sources
- Perplexity: same query; inspect citations  
- Gemini: same
- Claude.ai (with web): same

**Why it matters in 2026:** AIOs appear above traditional SERPs. ~26% of users end session after reading AI-generated summary. Target ranking #1 organically but uncited in the AIO above loses majority of clicks.

**What drives AI citations:**
- Information gain (Dimension 4) — unique insight AI needs to synthesize
- Structured content — clear headers, concise answer in opening 50 words
- Entity coverage — page mentions all relevant entities in semantic neighborhood
- Freshness — recent update / publication date
- Authority signals — brand mentions, backlinks, E-E-A-T

**Action:** Any cluster targeting AIO-heavy keywords (>50% of head terms have AIO present) should be built with AIO citation in mind, not just rankings. See `report-template.md` for the dedicated GEO/AI Visibility section.

---

## How to report gaps in the matrix

For each cluster, label with all dimensions it satisfies:

| Cluster | D1 KW | D2 Topic | D3 Format | D4 Info-gain | D5 AI-vis | Funnel Stage | Priority |
|---|---|---|---|---|---|---|---|
| [name] | ✓ | ✓ | | ✓ | ✓ | Consideration | 96 |

Clusters scoring on 3+ dimensions usually outrank single-dimension gaps regardless of raw search volume.
