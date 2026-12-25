# MCP server

Read-only MCP server for design-system-flutter.

Public URL: https://mcp.teknolab.io/design-system-flutter

## Authentication

`GET /health` and `GET /design-system-flutter/health` are unauthenticated.

Every other request requires:

```http
Authorization: Bearer <token>
```

In AWS Lambda the expected token is read once per cold start from the SSM
Parameter Store `SecureString` named by `MCP_BEARER_TOKEN_SSM_PARAM`
(`/teknolab/mcp/design-system-flutter/bearer-token`). For local development, leave
`MCP_BEARER_TOKEN_SSM_PARAM` unset and set `MCP_BEARER_TOKEN` instead.

The comparison uses `crypto.timingSafeEqual`. A missing or invalid token
returns `401 Unauthorized` with `WWW-Authenticate: Bearer realm="mcp"`.
If no token source is configured, or the SSM parameter cannot be read, every
MCP request returns `503 Service Unavailable` (fail-closed).

Do not commit the token.

## Run locally

```bash
npm install
npm run build
MCP_BEARER_TOKEN=local-dev-token MCP_STANDALONE=1 PORT=8787 npm start
SMOKE_ENDPOINT=/design-system-flutter npm run smoke
```

## Lambda bundle

```bash
npm run build:lambda
```

This writes `lambda-bundle/`: a single CommonJS `index.js` (handler
`index.handler`, AWS SDK for SSM bundled) plus `content/` with
`AGENTS.md`, `README.md`, `skills/` and the `packages/` sources and
READMEs. The Lambda reads all documentation from its own bundle, with no
external fetches. Build artifacts (`.dart_tool/`, `build/`, lock files)
are excluded.

## Protocol

Stateless Streamable HTTP, JSON responses only (no SSE, no sessions):

- `POST /design-system-flutter` (also `/` and `/design-system-flutter/mcp`) with one JSON-RPC 2.0 message.
- `Content-Type: application/json` is required; `Accept` must allow
  `application/json` or `text/event-stream`.
- JSON-RPC notifications (no `id`) return `202 Accepted`.
- Batches are rejected with `400`.
- `initialize` negotiates `2025-03-26`, `2025-06-18` or `2025-11-25`;
  an unsupported `MCP-Protocol-Version` header returns `400`.
- Request bodies are limited to 256 KiB (`413` above that).
- `Origin`, when present, must match the request host or be listed in
  `MCP_ALLOWED_ORIGINS`.
- Responses carry `Cache-Control: no-store` and `X-Content-Type-Options: nosniff`.
- `GET` on the MCP path returns `405` with `Allow: POST`.

Client configuration template: [`.mcp.json`](../.mcp.json).

## Tools

- `list_packages`
- `list_tiers`
- `get_agents_md`
- `list_skills`
- `read_skill`
- `get_package_docs`
- `get_starter_code`
- `generate_brand_tokens`
