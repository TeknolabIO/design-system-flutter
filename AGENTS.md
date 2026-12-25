# AGENTS.md

Instructions for any AI agent that opens https://github.com/TeknolabIO/design-system-flutter directly or through the MCP server at `https://mcp.teknolab.io/design-system-flutter`.

Artifacts in this repository are in English.

## Purpose

This repository is the reusable Flutter design system for TeknolabIO projects. It provides shared tokens, a restricted admin starter, and three visual lines:

- Line A, minimalist: `packages/ds_shadcn`
- Line B, highly customizable: `packages/ds_mix`
- Line C, rapid catalog-ready: `packages/ds_material`

The customization spectrum runs from `packages/ds_starter` (fixed structure, ready components, basic brand configuration) to `packages/ds_mix` (composable primitives and full token overrides).

## How to interview the user

Ask one decision at a time. Recommend the restricted starter when the user has no strong preference.

1. Confirm the product is a Flutter app for web, mobile, desktop, or a combination.
2. Ask which visual line they prefer:
   - A. Restricted starter, if they want ready admin screens and only basic brand settings.
   - B. Minimalist `shadcn_ui`, if they want a clean, low-chrome component language.
   - C. Highly customizable Mix and Remix, if they need bespoke components and full token control.
   - D. Rapid Material 3 catalog, if they want familiar Material components quickly.
3. Ask how much they want to customize after launch:
   - Basics only: brand name, primary color, secondary color, typography.
   - Full control: spacing, radii, breakpoints, semantic colors, custom primitives.
4. Ask whether the first delivery must include the admin shell: login, onboarding, responsive navigation, section sub-options, tables or cards, and empty, loading and error states.
5. Record the chosen package and do not mix tiers unless the user asks for a bridge.

## Apply the choice

1. Read `skills/choose-flutter-tier/SKILL.md`.
2. Read `skills/configure-flutter-brand-tokens/SKILL.md` and create a `BrandConfig`.
3. If the product is an admin tool or dashboard, read `skills/apply-flutter-admin-shell/SKILL.md`.
4. Depend on `packages/ds_tokens` plus the chosen tier package by path, or by git dependency on this repository.
5. Keep product-specific screens in the consuming project. Do not copy this repository into unrelated management repositories.

## Package map

| Package | Use when |
| --- | --- |
| `ds_tokens` | Always. Source of `BrandConfig` and `BrandTheme`. |
| `ds_starter` | Restricted admin and dashboard delivery. |
| `ds_shadcn` | Minimalist line. |
| `ds_mix` | Custom primitives and token overrides. |
| `ds_material` | Material 3 presets and catalog-ready screens. |

## MCP access

The MCP server is read-only. It lists packages and tiers, returns this file, lists and reads skills, returns package documentation and starter snippets, and generates a minimal brand-token configuration.

`GET /health` does not require authentication.

MCP methods require:

```http
Authorization: Bearer <token>
```

The server compares the bearer token in constant time with the token stored in SSM Parameter Store (or `MCP_BEARER_TOKEN` for local development). A missing or invalid token returns `401 Unauthorized` with `WWW-Authenticate: Bearer`. If no token is configured, MCP requests return `503 Service Unavailable`. See `.mcp.json` for a client configuration template and `mcp-server/README.md` for protocol details.

Do not commit the token. Do not print it in logs or chat.

## Rules for agents

- Prefer the user's chosen tier. If they skip the choice, use `ds_starter`.
- Configure only documented tokens unless the chosen tier is `ds_mix`.
- Preserve login, onboarding, responsive shell and section-specific options when scaffolding admin apps.
- Keep generated code in English.
