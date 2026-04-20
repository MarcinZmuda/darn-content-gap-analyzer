# Report structure and article-brief template

Final deliverable: single report user hands to content team. With DataForSEO data you have real numbers — use them. Sections covered: Executive summary, Scorecard, Gap matrix, Funnel Stage Gap, GEO/AI Visibility, Content roadmap, 12-week Content Calendar, Easy wins, Strategic clusters, Methodology.

## Full report structure

### Section 1 — Executive summary (5–8 sentences, no bullets)

Short paragraph covering:
- Total keywords analyzed, clusters identified, gaps across 5 dimensions
- Total estimated monthly search volume opportunity (sum of cluster volumes)
- Top 3 strategic themes
- **Funnel imbalance summary** (e.g., "target overweighted in Awareness, critically underweighted in Decision")
- **AI visibility headline** (e.g., "AIO present on 60% of priority queries; target cited in 0; competitor X cited in 35%")
- Biggest single opportunity and why

**Use real DataForSEO numbers.** "847 gap keywords across 34 clusters, representing 142 000 monthly searches in PL market" beats "significant opportunity."

### Section 2 — Scorecard

Table with observable metrics:

| Metric | Target | Comp A | Comp B | Comp C |
|---|---|---|---|---|
| Organic keywords (top 100) | from `ranked_keywords` | | | |
| Est. monthly traffic (ETV) | from `competitors_domain` | | | |
| Keywords in top 10 | filter ≤10 | | | |
| Keywords in top 3 | filter ≤3 | | | |
| SERP features captured | count from SERP pulls | | | |
| AIO citations earned | from Phase 4 analysis | | | |

### Section 3 — Gap matrix

| Cluster | KW | Vol | KD | Intent | Stage | D1 | D2 | D3 | D4 | D5 | Priority |
|---|---|---|---|---|---|---|---|---|---|---|---|
| [name] | 12 | 8 400 | 28 | comm | Cons | ✓ | ✓ | | ✓ | ✓ | 96 |

### Section 4 — Funnel Stage Gap

Visual coverage matrix:

| Stage | Target | Comp A | Comp B | Comp C | Industry avg | Status |
|---|---|---|---|---|---|---|
| Awareness | 18 | 24 | 31 | 28 | 27 | Slight gap (-33%) |
| Consideration | 4 | 12 | 18 | 9 | 13 | **Big gap (-69%)** |
| Decision | 1 | 8 | 14 | 6 | 9 | **Critical gap (-89%)** |
| Retention | 0 | 22 | 35 | 19 | 25 | **Zero coverage** |

**Interpretation:** "Target has solid awareness coverage but critical gaps in consideration and decision stages. Users land on educational content with no path to commercial intent. Roadmap prioritizes 60% Decision, 30% Consideration, 10% Retention to fix funnel imbalance."

**Recommended cluster distribution for next 90 days:**
- Awareness: [N clusters from roadmap]
- Consideration: [N clusters]
- Decision: [N clusters]
- Retention: [N clusters]

### Section 5 — GEO / AI Visibility

The 2026 most-valuable section. From Phase 4 SERP Advanced data:

**5.1 — AIO presence summary**

| Metric | Value |
|---|---|
| Queries analyzed for AIO | 30 |
| Queries with AIO present | 18 (60%) |
| AIO queries citing target | 0 |
| AIO queries citing Comp A | 11 |
| AIO queries citing Comp B | 7 |
| AIO queries citing Comp C | 4 |
| AIO queries citing none of competitors | 6 (whitespace) |

**5.2 — AIO citation gap by topic**

| Topic / Head term | AIO present? | Cited domains | Target cited? | Why competitor cited (inferred) | Our gap action |
|---|---|---|---|---|---|
| "JPK V7 dla małych firm" | ✓ | ifirma.pl, podatki.gov.pl | ✗ | Comprehensive guide + last updated 2025 | Build pillar with proprietary data on freelancer JPK errors |
| "Zmiana z konkurencji X" | ✓ | None of competitors | ✗ | Whitespace — no one cited | Quick win: write authoritative comparison + migration guide |
| ... | | | | | |

**5.3 — AIO citation strategy per cluster type**

For each top-10 cluster, classify AIO opportunity:
- **Citation chase** — AIO present, competitor cited, we have angle to displace
- **Whitespace land grab** — AIO present, no competitor cited, we can claim it
- **No AIO** — traditional ranking strategy applies
- **Hostile AIO** — AIO present but cites only Wikipedia/.gov; very hard to break

### Section 6 — Top 10–20 content roadmap

For each cluster, full article brief. See template below.

### Section 7 — 12-week Content Calendar

Concrete week-by-week schedule for the next 12 weeks:

| Week | Type | Title (working) | Primary kw | Bucket | Stage | Owner | Status |
|---|---|---|---|---|---|---|---|
| 1 | Easy win | "JPK V7 dla freelancera — kompletny guide" | jpk v7 mała firma | Easy win | Cons | Editor | Planned |
| 1 | New page | "ifirma.pl vs faktura.app — 2026 porównanie" | ifirma alternatywa | Gap | Decision | Writer A | Planned |
| 2 | New page | "Faktura korygująca: kiedy NIE wystawiać" | faktura korygująca | Gap | Cons | Writer B | Planned |
| 3 | Strategic | "Pillar: Faktury VAT 2026 dla solo founderów" | faktura vat 2026 | Strategic | Aware/Cons | Writer A | Planned |
| 4 | Strategic | "Cluster: Stawki VAT dla różnych branż" | stawki vat 2026 | Strategic | Cons | Writer B | Planned |
| ... | | | | | | | |

