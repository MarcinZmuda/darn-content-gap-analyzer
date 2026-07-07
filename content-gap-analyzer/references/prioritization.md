# Prioritization — clustering and 4-axis scoring

With DataForSEO you have real volumes, KD scores, intent labels. Scoring is precise.

## Step 1 — Cluster

Goal: group keywords answered by same content piece (or same tight cluster).

### SERP-similarity clustering (gold standard)

`include_serp_info` on Domain Intersection and Keyword Suggestions returns SERP per keyword. Compute overlap:

```python
def top10_organic(kw):
    organic = [i for i in kw.serp_info.items if i.type == "organic"]
    return {i.url for i in sorted(organic, key=lambda i: i.rank_group)[:10]}

def serp_overlap(kw_a, kw_b):
    urls_a, urls_b = top10_organic(kw_a), top10_organic(kw_b)
    denom = min(len(urls_a), len(urls_b))
    return len(urls_a & urls_b) / denom if denom else 0.0

# Cluster keywords where overlap >= 0.5
```

For ~100 keywords feasible by script. For thousands use sklearn HDBSCAN on SERP embedding vectors.

### LLM-assisted clustering (pragmatic)

Feed keywords with volume, intent, top 3 URLs to LLM:

```
Cluster these queries. Each cluster should be answered by the same content piece or tight content cluster.

For each cluster:
1. Short descriptive name (2–5 words)
2. Head term (most representative keyword)
3. Parent topic
4. Dominant intent
5. **Funnel stage (Awareness/Consideration/Decision/Retention)**
6. Sum of search volumes
7. Average keyword difficulty
8. Member keywords

Prefer 5 small clusters over 1 broad. Don't merge across intent types or funnel stages.
```

Review output. LLMs over-cluster on broad topics — split anything 30+.

### Cluster size sanity

| Size | Action |
|---|---|
| 1 | Try to merge or drop |
| 2–5 | Healthy small (1 article) |
| 6–15 | Healthy big (1 pillar OR pillar + 2–3 supporting) |
| 16–30 | Large — split or full cluster (pillar + 5–10 supporting) |
| 30+ | Over-merged, force split |

---

## Step 2 — Score on FOUR axes (1–5 each)

### Axis 1 — Demand signal

For PL market:

| Score | Total cluster volume/month |
|---|---|
| 5 | 10 000+ |
| 4 | 3 000–10 000 |
| 3 | 800–3 000 |
| 2 | 200–800 |
| 1 | <200 |

For US/UK: thresholds × 3.

**Bonuses (+0.5 each, max +1):**
- Google Trends rising in last 12 months
- PAA count >5 on head term
- AIO present in SERP

### Axis 2 — Business value

Depends on goal from project-context.md.

**If goal = leads / sales:**

| Score | Signal |
|---|---|
| 5 | Transactional, bottom-of-funnel (buy, pricing, demo, alternative to, vs) |
| 4 | Commercial investigation (best X, X review, X comparison) |
| 3 | Mid-funnel info with buying adjacency (how to choose X) |
| 2 | Top-funnel informational (what is X) |
| 1 | Broad educational, weak product connection |

**If goal = brand / thought leadership:** flip — broad educational scores highest.

**If goal = AI citations:** highest scores for AIO-trigger queries with info-gain angle available.

DataForSEO returns `main_intent` and `foreign_intent[]` — use directly.

### Axis 3 — Winnability

| Score | Signal |
|---|---|
| 5 | Easy win: target ranks 11–30, avg KD <30, info-gain angle available |
| 4 | Achievable: no existing page, avg KD <40, top 10 = 2nd-tier domains |
| 3 | Moderate: avg KD 40–60, needs new pillar, top 10 mixed authority |
| 2 | Hard: avg KD 60–75, top 10 strong domains, full cluster + 6 months needed |
| 1 | Very hard: avg KD >75, locked down by giants, unwinnable without unique moat |

**Authority estimation without paid backlink tools:**
- `site:domain.com` count → rough indexed-page volume (directional only — Google's estimate is unreliable)
- Brand recognition (household name in niche?)
- Free backlink tool spot-check (Ahrefs free Webmaster Tools, Moz Link Explorer free tier, Ubersuggest)
- Domain age (whois)

### Axis 4 — Funnel Coverage Need

Based on funnel-analysis.md matrix. For the cluster's funnel stage:

| Score | Target's coverage in that stage |
|---|---|
| 5 | 0–10% of competitor coverage |
| 4 | 10–30% |
| 3 | 30–60% |
| 2 | 60–90% |
| 1 | 90%+ (rare; target already exceeds) |

### Computing priority

```
priority = demand × value × winnability × (1 + funnel_need / 10)
```

Range: 1 to 187.5 with funnel multiplier. Most clusters land 15–100.

**Bonuses (cap total +30). This table is the single source of truth — SKILL.md and mode workflows reference it:**

| Bonus | Domain Mode | Topic Mode |
|---|---|---|
| Cluster hits 3+ gap dimensions | +10 | — |
| Strong info-gain angle identified | +10 | +10 |
| AIO visible + distinctive angle (AI citation candidate) | +10 | +10 |
| Includes transactional queries | +10 | +10 |
| Co-occurrence: keyword in 3–5 of top-15 URL footprints | — | +5 |
| Co-occurrence: keyword in 6+ of top-15 URL footprints | — | +10 |
| Tier 1 cluster | — | +10 |
| Tier 2 cluster | — | +5 |

Sort descending. Top 10–20 = roadmap.

---

## Step 3 — Sanity check

Before finalizing, look at top 10 sorted list:

- Match intuition for user's business? If #1 is something they'd never write about, business-value miscoring. Fix.
- Top 10 meaningfully different, or 5 are variants of same topic? Merge and re-rank.
- Obvious winner missing? Possible Phase 2/3 expansion gap — consider another Domain Intersection pass.
- Bias toward easy wins or moonshots? Rebalance to ~60% easy wins / 30% achievable / 10% strategic.

---

## Step 4 — Categorize roadmap into 3 buckets

Split top 20 for content team:

1. **Easy wins (refresh / optimize)** — target ranks 11–30 already. 2–6 weeks ROI. Pull candidates from `dataforseo_labs_google_ranked_keywords` (positions 11–30 filter).

2. **Content gaps to fill (new pages)** — no existing target coverage; competitor has 1 winning page. Build equivalent or better. 1–2 months to rank.

3. **Strategic clusters (pillar + supporting)** — competitor cluster dominance, target absent. Pillar + 5–15 supporting + internal linking. 3–9 months. Highest long-term ROI.

Healthy mix: ~60% easy / ~30% gap / ~10% strategic.

---

## Step 5 — Export to xlsx

Final cluster list with columns:

- Cluster name
- Head term  
- Member keywords (comma-separated, 5 per row max)
- Total volume
- Avg KD
- Dominant intent
- **Funnel stage**
- Top competitor ranking
- Target's best position
- Gap dimensions (D1–D5 checkboxes)
- Demand / Value / Winnability / **FunnelNeed** scores
- Priority score
- Bucket (easy / gap / strategic)
- Info-gain angle
- Recommended format
- Target word count
- Internal link sources
- Brief link

This is the handoff artifact.
