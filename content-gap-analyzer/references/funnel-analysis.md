# Funnel Stage Gap Analysis

A content gap analysis that ignores funnel stage misses one of the highest-value gap types. A site can have 40 awareness articles and 0 decision-stage content and wonder why traffic doesn't convert. Funnel mapping reveals this.

## The four stages

| Stage | User intent | Typical formats | Example queries |
|---|---|---|---|
| **Awareness** | Becoming aware of a problem; researching basics | Blog post, ultimate guide, definition, video, podcast | "what is X", "why does Y matter", "how does Z work" |
| **Consideration** | Comparing solutions; understanding options | Comparison post, listicle ("best X"), framework guide, calculator, webinar | "best X", "X vs Y", "how to choose X", "X alternatives" |
| **Decision** | Ready to buy; final validation | Landing page, comparison page (us vs competitor), case study, free trial, demo, pricing FAQ | "X review", "X pricing", "X vs [our brand]", "X for [specific niche]" |
| **Retention** | Already a customer; getting more value | Help docs, tutorials, advanced guides, community content, newsletter, product updates | "how to do advanced X in [product]", "[product] best practices", "[product] integration with Y" |

## Why this matters as a gap dimension

Most content gap analyses report keyword gaps and topic gaps but miss the funnel structure. A site can have:
- ✅ Awareness coverage (lots of "what is" content)
- ❌ No consideration content (nothing for "best X" or "X vs Y" queries)
- ❌ No decision content (no comparison pages, no case studies)
- ❌ No retention content (no advanced tutorials)

The keyword-level analysis won't catch this — each missed query looks small. The funnel-level analysis catches it because it shows the structural imbalance. A user lands on awareness content → cannot find next-step content → leaves to a competitor who has the full funnel covered.

## How to detect funnel gaps with DataForSEO data

For each cluster, classify by intent using DataForSEO's `main_intent` field:

| DataForSEO `main_intent` | Likely funnel stage |
|---|---|
| `informational` | Usually Awareness; sometimes Consideration |
| `navigational` | Usually Decision (target searches for specific brand) or Retention (existing user looking for a feature) |
| `commercial` | Usually Consideration ("best", "vs", "review") |
| `transactional` | Usually Decision ("buy", "pricing", "demo") |

For more precise classification, check `foreign_intent[]` (secondary intent) and look at SERP content type:

- Awareness: top results are blog guides, definition pages
- Consideration: top results are listicles, comparison pages, calculators
- Decision: top results include landing pages, "vs" comparison pages, free trials, pricing pages
- Retention: top results include help docs, tutorials, internal blog ("inside X" content)

## The funnel matrix — output for the report

For each competitor and target, count cluster coverage by stage:

| Stage | Target | Comp A | Comp B | Comp C | Industry avg | Gap signal |
|---|---|---|---|---|---|---|
| Awareness | 18 | 24 | 31 | 28 | 27 | -33% (slight gap) |
| Consideration | 4 | 12 | 18 | 9 | 13 | **-69% (BIG gap)** |
| Decision | 1 | 8 | 14 | 6 | 9 | **-89% (CRITICAL gap)** |
| Retention | 0 | 22 | 35 | 19 | 25 | **-100% (zero coverage)** |

This single table often reveals more than 100 keyword gaps, because it shows which stage of the funnel is bleeding revenue.

## Funnel coverage need score (used in prioritization)

In Phase 6 prioritization, add the **Funnel Coverage Need** axis (1–5):

| Score | When to use |
|---|---|
| 5 | Cluster lives in stage where target has 0–10% of competitor coverage |
| 4 | Cluster in stage where target has 10–30% |
| 3 | Cluster in stage where target has 30–60% |
| 2 | Cluster in stage where target has 60–90% (small reinforcement) |
| 1 | Cluster in stage where target already exceeds competitors (rare) |

Multiply into priority. A cluster in a critically underserved stage gets significantly higher priority than the same cluster in a well-served stage, even if other axes are similar.

## Sub-segments to consider

Beyond the four stages, segment further when relevant:

**By customer maturity:**
- First-time buyer (never bought this category before)
- Returning buyer (bought competitor, considering switch)
- Power user (already has best practices)

**By role (B2B):**
- End user
- Manager / decision maker
- Procurement / finance

**By company size (B2B):**
- Solo / freelance
- SMB
- Mid-market
- Enterprise

These don't always need separate clusters but should appear in article briefs as "audience" specification.

## Quick checklist — for every cluster in roadmap

- [ ] Funnel stage assigned (Awareness / Consideration / Decision / Retention)
- [ ] Stage-appropriate format chosen (don't write a comparison post for an awareness query)
- [ ] Internal link plan moves user toward next stage (awareness → consideration → decision)
- [ ] CTA matches stage (awareness = "subscribe / learn more"; decision = "start trial / book demo")
