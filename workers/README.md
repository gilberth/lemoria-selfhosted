# Lemoria Workers (experimental)
Native, single-tenant Cloudflare Workers port of the memory core and conservative heuristic from Lemoria Platform 0.6.0. The original Docker installer remains unchanged.

## Architecture
Claude → HTTPS /mcp (stateless JSON-RPC Streamable HTTP) → Worker → D1 (SQLite FTS5, Unicode accent folding, history triggers).
One deployment, database and strong token per user. The project identifier is `default`; no shared accounts. No LLM, external inference, Docker, Vectorize or background service required.
Search is lexical, not neural or vector search; hybrid/vector mode requests return an explicit text-mode response. The heuristic analyzer creates pending proposals synchronously, never auto-applies. Explicit review is available via memory_review. Do not use one token across multiple users. The token holder has all tools, including review.

## Local verification
Node.js 22+:
```sh
npm test
```
Tests use Node SQLite as a D1 binding adapter; they are not Cloudflare integration tests.

## Cloudflare deployment
Use the current Cloudflare CLI (cf). See https://developers.cloudflare.com/d1/get-started/ and https://developers.cloudflare.com/cf/ .
1. Create a new D1 database for this installation, e.g. `lemoria-workers`.
2. Replace the placeholder ID in cloudflare.config.ts with the database UUID. Apply migrations/0001_init.sql via D1 migration tooling to that database before use.
3. Set the Worker secret `MCP_TOKEN` to at least 32 random characters (e.g. openssl rand -hex 32). Never put it in a committed config or URL.
4. Build/deploy with Cloudflare CLI per its project configuration guide; verify /health and /mcp. Use HTTPS and do not enable public caching of MCP.
5. Connect Claude Code:
```sh
claude mcp add --transport http lemoria https://YOUR_WORKER/mcp --header "Authorization: Bearer YOUR_TOKEN"
```
For Claude's remote connector use a client that supports custom Bearer headers; verify before relying on it. OAuth is not included. No credentials are committed.

## Behavior
MCP tools cover search, store, context, get, update, archive, history, decisions, relations, proposals, review, feedback and heuristic extraction. Core tool argument names follow the original where practical, with explicit differences: single project, no multi-tenant RBAC, no asynchronous jobs, no original REST API/Next.js UI, no billing, no resources/prompts, no semantic vector retrieval, no official migration importer. Response payloads are not guaranteed drop-in compatible with original clients. Context budget is an approximate character budget. Review actions must be user-approved; enforcement beyond the bearer token is a client responsibility.

For real data, set up backups, test restore, check consent and organizational policies, and verify Claude can store and retrieve a sample across new conversations. Do not expose confidential work data until the deployment is validated.
See NOTICE for origin and license.
