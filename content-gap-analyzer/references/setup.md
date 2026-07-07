# Connecting DataForSEO MCP to Claude

DataForSEO has an official MCP (Model Context Protocol) server at `https://mcp.dataforseo.com/http`. It uses HTTP Basic Auth — simple in most MCP clients, but Claude.ai web currently doesn't support Basic Auth in custom connectors (as confirmed by DataForSEO's own docs: *"You can connect most supported AI clients (except Claude) to DataForSEO MCP server using a streamable HTTP protocol"*).

So the setup path depends on which Claude client you use.

## Prerequisites

1. DataForSEO account with API access enabled
2. **API credentials** from [API Access tab](https://app.dataforseo.com/api-access) (NOT your dashboard login — look for "API Access" specifically; format: `login / password`)
3. Sufficient API credits ($1 free on signup, $50 minimum first deposit for production)
4. **Set a daily spending limit** in the DataForSEO dashboard before connecting anything — it's the first line of defense against runaway costs or a leaked credential/proxy URL

## Which path for which client?

| Client | Recommended option |
|---|---|
| **Claude.ai (web / mobile)** | Option A — Cloudflare Worker proxy (see [`SETUP-CLAUDE-AI.md`](../../SETUP-CLAUDE-AI.md) in repo root) |
| **Claude Desktop (Mac / Windows)** | Option B — npm local server (simplest, no proxy) |
| **Claude Code (terminal)** | Option C — direct Basic Auth via CLI |

## Option A — Claude.ai (via Cloudflare Worker proxy)

Claude.ai's custom connector UI only supports OAuth (no Basic Auth fields). To connect DataForSEO you need a thin proxy that injects the Authorization header server-side.

Full step-by-step in [`SETUP-CLAUDE-AI.md`](../../SETUP-CLAUDE-AI.md) at repo root. Summary:

1. Create free Cloudflare account
2. Create Worker named `dfs-proxy`
3. Paste provided proxy code
4. Add `DFS_LOGIN` and `DFS_PASSWORD` as Worker secrets (NOT plain text variables)
5. Add Worker URL as custom connector in Claude.ai (no auth needed in Claude.ai side — Worker handles it)

Total time: 15-30 minutes. Cost: $0 (Cloudflare Workers free tier handles 100k requests/day).

## Option B — Claude Desktop (local npm server)

Simplest path if you have Node.js 18+ installed.

Edit `claude_desktop_config.json`:
- Mac: `~/Library/Application Support/Claude/claude_desktop_config.json`
- Windows: `%APPDATA%\Claude\claude_desktop_config.json`

Add:

```json
{
  "mcpServers": {
    "dataforseo": {
      "command": "npx",
      "args": ["dataforseo-mcp-server"],
      "env": {
        "DATAFORSEO_USERNAME": "your_api_login",
        "DATAFORSEO_PASSWORD": "your_api_password",
        "ENABLED_MODULES": "SERP,KEYWORDS_DATA,DATAFORSEO_LABS"
      }
    }
  }
}
```

Restart Claude Desktop. Credentials stay on your machine.

## Option C — Claude Code (terminal)

```bash
# Generate base64 token from credentials
BASIC_TOKEN=$(echo -n "your_api_login:your_api_password" | base64)

# Add as remote MCP
claude mcp add --header "Authorization: Basic ${BASIC_TOKEN}" \
  --transport http dfs-mcp https://mcp.dataforseo.com/http
```

Verify with `/mcp` in Claude Code.

## Module selection — which modules to enable

This skill only uses three DataForSEO modules:

- **`SERP`** — AI Overview, PAA, featured snippet detection
- **`KEYWORDS_DATA`** — search volume, CPC
- **`DATAFORSEO_LABS`** — Domain Intersection, Ranked Keywords, KD, Suggestions

Disable these (not needed, they bloat context window and token costs):
- `ONPAGE`
- `BACKLINKS`
- `BUSINESS_DATA`
- `DOMAIN_ANALYTICS`
- `AI_OPTIMIZATION`

In Option B (Claude Desktop npm server) use `ENABLED_MODULES` env var. In Option A (Cloudflare Worker) and Option C (Claude Code) — module filtering happens server-side automatically once you've used the MCP a few times, or you can disable unused tools in client UI.

## Verify connection

Open a new chat and ask:

> "Check if DataForSEO is connected and list 3 available tools."

Claude should confirm and list tools like `dataforseo_labs_google_domain_intersection`, `serp_organic_live_advanced`, `dataforseo_labs_google_keyword_suggestions` (names per the official MCP server; other server builds may name them slightly differently).

## Troubleshooting

### "Authentication failed" / 401
- Used dashboard login instead of API credentials? Get API creds from API Access tab
- Password has special characters that need escaping? Regenerate without special chars

### "No credits"
- Top up account (minimum first deposit $50, pay-as-you-go after)

### "Couldn't reach the MCP server"
- Option A: check Worker is deployed and secrets are set as **Secret type** (not Plain text)
- Option B: `node --version` returns 18+? Try `npm install -g dataforseo-mcp-server` to pre-install
- Trailing slash on URL? Remove

### "No approval received" (Claude.ai only)
Known Claude.ai quirk where MCP tool approval dialog doesn't always render. Try:
1. Close chat, open new one
2. In new chat, enable connector BEFORE first prompt
3. Connector settings → look for "Auto-approve for this conversation"
4. If persistent — switch to Claude Desktop (Option B)

## Security

Your DataForSEO API password authenticates every request and costs money when misused. Treat it like any secret:

- **Never** paste into chat, screenshots, GitHub, Slack, email
- **Never** commit to public repo
- **If accidentally exposed:** regenerate immediately in [DataForSEO dashboard → API Access → Regenerate password](https://app.dataforseo.com/api-access). Old password becomes invalid in seconds.

For Option A (Cloudflare Worker): your Worker URL is effectively a proxy key. Anyone with the URL can spend your DataForSEO credits. Don't share publicly. If leaked, delete Worker and create new one with different name.

## Cost expectations for this skill

Budget **$1-5 per full content-gap analysis** for mid-sized site with 3-5 competitors (Domain Mode) or **$0.40-1.50** per Topic Mode analysis. See [`endpoints.md`](./endpoints.md) for per-call costs.

Large projects (10k+ keywords, 10+ competitors): $50-100. Always confirm scope with user before heavy operations.
