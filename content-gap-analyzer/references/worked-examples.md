# Worked examples

Four end-to-end walkthroughs — two English (primary) and two Polish (multi-language support demonstration). These show the kind of execution Claude should produce, including cost reporting at each phase, concrete numbers in outputs, and real file delivery.

**Why multiple languages shown:** Darn works in any market DataForSEO supports. The Polish examples demonstrate that the same skill produces Polish-language output (briefs, clusters, calendar) when the market is Polish — no translation layer, native Polish analysis end-to-end.

---

## Example 1 — Domain Mode (English / US market)

**User prompt:**

> "Run content gap analysis for mailmerge.app vs emailapp-one.com, email-platform-two.com, emailtool-three.com in the US market. Goal: free trial signups. ICP: SaaS founders and indie hackers running early-stage email campaigns. Brand voice: direct, technical, no corporate fluff. Budget: $5."

**Claude's expected behavior:**

```
[Phase 0] Mode detection — input has target domain + 3 competitor domains.
→ Domain Mode detected.

[Phase D0] Project context detected in prompt — extracting...

Loaded:
- Target: mailmerge.app (early-stage SaaS, ICP: SaaS founders, indie hackers)
- Default competitors: emailapp-one.com, email-platform-two.com, emailtool-three.com
- Market: US (location 2840, lang en)
- Brand voice: direct, technical, no corporate fluff
- Goal: free trial signups
- Budget cap: $5

Note: competitors are much larger (DR 85+) than target (DR 12) — flagging 
this as relevant for winnability scoring. Will look for information-gain 
angles and long-tail opportunities, not head-term domain authority battles.

Confirming scope. Budget will be ~$1.50-2. Proceed? (yes/no)

[User: yes]

[Phase D1] Competitor validation... (took $0.15, all 3 validated as SERP 
competitors for target's topical area. Competitor-three shares 180+ keywords, 
Competitor-two 450+, Competitor-one 620+.)

[Phase D2] Domain Intersection × 3 competitors... (took $0.12, returned 
3,240 unique gap keywords after dedup. 890 keywords appear in 2+ 
competitors, 156 in all 3 — validated demand.)

[Phase D3] Cluster expansion on top 25 head terms... (took $0.75, expanded 
to 4,800 keywords across 71 candidate clusters.)

[Phase D4] SERP Advanced on 30 head terms... (took $0.20, AI Overview 
present on 22/30 queries, target cited in 0, Competitor-two cited in 14. 
Strong Dimension 5 gap.)

[Phase D5] Bulk KD on all 4,800 candidates... (took $0.01, avg KD 42 — 
high competition as expected given competitor DR.)

[Phase 6] Clustering and scoring...

Top 5 clusters:

1. "Email deliverability for transactional sends" cluster (Priority: 94)
   - 18 keywords, 14,200 monthly searches, avg KD 28
   - Dimensions: Keyword(1), Cluster(2), Info-gain(4), AI-visibility(5)
   - Funnel: Awareness → Consideration
   - Competitors rank 5-12 (not dominant), you don't appear in top 50
   - AIO present on 11/18 queries, no competitor consistently cited
   - Info-gain angle: first-party — "we tested 47 transactional patterns, 
     here's what beat 99% inbox placement" (competitors only have generic 
     deliverability advice)

2. "Triggered sequences for SaaS onboarding" cluster (Priority: 88)
   - 14 topics, 8,900 monthly searches, avg KD 34
   - Funnel: Consideration → Decision
   - Info-gain angle: contrarian — "most onboarding email sequences are 
     cargo-cult, here's what actually drives activation"

3. "Email vs in-app notifications for SaaS" cluster (Priority: 81)
   ...

[Phase 7] Info-gain angles for top 10...

[Phase 8] Delivering Domain Mode report...

📊 Scorecard, 🎯 gap matrix, and 📅 12-week content calendar saved to:
/mnt/user-data/outputs/content-gap-mailmerge.app-2026-04-20.xlsx

Total cost: $1.23 of $5 budget.
```

---

## Example 2 — Topic Mode (English / US market)

**User prompt:**

> "Build a content plan for the topic 'SaaS customer onboarding' in the US market, budget $1.50."

**Claude's expected behavior:**

