# Competitor validation — the 4-check filter

Bad competitor selection kills the whole analysis. The user's business competitors are usually the wrong targets. You need **SERP competitors** — sites that actually appear for queries the target cares about.

## Three types of competitors

1. **Direct (business) competitors** — sell similar products to similar buyers. Useful for positioning, often wrong for content SEO.
2. **SERP competitors** — consistently rank for queries target wants. Often includes publishers, review sites, aggregators.
3. **Noise competitors** — rank broadly but don't match audience, format, or intent. Wikipedia, Reddit, Amazon, YouTube often fall here.

## Discovery via DataForSEO

Use `dataforseo_labs_google_competitors_domain_live`:

```
target: target_domain
location_code: 2616
language_code: "pl"
limit: 20
intersections: true
order_by: ["intersections,desc"]
```

Returns ranked list with `intersections_percentage`. Top results are real SERP competitors.

## The 4-check filter

For each candidate competitor, validate:

1. **SERP overlap** — Do they appear in top 10 for queries target cares about? (DataForSEO `intersections` count > 100 is good signal)
2. **Intent overlap** — Do they serve similar search intent, or are they a publisher with different angle?
3. **Format overlap** — Are they winning with pages target could plausibly create? (If 10 000-word whitepaper from a 200-person team and target is 5-person — out of reach)
4. **Audience overlap** — Would the same searcher find both sites useful?

A domain that fails 2+ checks = noise. Drop it.

## Sanity check before Phase 2

Confirm with user explicitly:

> "I'll analyze 4 competitors: ifirma.pl (direct), wfirma.pl (direct), poradnik.wfirma.pl (SERP — they own informational queries), interia.pl/finanse (publisher dominating awareness queries). Excluding fakturownia.pl — they share <50 keywords with you, not really competing. OK to proceed?"

Explicit confirmation here saves 4 hours of wasted analysis later.

## How many competitors

- **3** — minimum for useful gap analysis
- **4–5** — sweet spot
- **6+** — diminishing returns; manual review becomes punishing

Mix recommended: 2–3 direct business competitors (if also SERP competitors) + 1–2 publishers / niche specialists who dominate specific clusters.

## When project-context.md has defaults

If project context lists default competitors, validate them automatically (run `domain_intersection` with each, check overlap > 100). Report back: "Loaded 3 competitors from context, all validated as SERP competitors. Proceed?"

If a context-supplied competitor fails validation, flag and ask user to confirm exclusion or replacement.
