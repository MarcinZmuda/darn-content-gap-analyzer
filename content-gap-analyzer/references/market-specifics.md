# Market-specific aggregator filtering

Certain domains dominate transactional/informational SERPs in every market and typically show up as noise in competitor discovery for B2B/SaaS targets. Claude should filter these out unless the target is actually in e-commerce/publishing.

## Polish market

- **Code:** `location_code: 2616, language_code: "pl"`
- **E-commerce aggregators:** Allegro, Ceneo, Skapiec, Morele, Empik
- **News/informational:** WP, Onet, Interia, Gazeta, TVN24
- **Community:** Wykop, Reddit (growing for B2B IT and gaming)

## US market

- **Code:** `location_code: 2840, language_code: "en"`
- **E-commerce aggregators:** Amazon, eBay, Walmart, Target, Best Buy
- **News/informational:** CNN, Yahoo, MSN, Forbes, HuffPost
- **Community:** Reddit, Quora

## UK market

- **Code:** `location_code: 2826, language_code: "en"`
- **E-commerce:** Amazon UK, eBay UK, Argos, Currys, John Lewis
- **News:** BBC, Guardian, Sky, Mail Online
- **Community:** Reddit, Mumsnet (parenting), MoneySavingExpert

## German market

- **Code:** `location_code: 2276, language_code: "de"`
- **E-commerce:** Amazon.de, Otto, Idealo, Kaufland
- **News:** Spiegel, Bild, Welt, FAZ
- **Community:** Reddit.de, Gutefrage

## Spanish market

- **Code:** `location_code: 2724, language_code: "es"`
- **E-commerce:** Amazon.es, eBay.es, El Corte Inglés, PcComponentes
- **News:** ElPais, ElMundo, ABC, 20Minutos
- **Community:** Forocoches, Reddit

## French market

- **Code:** `location_code: 2250, language_code: "fr"`
- **E-commerce:** Amazon.fr, Cdiscount, Fnac, Darty
- **News:** Le Monde, Le Figaro, Libération, 20 Minutes
- **Community:** Reddit, JeuxVideo.com

---

## General rule across markets

For most **B2B/SaaS analyses**, exclude e-commerce aggregators and major news sites from competitor selection. They dominate volume but rarely represent real content competition for a specialized B2B tool.

For **e-commerce/retail targets**, include aggregators — they're the actual competition.

For **publisher/blog targets**, include news sites (they compete for the same informational queries).

## Auto-detection for other markets

For markets not listed above, Claude infers aggregators from Phase D1 competitor discovery output. Signals that a domain is an aggregator (not a content competitor):

- 100k+ keywords in the market
- Highly diverse topical coverage (rankings across dozens of unrelated industries)
- Listed prominently in top 100 for broad head terms regardless of niche
- Domain age 10+ years with consistent growth

Flag these during Phase D1 validation — user confirms or overrides before Phase D2.

## Common DataForSEO location codes reference

| Market | location_code | language_code |
|---|---|---|
| Poland | 2616 | pl |
| United States | 2840 | en |
| United Kingdom | 2826 | en |
| Germany | 2276 | de |
| Spain | 2724 | es |
| France | 2250 | fr |
| Italy | 2380 | it |
| Netherlands | 2528 | nl |
| Portugal | 2620 | pt |
| Brazil | 2076 | pt |
| Mexico | 2484 | es |
| Canada | 2124 | en |
| Australia | 2036 | en |
| Japan | 2392 | ja |
| South Korea | 2410 | ko |
| Czech Republic | 2203 | cs |
| Ukraine | 2804 | uk |

Full list at [DataForSEO locations endpoint](https://docs.dataforseo.com/v3/serp/google/locations/).