```
[Phase 0] Mode detection — input is a topic/keyword phrase, no domain.
→ Topic Mode detected.

[Phase T0] Scope confirmation:
- Seed keyword: "SaaS customer onboarding"
- Market: US (location 2840, lang en)
- Budget cap: $1.50
- Tier filtering: default

Will pull top 15 ranking pages, extract their full keyword footprints, 
filter article-worthy topics, cluster into a content plan. 
Estimated cost: ~$0.45.
Proceed? (yes/no)

[User: yes]

[Phase T1] SERP snapshot — top 15 organic URLs... (took $0.002)
   - Position 1: userpilot.com/blog/saas-customer-onboarding
   - Position 2: chameleon.io/blog/saas-onboarding
   - Position 3: appcues.com/blog/customer-onboarding
   - Position 4: productschool.com/blog/customer-onboarding
   - ...
   - Position 15: klipfolio.com/blog/saas-onboarding-checklist
   AIO present, cites 4 domains (userpilot.com, chameleon.io, appcues.com, 
   productschool.com).
   PAA shows 8 questions — captured.

[Phase T2] Ranked keywords per URL × 15 URLs... (took $0.30)
   Extracted 2,180 keyword-URL pairs, 1,340 unique keywords after dedup.

[Phase T3] Article-worthiness filter... (took 1 min, no API)
   - Excluded: 315 (branded 98, navigational 38, download-heavy 71, 
     overly local 108 — e.g., "SaaS onboarding agency NYC")
   - Tier 1 (high-confidence): 624 keywords
   - Tier 2 (commercial-hybrid): 298 keywords
   - Tier 3 (manual review): 103 keywords
   Top co-occurrence: "user activation metrics" appears in 12 of 15 
   URL footprints → validated core cluster.

[Phase T4] Bulk KD... (took $0.02, avg KD 31)

[Phase T5] SERP Advanced on top 25 head candidates... (took $0.05)
   AIO on 18/25 queries, featured snippets on 14.

[Phase 6] Clustering and scoring...

Top 7 article clusters (Topic Mode):

1. "User activation metrics and benchmarks" cluster (Priority: 91, Tier 1)
   - 22 article topics, 24,800 monthly searches, avg KD 29
   - Funnel: Awareness → Consideration
   - Top 15 landscape: product-led growth SaaS tools dominate (Userpilot, 
     Chameleon, Appcues) with heavy overlap — all publishing similar 
     activation rate content
   - Info-gain angle: first-party — "analysis of 300 SaaS activation 
     funnels: what the top 10% do differently" (competitors use generic 
     benchmarks)

2. "Time to first value (TTFV) optimization" cluster (Priority: 85, Tier 1)
   - 17 topics, 12,400 monthly searches, avg KD 33
   - Funnel: Consideration → Decision

3. "SaaS onboarding email sequences" cluster (Priority: 79, Tier 1/2 mix)
   ...

[Phase 7] Info-gain angles for top 10...

[Phase 8] Delivering Topic Mode report...

📊 Page-level landscape (15 URLs × cluster ownership matrix)
🎯 Cluster map (31 clusters, 3 tiers)
📅 12-week content calendar
🗂️  Pillar + supporting architecture for top 3 clusters

Saved to: /mnt/user-data/outputs/topic-saas-customer-onboarding-2026-04-20.xlsx

Total cost: $0.41 of $1.50 budget.
```

---

## Example 3 — Domain Mode (Polish / multi-language demo)

Same skill, same workflow, Polish market. Demonstrates that Darn produces native Polish output when market is Polish — no translation layer.

**User prompt:**

> "Zrób content gap dla mojej platformy SaaS do faktur online faktura.app vs ifirma.pl, wfirma.pl, infakt.pl, market PL. Cel: leady. Project context: target=faktura.app, ICP=jednoosobowe DG/freelancerzy, brand voice zwięzły bez korpo-mowy, budget $3."

**Claude's expected behavior:**