**Cadence rule of thumb:**
- 2 articles per week if team of 1 writer
- 4 per week if 2 writers
- Mix: 60% easy wins, 30% gaps, 10% strategic in first 8 weeks (build momentum)
- After week 8, shift to 30% / 40% / 30% (more strategic)

### Section 8 — Easy wins detail

Existing target pages ranking 11–30 for commercial keywords. Pulled from `dataforseo_labs_google_ranked_keywords_live` with position 11–30 filter.

For each:
- **Page URL:** [target URL]
- **Current position:** 17 for "kw" (volume 1 200, KD 32)
- **What's missing (from SERP comparison with top 3):** [specific gap — H2 covering Y, comparison table, updated stats from 2025+, FAQ addressing PAAs]
- **Expected outcome:** move to top 10 in 4–8 weeks
- **Effort:** 2–4 hours

Group 10–20. Fastest measurable ROI.

### Section 9 — Strategic cluster plans (for moonshots)

For clusters requiring pillar + supporting structure:

- **Cluster:** [name] — total volume X, avg KD Y
- **Pillar page:** [title, target keyword, ~4000 words, target stage]
- **Supporting articles:** [list 5–15 with target keywords, volume, KD each]
- **Internal linking map:** every supporting → pillar; pillar → every supporting; cross-links between related supporting
- **Publishing cadence:** pillar first, then 2 supporting/week for 2–3 months
- **Expected outcome:** topical authority in 3–6 months, AIO citation candidacy within 6 months

### Section 10 — Methodology + cost

Short honest note:
- Data source: DataForSEO API, calls run on [date]
- Location / language: [2616 / pl]
- Total API cost: [$X.XX]
- Keywords analyzed: N across Domain Intersection + Suggestions + Related
- SERP inspections: N head terms
- KD scores: bulk-pulled for all candidates
- What this analysis does NOT cover: backlink gaps, technical SEO, on-page issues — separate audits needed

---

## Article brief template

For each top-10–20 cluster. One page per brief.

```
# [Working title]

## Summary
One sentence: who this is for, what it promises.

## Primary keyword
[head term]
- Search volume: [X/month from DataForSEO]
- Keyword difficulty: [X/100]
- Intent: [informational / commercial / transactional from main_intent]
- CPC: [$X — commercial value indicator]
- Funnel stage: [Awareness / Consideration / Decision / Retention]
- Current top 3: [domain1, domain2, domain3]

## Secondary keywords (from cluster)
- [keyword 2] — vol X, KD Y
- [keyword 3] — vol X, KD Y
...

## Format
[Long-form guide | Comparison | Listicle | How-to | Tool | Landing page]
Reason: [what top 10 uses + where to differentiate]

## Target length
[word count range]
Reason: median of top 5 ranking articles is X words.

## Information-gain angle (REQUIRED)
[Choose from six angles in information-gain.md]
Specifically: [concrete description of what this article offers that none of top 10 do]

Examples of "concrete":
- "Include original data from our 2026 customer onboarding analysis: median TTFV by industry, failure rate, intervention effectiveness"
- "Include quote from our VP of Engineering on the 2025 migration"
- "Take contrarian position that X is no longer effective; explain with 3 recent examples"

## SERP features to target
From DataForSEO SERP Advanced response:
- [ ] AI Overview — current references: [list]. Target angle: [specific contribution to claim citation]
- [ ] Featured snippet — format: [paragraph/list/table]. Target question: "[exact question to answer in 40–60 words]"
- [ ] People Also Ask — answer in dedicated H2s: [list 3–5 PAAs from response]
- [ ] Video embed — [yes/no based on video type in SERP]
- [ ] Image pack — plan [n] custom visuals

## Outline (H2s)
- Intro — thesis in first 50 words; citable 1-sentence summary for AIO
- H2: [subtopic]
- H2: [subtopic]
- H2: [subtopic]
- FAQ — answer PAA questions
- Conclusion + CTA (matched to funnel stage)

## Internal linking plan
Link FROM (pass equity to new page):
- [existing URL 1]
- [existing URL 2]

Link TO (next funnel stage):
- [existing URL 3 — for awareness, link to consideration]
- [existing URL 4 — for consideration, link to decision/landing page]

## Schema markup
- [ ] Article schema
- [ ] FAQ schema (if FAQ included)
- [ ] HowTo schema (if how-to)
- [ ] Comparison / Product schema (if applicable)

## Competitor reference URLs (read before writing)
1. [top 1 URL]
2. [top 2 URL]
3. [top 3 URL]

## Brand voice notes (from project-context.md)
[E.g. "Always 'ty', no corporate jargon, use Polish examples + PLN"]

## Success criteria
- Rank top 10 within [N weeks based on KD and winnability]
- Featured snippet within [N weeks if available]
- Cited in AI Overview within [6–12 months | N/A]
- Internal: [traffic, lead, engagement targets]
```

## Presenting the report

- **Inline widgets** for scorecard, gap matrix, funnel matrix, AIO summary
- **Save full roadmap + calendar** as `.xlsx` in `/mnt/user-data/outputs/` for content team handoff
- **Short conversational summary** in chat pointing to the file — don't repeat full content inline

File naming: `content-gap-roadmap-[domain]-[YYYY-MM-DD].xlsx`

Workbook structure (suggested sheets):
- Cover (executive summary + scorecard)
- Gap Matrix
- Funnel Analysis
- GEO / AIO Analysis
- Roadmap (top 10–20 clusters)
- Content Calendar (12 weeks)
- Easy Wins
- Strategic Plans
- Methodology
