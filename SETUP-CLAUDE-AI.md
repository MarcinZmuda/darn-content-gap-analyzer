# Setup for Claude.ai (web / mobile) users

**Problem:** Claude.ai custom connectors don't support Basic Auth, which is what DataForSEO MCP requires. DataForSEO's own documentation confirms: *"You can connect most supported AI clients (except Claude) to DataForSEO MCP server using a streamable HTTP protocol."*

**Solution:** Deploy a tiny Cloudflare Worker (free tier) as a proxy that adds the Authorization header from environment secrets before forwarding requests to DataForSEO. Takes 15-30 minutes, no coding needed beyond copy-paste.

This file documents the exact setup process. Claude Desktop and Claude Code users can skip this — they can use Basic Auth directly (see [`content-gap-analyzer/references/setup.md`](./content-gap-analyzer/references/setup.md) for those clients).

## Prerequisites

- DataForSEO account with API credentials ([API Access tab](https://app.dataforseo.com/api-access))
- Free [Cloudflare account](https://dash.cloudflare.com/sign-up)
- 15-30 minutes

## Architecture

```
Claude.ai conversation
      ↓
 Claude MCP client
      ↓  (HTTPS, no auth)
 Cloudflare Worker (dfs-proxy.YOUR-SUBDOMAIN.workers.dev)
      ↓  (adds Authorization: Basic <base64> header from secrets)
 DataForSEO MCP server (mcp.dataforseo.com/http)
      ↓
 DataForSEO API
```

The Worker receives raw requests from Claude, injects the auth header using stored secrets, and forwards to DataForSEO. Credentials stay in Cloudflare, never transit through Claude.

## Step 1 — Cloudflare account

Sign up at https://dash.cloudflare.com/sign-up. Verify email. Choose **Free** plan when prompted.

## Step 2 — Create Worker

1. Cloudflare dashboard → **Workers & Pages** (left sidebar, may be under "Compute")
2. Click **Create** → **Create Worker** (NOT Pages)
3. If you get "Ship something new" screen, click **"Start with Hello World!"**
4. Name the worker: `dfs-proxy` (or any valid name; lowercase, no spaces)
5. Click **Deploy**

You'll get a URL like `https://dfs-proxy.YOUR-SUBDOMAIN.workers.dev`. Note it.

## Step 3 — Replace Worker code

1. From your Worker's page, click **Edit code**
2. Select all default code (Ctrl+A) → Delete
3. Paste:

```javascript
export default {
  async fetch(request, env) {
    // Handle CORS preflight
    if (request.method === 'OPTIONS') {
      return new Response(null, {
        headers: {
          'Access-Control-Allow-Origin': '*',
          'Access-Control-Allow-Methods': 'GET, POST, DELETE, OPTIONS',
          'Access-Control-Allow-Headers': 'Content-Type, Authorization, Mcp-Session-Id, Mcp-Protocol-Version',
          'Access-Control-Max-Age': '86400',
        },
      });
    }

    // Check that secrets are configured
    if (!env.DFS_LOGIN || !env.DFS_PASSWORD) {
      return new Response('Missing DFS_LOGIN or DFS_PASSWORD secrets', { status: 500 });
    }

    // Build Basic Auth token
    const token = btoa(`${env.DFS_LOGIN}:${env.DFS_PASSWORD}`);

    // Forward to DataForSEO MCP
    // (root path "/" must not become a trailing slash on the target URL)
    const url = new URL(request.url);
    const path = url.pathname === '/' ? '' : url.pathname;
    const targetUrl = `https://mcp.dataforseo.com/http${path}${url.search}`;

    const newHeaders = new Headers(request.headers);
    newHeaders.set('Authorization', `Basic ${token}`);
    newHeaders.delete('host');
    newHeaders.delete('cf-connecting-ip');
    newHeaders.delete('cf-ipcountry');
    newHeaders.delete('cf-ray');
    newHeaders.delete('cf-visitor');

    const response = await fetch(targetUrl, {
      method: request.method,
      headers: newHeaders,
      body: (request.method === 'GET' || request.method === 'HEAD') ? undefined : request.body,
    });

    // Add CORS headers to response
    const responseHeaders = new Headers(response.headers);
    responseHeaders.set('Access-Control-Allow-Origin', '*');
    responseHeaders.set('Access-Control-Expose-Headers', 'Mcp-Session-Id, Mcp-Protocol-Version');

    return new Response(response.body, {
      status: response.status,
      headers: responseHeaders,
    });
  },
};
```

4. Click **Deploy** (top right)

The preview will now show `Missing DFS_LOGIN or DFS_PASSWORD secrets`. That's correct — secrets not set yet.

## Step 4 — Add secrets

1. Exit the code editor (back arrow or breadcrumb)
2. Go to worker's **Settings** tab → **Variables and Secrets**
3. Click **+ Add**
4. First secret:
   - **Type:** Secret (NOT Plain text)
   - **Variable name:** `DFS_LOGIN`
   - **Value:** your DataForSEO API login (usually an email)
5. Save
6. Click **+ Add** again
7. Second secret:
   - **Type:** Secret
   - **Variable name:** `DFS_PASSWORD`
   - **Value:** your DataForSEO API password (from API Access tab, NOT dashboard login)
8. Save
9. If a banner "Deploy to apply" appears, click **Deploy**

## Step 5 — Test the Worker

Open a terminal and run (replace `YOUR-SUBDOMAIN`):

```bash
curl -X POST https://dfs-proxy.YOUR-SUBDOMAIN.workers.dev \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"test","version":"1.0"}}}'
```

Expected: JSON response with DataForSEO server info (name, version, capabilities).

If fail:
- **401 Unauthorized** — wrong credentials. Regenerate API password in DataForSEO, update `DFS_PASSWORD` secret.
- **500 Missing DFS_LOGIN** — secrets not saved or wrong type. Re-add as **Secret** (not Plain text).
- **Timeout** — Cloudflare's free tier has limits but usually works. Try once more.

## Step 6 — Add to Claude.ai

1. Claude.ai → Settings → **Customize** → **Connectors** → **Add custom connector**
2. Fill in:
   - **Name:** `DataForSEO`
   - **URL:** `https://dfs-proxy.YOUR-SUBDOMAIN.workers.dev` (your Worker URL)
3. Leave OAuth fields empty
4. Click **Add**

## Step 7 — Enable and verify

1. Open a **new chat**
2. Click **+** (bottom-left) → **Connectors** → toggle on **DataForSEO**
3. Ask Claude: *"Check if DataForSEO is connected and list 3 available tools."*

Claude should confirm and list tools like `dataforseo_labs_google_domain_intersection`, `serp_organic_live_advanced`.

## Security notes

**The Worker URL is effectively a password.** Anyone who has it can use your DataForSEO account ($1 trial → $50 top-ups come out of your pocket).

- Don't commit the URL to public repos, Slack threads, screenshots, Twitter
- Don't share with untrusted parties
- If suspected leak: delete the Worker in Cloudflare and create a new one with a different name (new URL)

Optional hardening (not required for personal use):

- **Secret path segment** — Claude.ai custom connectors can't send custom headers, so a header check would break the integration. Instead, put a random secret in the connector URL path and verify it in the Worker:
  1. Register the connector URL as `https://dfs-proxy.YOUR-SUBDOMAIN.workers.dev/s3cr3t-r4ndom-str1ng`
  2. At the top of `fetch()`, after the OPTIONS block, add:
     ```javascript
     const SECRET = '/s3cr3t-r4ndom-str1ng';
     if (!new URL(request.url).pathname.startsWith(SECRET)) {
       return new Response('Not found', { status: 404 });
     }
     ```
  3. Strip the secret before forwarding: `const path = url.pathname.slice(SECRET.length) || '';` (replaces the `path` line in the base code)
- Rotate DataForSEO password monthly
- **Set daily spending limit in DataForSEO dashboard** — do this regardless of other hardening; it caps the damage from any leak

## Troubleshooting: "No approval received" errors in Claude.ai

If Claude tries to call a DataForSEO tool and gets `No approval received` three times in a row, the MCP approval dialog isn't rendering in your UI. Workarounds:

1. In the conversation, bottom-left → click connector name (not toggle) → look for "Always allow" or "Auto-approve for this conversation" → enable
2. Close the chat, open new one, set approvals before first prompt
3. If still broken, this is a known Claude.ai issue — switch to Claude Desktop (same account, same skills, no proxy needed)

## Cost

- **Cloudflare Workers free tier:** 100,000 requests/day, no cost. A full content gap analysis uses ~50-200 requests. You could run 500+ analyses/day on the free tier.
- **DataForSEO:** pay-per-query, $0.40-5 per analysis typical (more for enterprise scale).

No cost for the proxy layer.
