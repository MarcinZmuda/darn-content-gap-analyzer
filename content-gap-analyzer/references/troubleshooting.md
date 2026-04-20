# Troubleshooting — common issues

Issues and fixes for both Domain Mode and Topic Mode. Organized by symptom.

---

## "DataForSEO returned empty result in Phase D1 (competitor discovery)"

**Diagnosis:** Target domain has insufficient organic footprint in the chosen market. `competitors_domain` endpoint needs target to rank for at least a few keywords to find overlap.

**Solutions:**

- Verify market: correct `location_code` and `language_code` for where target actually gets traffic
- Try alternate discovery: ask user for 2-3 known competitors manually, skip automatic discovery
- If target is pre-launch / very new (<6 months): discovery via business knowledge, not DataForSEO
- Consider switching to Topic Mode if user just wants content planning without competitor comparison

---

## "Claude doesn't see DataForSEO MCP tools"

- Skill is active but connector isn't enabled in this chat — check lower-left "+" → Connectors
- Connector connected but tools deferred — call `tool_search` to load DataForSEO tools
- Connector shows error — credentials issue, see `setup.md` troubleshooting

---

## "Analysis costs more than estimated"

Usually one of these:

- SERP Advanced (Phase D4 or T5) called on more than 30 head terms — cap at 30 unless budget allows more
- Keyword Suggestions (Phase D3) returned far more than 100 per seed — use `limit` parameter explicitly
- Multiple competitor intersection runs hit 1000-keyword limit each — expected at ~$0.01 each, not a bug
- Topic Mode called `ranked_keywords` on 20+ URLs instead of 15 — cap at 15

**Before heavy Phases D3-D4 / T2-T5**: always show running total and ask user confirmation if approaching 50% of budget cap.

---

## "Cluster scoring doesn't match business intuition"

Business Value axis (Axis 2) is most subjective. If user says "cluster X is obviously our #1 priority but it scored #7":

- Check business goal in project context — misaligned goal (said "leads" but meant "brand") flips scoring
- Check if cluster has transactional keywords — they should add +10 bonus
- Let user override: their domain knowledge > algorithm. Adjust weights, don't argue.

---

## "Claude keeps trying to use Phase D3 when I only want gap list"

User wants keyword gap only, not full roadmap. Respect scope:

- Skip Phase D3-D5 + Phase 6-8 if user says "just the gap keywords" or "I'll cluster myself"
- Deliverable becomes: dedupe list from Phase D2 with KD from bulk call, no clustering or scoring

---

## "AIO citations not showing up in Phase D4 / T5"

- `depth` parameter below 20 — increase to 20+
- Market without AIO rollout — check `serp_features` field, if no `ai_overview` in any response, AIO may not be enabled yet for that location
- Query type doesn't trigger AIO — Google reserves AIOs mostly for informational queries with complex synthesis. Transactional queries rarely show AIOs.

---

## "Project context fields conflict with user's prompt"

If user's prompt overrides project context (e.g., context says competitors X,Y,Z but prompt says "just X") — **prompt wins for this analysis**, context stays for future.

Always confirm: "I see project context lists 4 competitors but your prompt mentions only ifirma. Using ifirma only for this analysis? (yes/no)"

---

## "Topic Mode — seed keyword returned only 3-4 organic URLs"

Seed is too obscure or SERP is feature-heavy (AIO + PAA + shopping dominates, few blue links):

- Ask user to broaden: if user gave "rozwód kościelny w Polsce 2026 procedura", try just "rozwód kościelny"
- Check if topic is truly niche — some tiny topics legitimately have <10 ranking pages. In that case, Topic Mode output will be sparse. Warn user: "Only 4 URLs found, output will be narrow."
- Try different language variants: sometimes English keyword has better SERP coverage even for Polish user

---

## "Topic Mode — top 15 URLs are all from one domain"

Topic is monopolized by a single authority site (e.g., Wikipedia dominates for encyclopedic queries, or a single publisher owns the niche):

- Proceed anyway — user still gets keyword footprint of the dominant site
- Warn user: "Topic landscape is monopolized by [domain]. Your Topic Mode output reflects their content strategy — competing head-on will be hard."
- Suggest user reframe seed to something less dominated

---

## "GSC cross-check returned 0 matches"

- GSC siteUrl format mismatch: try both `https://example.pl/` and `sc-domain:example.pl`
- Date range too narrow: 90 days is default, check if user's site has traffic in that window
- GSC property newly added (<16 days old) — no data yet
- Fuzzy match URL: user gave `example.com` but GSC has `www.example.com` — check both

---

## "Phase T3 filter dropped too many keywords"

If user says "why did you drop 'najlepsza kancelaria rozwodowa warszawa'?":

- Respect user's override for this analysis
- Explain reasoning: "Filter flagged 'warszawa' as geo-restrictive"
- Loosen filter for similar keywords in this batch (learn within session)
- Remember: default to over-inclusive (Tier 3) rather than drop

See `topic-mode-filtering.md` for full filter logic and override examples.
