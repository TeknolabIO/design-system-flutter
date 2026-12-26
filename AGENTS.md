# AGENTS.md

Instructions for any AI agent that opens https://github.com/TeknolabIO/design-system-flutter directly or through the MCP server at `https://mcp.teknolab.io/design-system-flutter`.

Artifacts in this repository are in English.

## Purpose

This repository is the reusable Flutter design system for TeknolabIO projects. It provides shared tokens, a restricted admin starter, and three visual lines:

- Line A, minimalist (**official default**): `packages/ds_shadcn`
- Line B, highly customizable: `packages/ds_mix`
- Line C, rapid catalog-ready: `packages/ds_material`

The customization spectrum runs from `packages/ds_starter` (fixed structure, ready components, basic brand configuration) to `packages/ds_mix` (composable primitives and full token overrides).

## Official Default Tier Rule

When a user simply asks an agent to implement a dashboard or Flutter app (describing what they want built or inferred from conversation context) **without specifying a tier**, **use `ds_shadcn` (with `ds_tokens`) as the official default**.

`ds_shadcn` provides the modern, clean minimalist `shadcn_ui` language already integrated with `ShadApp`, `ShadcnBrandBridge`, `ShadcnAdminShellAdapter`, Login, Onboarding, responsive navigation, section sub-options, and `BrandConfig` color customization. Only switch to another tier when the user explicitly requests it or their requirements clearly demand `ds_starter`, `ds_mix`, or `ds_material`.

## How to interview the user

If the user already described what they want built and did not request a specific tier, proceed directly with the official default (`ds_shadcn`) or confirm it briefly. When interviewing for a tier choice, ask one decision at a time:

1. Confirm the product is a Flutter app for web, mobile, desktop, or a combination.
2. Ask which visual line they prefer:
   - A. Minimalist `shadcn_ui` (**default**, `ds_shadcn`), for a modern, clean, low-chrome component language with ready login, onboarding, and responsive admin shell.
   - B. Restricted starter (`ds_starter`), if they want fixed admin screens and only basic brand settings.
   - C. Highly customizable Mix and Remix (`ds_mix`), if they need bespoke components and full token control.
   - D. Rapid Material 3 catalog (`ds_material`), if they want familiar Material components quickly.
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
| `ds_shadcn` | **Official default.** Minimalist `shadcn_ui` line with `ShadApp`, `ShadcnBrandBridge`, and `ShadcnAdminShellAdapter`. |
| `ds_starter` | Restricted admin and dashboard delivery with fixed structure. |
| `ds_mix` | Custom primitives and full token overrides. |
| `ds_material` | Material 3 presets and catalog-ready screens. |

## MCP access

The MCP server is read-only. It lists packages and tiers, recommends a tier (defaulting to `ds_shadcn`), returns this file, lists and reads skills, returns package documentation and starter snippets, and generates a minimal brand-token configuration.

`GET /health` does not require authentication.

MCP methods require:

```http
Authorization: Bearer <token>
```

The server compares the bearer token in constant time with the token stored in SSM Parameter Store (or `MCP_BEARER_TOKEN` for local development). A missing or invalid token returns `401 Unauthorized` with `WWW-Authenticate: Bearer`. If no token is configured, MCP requests return `503 Service Unavailable`. See `.mcp.json` for a client configuration template and `mcp-server/README.md` for protocol details.

Do not commit the token. Do not print it in logs or chat.

## Rules for agents

- Prefer the user's chosen tier. If they do not specify a tier or skip the choice, use **`ds_shadcn`** (official default).
- Configure only documented tokens unless the chosen tier is `ds_mix`.
- Preserve login, onboarding, responsive shell and section-specific options when scaffolding admin apps.
- Keep generated code in English.

## Atomic Design catalog

Every tier package exports the shared catalog from packages/ds_foundation, styled by the ambient DsCatalogScope look (starter, shadcn, mix, material).

Tokens in ds_tokens:

- DsThemeMode: light, dark, system.
- DsContrastMode: normal, high. High contrast strengthens ink, borders and focus rings.
- DsTone: neutral, primary, secondary, success, warning, danger, info.
- DsOpacity and BrandConfig.resolveColors.

Atoms: DsButton (primary, secondary, outline, ghost, destructive), DsIconButton, DsFab, DsCheckbox, DsRadio, DsSwitch, DsLabel, DsChip, DsStatusChip, DsIconBadge, DsAvatar, DsSkeleton, DsSpinner, DsProgressBar, DsDisclosureChevron, DsDisclosureRow, DsCatalogGap.

Molecules: DsCatalogTextField, DsSelect, DsRadioGroup, DsSegmentedControl, DsQuantityStepper, DsFileDrop with DsPickedFile, DsTabs, DsFilterBar, DsPagination, DsStepper, DsAccordion, DsSurfaceCard, DsMetricCard, DsModuleCard, showDsToast, DsChartLegend, DsThemeToolbar.

States already in the starter tier: DsEmptyState, DsLoadingState, DsErrorState.

Organisms: showDsModal (DsModalPlacement.dialog or sheet), showDsConfirmDialog, DsMenu, DsCatalogTable, DsDateTimePicker, DsLineChart, DsBarChart, DsDonutChart, DsCarousel, DsTopBar, DsSideNav, DsFooter.

Templates: DsAppShell, DsHubTemplate, DsAuthTemplate, DsSectionTemplate, plus the existing DsLoginPage, DsOnboardingPage and DsAdminShell.

Widgetbooks: https://design-system.teknolab.io/flutter/widgetbook/<tier>/ with folders Tokens & Theme, Atoms, Molecules, States, Organisms, Charts & Media, and Templates.