```
[Phase 0] Mode detection — input has target domain + 3 competitor domains.
→ Domain Mode detected.

[Phase D0] Project context detected in prompt — extracting...

Loaded:
- Target: faktura.app (5-osobowy SaaS, ICP: jednoosobowe DG, freelancerzy, mikrofirmy)
- Default competitors: ifirma.pl, wfirma.pl, infakt.pl, fakturownia.pl  
- Market: PL (location 2616, lang pl)
- Brand voice: zwięzły, bez korpo-mowy, "ty" nie "Pan/Pani"
- Goal: leady (free trial signups)
- Budget cap: $3

Confirming scope: Use ifirma.pl, wfirma.pl, infakt.pl as you specified 
(skipping fakturownia.pl since not in your prompt). Budget will be ~$1.50.
Proceed? (yes/no)

[User: yes]

[Phase D1] Competitor validation... (took $0.15, all 3 confirmed as 
SERP competitors. ✓)

[Phase D2] Domain Intersection × 3 competitors... (took $0.12, returned 
2,847 unique gap keywords after dedup, 412 appear in 2+ competitors, 89 
in all 3.)

[Phase D3] Cluster expansion on top 25 head terms... (took $0.75, expanded 
to 4,200 keywords across 67 candidate clusters.)

[Phase D4] SERP Advanced on 30 head terms... (took $0.20, AI Overview 
present on 18/30 queries, target cited in 0, ifirma.pl cited in 11.)

[Phase D5] Bulk KD on all 4,200 candidates... (took $0.01, avg KD 31.)

[Phase 6] Clustering and scoring...

Top 5 clusters (Polish output):

1. "Faktura korygująca" cluster (Priority: 96)
   - 14 keywords, 12,400 monthly searches, avg KD 28
   - Dimensions: Keyword(1), Cluster(2), AI-visibility(5)
   - Funnel: Awareness → Consideration
   - All 3 competitors rank in top 10, you don't appear in top 50
   - AIO cites ifirma.pl, you not cited
   - Info-gain angle: contrarian — "kiedy NIE wystawiać faktury 
     korygującej i co zrobić zamiast tego" (top results all just 
     explain how to issue one)

2. "JPK_V7 dla małych firm" cluster (Priority: 84)
   ...

[Phase 8] Delivering Domain Mode report (Polish briefs)...

Saved to: /mnt/user-data/outputs/content-gap-faktura.app-2026-04-20.xlsx

Total cost: $1.23 of $3 budget.
```

---

## Example 4 — Topic Mode (Polish / multi-language demo)

**User prompt:**

> "Pokaż mi plan contentu dla hasła 'rozwód', rynek PL."

**Claude's expected behavior:**

```
[Phase 0] Mode detection — input is a single keyword (no domain), 
phrased in Polish. → Topic Mode detected, Polish market inferred 
from language.

[Phase T0] Scope confirmation:
- Seed keyword: "rozwód"
- Market: PL (location 2616, lang pl)
- Budget cap: $1.50

[Phase T1] SERP snapshot — top 15 organic URLs for "rozwód"... ($0.002)
   - Position 1: prawo.pl/rozwod/przewodnik
   - Position 2: gazetaprawna.pl/rozwody-2024
   ...

[Phase T2] Ranked keywords per URL × 15 URLs... ($0.30)
   Extracted 2,340 keyword-URL pairs.

[Phase T3] Article-worthiness filter...
   - Excluded: 294 (branded 78, local 112, navigational 41, download 63)
   - Tier 1: 518 keywords
   - Tier 2: 247 keywords
   - Tier 3: 121 keywords

[Phase 6] Top 7 clusters (Polish output):

1. "Rozwód bez orzekania o winie" cluster (Priority: 92, Tier 1)
   - 24 topics, 28,400 searches, avg KD 24
   - Info-gain: first-party — "analiza 200 naszych spraw"
   - Architecture: Pillar + 8 supporting articles

2. "Finansowe skutki rozwodu" cluster (Priority: 87)
   ...

[Phase 8] Delivering Topic Mode report...

Saved to: /mnt/user-data/outputs/topic-rozwod-2026-04-20.xlsx

Total cost: $0.38 of $1.50 budget.
```

---

## What all four examples show

- Phase 0 detects mode automatically from prompt language and content
- Market auto-inferred from language cues or project context (user can override)
- Each phase reports its cost; budget tracked throughout
- Output is concrete with real numbers, not vague "significant opportunity"
- Information-gain angles are specific, not generic
- Final deliverable is a real file path the user can download
- **Output language matches market language** — Polish analysis produces Polish briefs, English analysis produces English briefs. Claude doesn't translate; it writes natively in the target language.

**Note on costs shown above:** Numbers in these examples ($0.30, $2.40, etc.) are illustrative — real costs depend on keyword counts returned, limit parameters, and batch sizes. Always show actual DataForSEO `cost` field from API responses, don't reuse these example figures.
