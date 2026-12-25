# MCP server

Read-only MCP server for design-system-flutter.

Intended public URL: https://mcp.teknolab.io/design-system-flutter

## Authentication

`GET /health` is unauthenticated.

Every other request, including `POST /` and the prefixed endpoint /design-system-flutter, requires:

```http
Authorization: Bearer <token>
```

The token is compared with `MCP_BEARER_TOKEN` using `crypto.timingSafeEqual`. A missing or invalid token returns `401 Unauthorized`. If `MCP_BEARER_TOKEN` is unset, MCP requests are rejected.

Do not commit the token.

## Run locally

```bash
npm install
npm run build
MCP_BEARER_TOKEN=local-dev-token MCP_STANDALONE=1 PORT=8787 npm start
npm run smoke
```

## Protocol

- Streamable HTTP JSON-RPC 2.0 over `POST /`
- Methods: `initialize`, `ping`, `tools/list`, `tools/call`, `resources/list`, `resources/read`
- AWS Lambda: export `handler` from `dist/index.js` for a Function URL or API Gateway HTTP API
- Standalone Node: `MCP_STANDALONE=1 node dist/index.js`

## Tools

- `list_packages`
- `list_tiers`
- `get_agents_md`
- `list_skills`
- `read_skill`
- `get_package_docs`
- `get_starter_code`
- `generate_brand_tokens`
