# API call templates — for users without MCP connected

If DataForSEO MCP isn't connected, these curl / Python / Make templates let user run calls externally and paste results back.

## Authentication

DataForSEO uses HTTP Basic Auth with API credentials (NOT dashboard login).

**Credential hygiene:** don't type the password literally into commands — it lands in shell history. Export once per session (`export DFS_LOGIN=... DFS_PASSWORD=...`) and reference the variables, or use `~/.netrc`.

- **curl:** `-u "$DFS_LOGIN:$DFS_PASSWORD"`
- **Python:** `requests.auth.HTTPBasicAuth`
- **Make.com:** built-in Basic Auth on HTTP module
- **n8n:** credential type "Basic Auth"

---

## curl templates

### Phase 1 — Competitors

```bash
curl -X POST "https://api.dataforseo.com/v3/dataforseo_labs/google/competitors_domain/live" \
  -u "$DFS_LOGIN:$DFS_PASSWORD" \
  -H "Content-Type: application/json" \
  -d '[{
    "target": "example.pl",
    "location_code": 2616,
    "language_code": "pl",
    "limit": 20,
    "intersections": true,
    "order_by": ["intersections,desc"]
  }]'
```

### Phase 2 — Domain Intersection (gap)

```bash
# NOTE: In gap mode (intersections:false), target1 ranks and target2 doesn't.
# Put YOUR competitor as target1, YOUR domain as target2.
curl -X POST "https://api.dataforseo.com/v3/dataforseo_labs/google/domain_intersection/live" \
  -u "$DFS_LOGIN:$DFS_PASSWORD" \
  -H "Content-Type: application/json" \
  -d '[{
    "target1": "competitor.pl",
    "target2": "your-domain.pl",
    "location_code": 2616,
    "language_code": "pl",
    "include_serp_info": true,
    "intersections": false,
    "limit": 1000,
    "filters": [
      ["first_domain_serp_element.rank_group", "<=", 10]
    ],
    "order_by": ["first_domain_serp_element.etv,desc"]
  }]'
```

### Phase 3 — Keyword Suggestions

```bash
curl -X POST "https://api.dataforseo.com/v3/dataforseo_labs/google/keyword_suggestions/live" \
  -u "$DFS_LOGIN:$DFS_PASSWORD" \
  -H "Content-Type: application/json" \
  -d '[{
    "keyword": "head term",
    "location_code": 2616,
    "language_code": "pl",
    "include_serp_info": true,
    "include_seed_keyword": true,
    "limit": 100,
    "filters": [["keyword_data.keyword_info.search_volume", ">=", 50]]
  }]'
```

### Phase 4 — SERP Advanced (with AIO)

```bash
curl -X POST "https://api.dataforseo.com/v3/serp/google/organic/live/advanced" \
  -u "$DFS_LOGIN:$DFS_PASSWORD" \
  -H "Content-Type: application/json" \
  -d '[{
    "keyword": "head term",
    "location_code": 2616,
    "language_code": "pl",
    "device": "desktop",
    "depth": 20,
    "people_also_ask_click_depth": 4
  }]'
```

### Phase 5 — Bulk Keyword Difficulty

```bash
curl -X POST "https://api.dataforseo.com/v3/dataforseo_labs/google/bulk_keyword_difficulty/live" \
  -u "$DFS_LOGIN:$DFS_PASSWORD" \
  -H "Content-Type: application/json" \
  -d '[{
    "keywords": ["kw1", "kw2", "kw3"],
    "location_code": 2616,
    "language_code": "pl"
  }]'
```

---

## Python template (full workflow)

```python
import os
import requests
from requests.auth import HTTPBasicAuth

AUTH = HTTPBasicAuth(os.environ["DFS_LOGIN"], os.environ["DFS_PASSWORD"])
BASE = "https://api.dataforseo.com/v3"
LOC = 2616         # Poland
LANG = "pl"

def post(endpoint, payload):
    r = requests.post(f"{BASE}{endpoint}", auth=AUTH, json=[payload])
    r.raise_for_status()
    data = r.json()
    # DataForSEO returns HTTP 200 even when the task failed — check task status
    task = data["tasks"][0]
    if task["status_code"] != 20000:
        raise RuntimeError(f"DataForSEO task error {task['status_code']}: {task['status_message']}")
    return data

# Phase 1
competitors = post(
    "/dataforseo_labs/google/competitors_domain/live",
    {
        "target": "your-domain.pl",
        "location_code": LOC,
        "language_code": LANG,
        "limit": 20,
        "intersections": True,
        "order_by": ["intersections,desc"],
    },
)

# Phase 2 — gap per competitor
# NOTE: DataForSEO gap mode (intersections=False) returns keywords where
# target1 ranks and target2 doesn't. So: target1 = competitor, target2 = your domain.
def gap(competitor, your_domain):
    return post(
        "/dataforseo_labs/google/domain_intersection/live",
        {
            "target1": competitor,         # has rankings
            "target2": your_domain,        # we're finding gaps for
            "location_code": LOC, "language_code": LANG,
            "include_serp_info": True, "intersections": False,
            "limit": 1000,
            "filters": [
                ["first_domain_serp_element.rank_group", "<=", 10],
            ],
            "order_by": ["first_domain_serp_element.etv,desc"],
        },
    )

YOUR_DOMAIN = "your-domain.pl"
gap_results = {c: gap(c, YOUR_DOMAIN) for c in 
               ["competitor1.pl", "competitor2.pl", "competitor3.pl"]}

# Phase 5 — KD bulk
all_kws = set()
for result in gap_results.values():
    for item in result["tasks"][0]["result"][0]["items"]:
        all_kws.add(item["keyword_data"]["keyword"])

kd = post(
    "/dataforseo_labs/google/bulk_keyword_difficulty/live",
    {
        "keywords": list(all_kws)[:1000],
        "location_code": LOC, "language_code": LANG,
    },
)
```

---

## Make.com workflow

Public template: `make.com/en/templates/18466-run-a-ranked-keyword-gap-analysis-using-dataforseo-and-notion`

Adapt for PL: change location to 2616, language to "pl".

Node chain:
1. Webhook trigger or scheduler
2. HTTP → Domain Intersection (iterator over competitors)
3. Data Store → write raw gap data
4. Aggregator → merge across competitors, dedupe
5. HTTP → Bulk KD for unique keywords
6. Text parser → attach KD to rows
7. HTTP → SERP Advanced for top 30 head terms
8. Data Store → final output

## n8n workflow

Public template: `n8n.io/workflows/11216-find-low-competition-keyword-opportunities-with-dataforseo`

Adapt: locationCode 2616, languageCode "pl", add Domain Intersection node, add Bulk KD node.

---

## Feeding results back to Claude

After external runs, paste JSON or summary back. For large responses (>100KB), save as `.json` and upload — Claude reads file.

Example:
```
User: I ran Domain Intersection for my-domain.pl vs competitor.pl. 
      JSON attached. Analyze and identify top 20 gap clusters.

Claude: [reads file, runs clustering and scoring per skill workflow]
```

This mode works but is clunky. **MCP is much smoother** — see `setup.md`.
