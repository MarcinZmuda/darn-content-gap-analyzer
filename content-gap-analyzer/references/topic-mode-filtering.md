# Topic Mode — article-worthiness filtering

In Topic Mode, Phase T2 extracts every keyword that top 15 URLs rank for (typically 1000-3000 raw keywords after dedup). Phase T3 filters these down to topics where a blog article is the right content format.

This reference documents the exact filter logic.

## Goal of the filter

User asked: "What articles should I write about topic X?"

Filter must **separate article topics from everything else**:
- ✅ "Ile trwa rozwód" — informational question, blog-worthy
- ❌ "kancelaria Kowalski warszawa" — local branded, needs a different page type (service/contact)
- ❌ "pozew rozwodowy wzór pdf download" — downloadable resource, not article
- ❌ "moje konto rozwód" — navigational, someone's looking for a specific account panel

## Two-stage filter

### Stage 1 — Soft exclusion (hard filters)

Remove keywords that are **clearly not article topics**. This is binary: keyword is kept or dropped.

**Drop if matches any of these patterns:**

#### 1. Branded keywords (specific company/brand/product name)

Signals:
- Contains a specific company name not generic to the industry
- Contains a specific product/service name (e.g., "Deel alternatives" — Deel is a product)
- Contains a specific person's name linked to a brand

**Distinction between brand and industry vocab:**
- ❌ `rozwód Kowalski kancelaria` — Kowalski is specific lawyer's name → drop
- ✅ `kancelaria rozwodowa jak wybrać` — "kancelaria" is industry vocab → keep
- ❌ `Deel invoice automation` — Deel is specific SaaS → drop
- ✅ `SaaS invoice automation` — SaaS is industry category → keep

**Implementation:** Claude can distinguish these natively — LLM knows what's a brand vs generic category. Don't build regex rules; use Claude's own judgment. When in doubt, check top 5 SERP results for the keyword: if dominated by a single brand's pages, it's branded.

#### 2. Local/geo keywords

Signals:
- Contains city/region/country name that restricts the keyword to a specific location
- SERP for this keyword is dominated by local business listings

**Examples:**
- ❌ `rozwód Warszawa` — too geo-specific, user needs local results
- ❌ `adwokat rozwodowy Kraków Mogilska` — hyperlocal
- ✅ `rozwód w Polsce 2026 przepisy` — country-level is fine, it's about Polish law not specific city
- ✅ `rozwód Unia Europejska prawo` — supranational, article-worthy

**Rule of thumb:** if the location qualifier would make an article useless for someone in another city, drop it. If the article would be equally useful for readers across the country, keep it.

#### 3. Pure navigational

Signals (EN/PL mix):
- Contains: `login`, `logowanie`, `kontakt`, `moje konto`, `panel`, `signup`, `sign in`, `my account`, `cennik` (bare), `kontakt`
- Looks like someone typing a domain into search bar

**Examples:**
- ❌ `ifirma logowanie` — user wants to log in, not read an article
- ❌ `moje konto PKO rozwód` — account-specific
- ❌ `www.prawo.pl rozwod` — navigational to a site

#### 4. Pure download / document requests

Signals:
- Contains: `pdf`, `wzór`, `formularz`, `szablon`, `druk`, `do pobrania`, `download`, `template`, `.doc`, `.docx`
- Intent is to download a document, not read about something

**Distinction:**
- ❌ `pozew rozwodowy wzór pdf` — wants a ready pozew template
- ✅ `jak napisać pozew rozwodowy` — wants to learn how (article)
- ❌ `formularz alimentacyjny do pobrania` — wants a form
- ✅ `jak obliczyć alimenty krok po kroku` — wants a guide

**Note:** "wzór" alone is often a download request. But "wzór pozwu rozwodowego co powinien zawierać" is article-worthy (explains what a template should contain) — watch context.

#### 5. Misspellings and typos

- Drop keywords that are clearly typos of canonical forms
- Example: `rozwut` (typo of `rozwód`) — drop
- When unsure, keep (low false-positive risk)

#### 6. Non-target language

If analysis is in PL market but keyword is pure English (not loanword, not technical) → likely mis-categorized, drop.

### Stage 2 — Tier classification (3 tiers)

Keywords that survive Stage 1 get assigned to one of three tiers based on **confidence that an article is the right format**.

#### Tier 1 — High-confidence article topics (typically 60-70%)

**All three criteria must match:**

1. **Intent is informational** (from DataForSEO `main_intent` field)
2. **One of these secondary signals:**
   - Question-based pattern — starts with or contains: `jak`, `ile`, `czy`, `co`, `kiedy`, `gdzie`, `dlaczego`, `po co`, `why`, `how`, `what`, `when`, `where`, `who`, `which`
   - Long-tail (≥4 words) — specific enough that a dedicated article makes sense
   - SERP dominated by blog/guide format (from Phase T1 item_types analysis — if top 5 are all organic results with blog-style URLs, article format confirmed)
3. **Volume ≥ 100/mo OR co-occurrence ≥ 3** (appears in 3+ of the top 15 URL footprints — validated demand)

