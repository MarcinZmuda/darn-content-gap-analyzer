# Project Context — Template

> **What this is:** A structured context the content-gap-analyzer skill reads first so it doesn't ask the same setup questions every run. Fill it once per project, reuse across analyses.
>
> **How to use (pick one):**
> - **Paste the filled version directly into chat** when starting an analysis ("Here's my project context: ..."). Simplest, works everywhere.
> - **Save as an artifact** in your conversation (let Claude save the filled context as a markdown artifact — then paste the artifact at start of future analyses).
> - **Memory** — if you have Claude memory enabled, ask Claude to remember your project context for future chats. Most portable.
> - **Claude Desktop / Claude Code:** save as `.claude/project-context-[domain].md` in your working directory and tell Claude to load it.
>
> You don't need to edit this template file inside the skill folder. This template is just a reference showing what fields to fill.

---

## Target

**Domain:** [your-domain.com]
**Site type:** [SaaS B2B | E-commerce | Blog | Publisher | Local services | Agency | Personal brand]
**Stage:** [pre-launch | early traction | scaling | mature]
**Approximate organic traffic:** [unknown | 1k–10k/month | 10k–100k | 100k+]

## Market

**Country code:** [2840 for US, 2826 for UK, 2276 for DE, 2616 for PL — see `market-specifics.md` for full list]
**Language:** [en | pl | de | es | fr | any DataForSEO supports]
**Geographic focus:** [whole country | major cities only | specific region]
**Currency for CPC analysis:** [USD | GBP | EUR | PLN | etc]

## ICP (Ideal Customer Profile)

**Who buys / signs up:**
[1 sentence — e.g. EN: "US-based indie SaaS founders earning $5-20k MRR who need email automation"; PL: "Polish freelancers and sole proprietors (DG) earning 5k–30k PLN/month who need monthly invoicing"]

**Top job titles or roles:**
[E.g. "Solo founder, freelance developer, marketing consultant, e-commerce store owner"]

**Top pain points (3 max):**
1. [E.g. PL: "Issuing first invoice without an accountant"; US/UK: "Keeping receipts organized for quarterly tax filing"; generic: "First pain point your ICP has that your product solves"]
2. [E.g. PL: "Understanding JPK_V7 and other tax filings"; US: "Understanding 1099 forms for contractors"; DE: "Handling Umsatzsteuervoranmeldung monthly"]
3. [E.g. "Switching from a more expensive competitor"]

**What they search for** (free-text, helps with intent matching):
[E.g. PL: "faktura wzór, JPK ostatni dzień, fakturowanie online tanie"; US: "invoice template free, self employed taxes, freshbooks alternative"; be specific to your market and language]

## Competitors

### Direct business competitors (sell similar product to similar buyer)

1. [competitor1.pl] — [brief: "biggest player, owns commercial keywords"]
2. [competitor2.pl] — [brief]
3. [competitor3.pl] — [brief]

### SERP competitors (rank for same queries; may or may not be business competitors)

1. [serp-comp1.pl] — [brief: "publisher dominating informational queries"]
2. [serp-comp2.pl] — [brief]

### Domains to exclude (aggregators that dominate but aren't realistic competition)

[E.g. "wikipedia.org, allegro.pl, ceneo.pl, reddit.com, youtube.com, gov.pl"]

## Brand voice

**Tone:** [Choose 2–3: concise | formal | technical | friendly | authoritative | educational | conversational | industry jargon | plain language. PL equivalents: zwięzły | formalny | techniczny | przyjazny | autorytatywny | edukacyjny | konwersacyjny | branżowy żargon | bez korpomowy]

**Voice rules** (used in article briefs):
- [E.g. PL: "Always 'ty', never 'Pan/Pani'"; DE: "Always 'du', never 'Sie'"; FR: "Always 'tu' unless target is corporate"; EN: address reader as "you"]
- [E.g. "No corporate jargon (synergy, leverage, optimize)"]
- [E.g. "Use local examples and local currency (PLN / USD / EUR / GBP)"]
- [E.g. "First sentence must be specific (number or concrete fact), never generic"]

**Forbidden patterns:**
- [E.g. "Don't compare prices directly with competitors (legal)"]
- [E.g. "Don't promise specific tax outcomes ('zaoszczędzisz X PLN')"]

## Business goal

**Primary KPI:** [organic traffic | leads / signups | sales / revenue | brand mentions | AI citations | newsletter signups | other]

**Secondary KPIs (optional):**
[E.g. "Average position for top 50 commercial keywords, AIO citation count"]

**Goal in concrete numbers:**
[E.g. "+50% organic traffic in 6 months, 200 free trial signups/month from organic"]

## Content stack (current state)

**Approximate published content count by type:**
- Blog posts: [N]
- Landing pages: [N]
- Tools / calculators: [N]
- Comparison pages (us vs X): [N]
- Templates / downloadables: [N]
- Help docs / KB articles: [N]
- Videos / YouTube: [N]

**Current top topical clusters** (where you have multiple pages):
1. [Cluster name — e.g. "Faktury VAT" — N articles]
2. [Cluster name — N articles]
3. [Cluster name — N articles]

**Known weaknesses or gaps you suspect** (free text, helps Claude validate findings):
[E.g. "We have nothing on JPK, no tutorials for first-time invoice issuers, no comparison pages."]

## Resources

**DataForSEO budget per analysis:** [$X — typical $10–20]
**Content publishing capacity per month:** [N articles, N updates]
**Whose voice can we credibly use** (for information-gain "expert quote" angle): 
[E.g. "Our CEO has 8 years of accounting experience; our CTO comments on technical/security topics"]

**First-party data we have** (for information-gain "original data" angle):
[E.g. "12 000 active users, 200k invoices/month, customer onboarding flow data, churn reasons survey"]

**Niches we credibly own** (for information-gain "niche" angle):
[E.g. "Freelance developers, design agencies, e-commerce on Shopify"]

## Skill behavior preferences

**Output format default:** [markdown report | xlsx file | both]
**Brief language:** [Polish | English | both]
**Show running cost during analysis:** [yes | no]
**Default cluster size threshold:** [3 keywords minimum] [15 keywords maximum before split]
**Roadmap size:** [top 10 | top 20 | top 30 clusters]

---

## Notes (free-form)

[Any other context Claude should know — recent algorithm hits, planned product launches, seasonal patterns, regulatory considerations, anything that would change priorities.]
