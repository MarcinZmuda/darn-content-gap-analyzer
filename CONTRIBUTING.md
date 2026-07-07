# Contributing to Darn

Thank you for your interest. **Darn** (content-gap-analyzer skill) is actively used in production, so contributions that expand its usefulness or fix real bugs are especially welcome.

## Ways to contribute

### Report bugs

If a DataForSEO call returns unexpected results, or the skill triggers when it shouldn't (or doesn't trigger when it should), open an issue with:

1. What prompt you used
2. What the skill did
3. What you expected
4. Which Claude client (Claude.ai / Desktop / Code)
5. Skill version from `SKILL.md` frontmatter

Smoke tests in real conditions have already caught one critical semantic bug in v3.0 → v3.1. More are welcome.

### Add market defaults

The skill defaults to Polish market (`location_code: 2616`). PRs for other markets are especially useful:

- Location codes and language codes
- Noise/aggregator domain lists specific to that market (e.g. Allegro/Ceneo for PL, Amazon/eBay for US/UK)
- Local publisher patterns that inflate "gap" numbers without being real competitors
- Any market-specific rank tracking quirks

Add your market's section to `references/market-specifics.md` (location codes + aggregator/noise domains, following the existing per-market format).

### Information-gain prompt templates

The six information-gain angles in `references/information-gain.md` use LLM prompts for angle discovery. Industry-specific prompts (healthcare, finance, legal, e-commerce, DevTools, etc.) would add real value. PRs for these are welcome in a new `references/industry-prompts/` folder.

### DataForSEO endpoint updates

DataForSEO ships new endpoints regularly. If you find one underused for content gap analysis, document it in `references/endpoints.md` with:

- When to use it
- Example parameters
- Cost estimate
- What it adds to the 5-dimension analysis

### Translations

README, SKILL.md, and reference files are currently English with some Polish trigger phrases. Full translations to other languages welcome. Keep file structure; create `README.xx.md` for the target language.

## PR process

1. Fork the repo
2. Create a feature branch: `git checkout -b feature/your-change`
3. Make your changes
4. Update CHANGELOG.md under `## [Unreleased]` section
5. Bump version in `SKILL.md` frontmatter if behavior changes (follow semver)
6. Open PR with:
   - Description of what changed and why
   - If a bug fix — how to reproduce the old behavior
   - Test evidence (smoke test output if possible)

## Code / content style

- **SKILL.md** should stay readable by Claude directly — dense but unambiguous, no filler, no redundancy
- **Reference files** can be longer and more explanatory — they're loaded on-demand
- **Examples** always use real-world-plausible domains and numbers, never placeholders like `example.com` or `keyword X`
- **Markdown**: headers for structure, code blocks for API parameters, tables for data comparison, plain prose otherwise
- **No emoji** in SKILL.md or reference files (can be used sparingly in README)
- **English** for instructions to Claude, but user-facing examples / triggers can be multilingual

## Testing changes

Before submitting PR, at minimum run a smoke test in a real Claude conversation:

1. Upload the modified skill
2. Open a new chat, enable skill + DataForSEO connector
3. Run a small analysis (1 competitor, 100 keyword limit, <$1 budget)
4. Confirm skill behaves as expected, API calls use correct parameters

If your PR affects the report deliverable, run at least one full analysis and attach the output xlsx (anonymized) to the PR.

## Code of conduct

Be decent. Disagree on ideas, not on people. Assume good faith. Nothing else to say here.

## License

By contributing, you agree your contributions will be licensed under the MIT license (same as the project).

## Questions

Open a GitHub Discussion or issue tagged `question`. For private questions contact the maintainer at [marcinzmuda.com](https://marcinzmuda.com).