**Examples from "rozwód" topic:**
- ✅ "ile trwa rozwód" (question-based, info, volume 2900) → Tier 1
- ✅ "rozwód z orzeczeniem winy jak przebiega" (long-tail, question, info, volume 1400) → Tier 1
- ✅ "co się dzieje z kredytem po rozwodzie" (question, info, long-tail, volume 1800) → Tier 1
- ✅ "rozwód kościelny procedura" (long-tail, info, volume 1200) → Tier 1

**User action:** write article immediately, high confidence it'll fit the intent.

#### Tier 2 — Commercial-informational hybrid (typically 20-25%)

**Criteria (any match):**

- **Intent is commercial** (purchase-adjacent, comparison-oriented) but framed as an informational question
- **Mixed intent signals** in DataForSEO (`main_intent` commercial, but `foreign_intent[]` includes informational)
- **Topic has both educational and decision-making angles**

**Signal words suggesting commercial-info hybrid:**
- `cena`, `koszt`, `ile kosztuje`, `cost`, `price`, `how much`
- `vs`, `czy lepszy`, `który wybrać`, `alternatywa`, `alternative`
- `najlepsze`, `best`, `top`, `ranking`
- `opinie`, `recenzja`, `review`

**Examples:**
- 🟡 "ile kosztuje rozwód 2026" (commercial intent but educational answer possible) → Tier 2
- 🟡 "rozwód adwokat czy radca prawny" (decision support, article-worthy) → Tier 2
- 🟡 "rozwód bez adwokata czy się opłaca" (comparison/decision, article-worthy with CTA) → Tier 2
- 🟡 "najtańszy adwokat rozwodowy" (commercial but educational angle possible) → Tier 2

**User action:** write article that **combines education with commercial angle** — pricing guide, service comparison, decision framework. Article should include CTAs (consultation form, pricing page link).

#### Tier 3 — Manual review (typically 5-10%)

**Criteria — keyword that passed Stage 1 soft filter but is borderline:**

- Intent unclear or inconsistent in DataForSEO
- Keyword is short (1-3 words) and could be multiple intents
- Includes ambiguous terms (`kancelaria`, `adwokat`, `prawnik` alone — could be article OR service page)
- SERP mix — some blog posts, some service pages, some forums

**Examples:**
- 🟨 "rozwód kancelaria" (could be "find a firm" [service page] OR "do I need one?" [article]) → Tier 3
- 🟨 "adwokat rozwodowy cennik" (cennik suggests service page, but "jaki jest cennik adwokatów rozwodowych" could be article) → Tier 3
- 🟨 "rozwód forum" (forum intent but article about "why people discuss rozwód on forums" could work) → Tier 3

**User action:** check SERP manually. Look at top 5 results:
- If 4+ are service/landing pages → likely not article-worthy, drop
- If 3+ are blogs/guides → article-worthy, promote to Tier 1 or Tier 2 based on intent

## Co-occurrence as priority signal

After tier classification, calculate **co-occurrence** = how many of the top 15 URLs' footprints contained this keyword.

- **Co-occurrence 1-2:** weak signal, may be noise (one URL happens to rank for it as byproduct)
- **Co-occurrence 3-5:** validated demand (multiple topic authorities cover this)
- **Co-occurrence 6+:** core topic signal (everyone covers this → essential)

**Use co-occurrence as bonus in Phase 6 scoring** (full bonus table in `prioritization.md` — authoritative):
- +5 priority for co-occurrence 3-5
- +10 priority for co-occurrence 6+

**Special case — "everyone rides the same wave":** if a keyword has co-occurrence 10+ but all covering it with the same angle, this is an **information-gain opportunity** (Dimension 4 gap). Flag it. Write the contrarian version.

## Output structure after Phase T3

```
{
  "dropped_stage1": 294,      # branded 78, local 112, nav 41, downloads 63
  "tier_1": 518,              # write immediately
  "tier_2": 247,              # write with CTA
  "tier_3": 121,              # manual review
  "by_cooccurrence": {
    "6+": 34,                 # core topics (must cover)
    "3-5": 189,               # validated demand
    "1-2": 663                # surface level
  },
  "top_filtered_keywords": [...first 50 by volume * tier weight]
}
```

Phase 6 picks top 50-100 keywords (by volume × tier_weight × co-occurrence) for clustering. Everything else stays in the reserve pool.

## When filter results look wrong

If user pushes back on filter output (e.g., "why did you drop 'najlepsza kancelaria rozwodowa warszawa' — I want to write a comparison of Warsaw firms?"):

- Respect user's override. Local business comparison IS article-worthy for a local publisher or directory site. Claude was wrong to drop as pure local.
- Explain the logic that caused drop: "Filter marked 'Warszawa' as geo-restrictive. If you're targeting Warsaw-area readers specifically, I'll re-include. Should I switch tier for this keyword?"
- Learn for the rest of analysis: if user overrides one geo-local, loosen that filter for similar keywords in same batch.

Default to being slightly over-inclusive (keep borderline cases in Tier 3 rather than drop) — user can ignore Tier 3, but can't ignore dropped keywords they don't see.
