# design-system-flutter

Reusable Flutter design system for TeknolabIO multiplatform apps (web, mobile and desktop), including admin and dashboard shells.

Repository: https://github.com/TeknolabIO/design-system-flutter

This repository is public so agents can read the packages, `AGENTS.md` and `skills/` with less friction. A later discussion may restrict access to authorized TeknolabIO projects.

## Tiers

The packages cover three visual lines and a spectrum from restricted to fully customizable.

| Tier | Package | Line | Customization |
| --- | --- | --- | --- |
| Shared tokens | `packages/ds_tokens` | All | Brand name, primary, secondary, neutrals, semantic colors, typography, spacing, radii, breakpoints |
| Restricted starter | `packages/ds_starter` | General / opinionated | Consuming project configures basics only. Ready components and a full admin shell |
| Minimalist | `packages/ds_shadcn` | A | `shadcn_ui` bridge and admin shell adapter |
| Highly customizable | `packages/ds_mix` | B | Mix and Remix tokens and composable primitives |
| Rapid catalog-ready | `packages/ds_material` | C | Material 3 presets on top of the starter shell |

Start with `AGENTS.md` when an agent is applying this design system.

## Agent skills

- `skills/choose-flutter-tier/SKILL.md`
- `skills/configure-flutter-brand-tokens/SKILL.md`
- `skills/apply-flutter-admin-shell/SKILL.md`

## MCP server

`mcp-server/` is a read-only TypeScript MCP server intended for `https://mcp.teknolab.io/design-system-flutter`.

- `POST /` speaks MCP Streamable HTTP (JSON-RPC 2.0).
- `GET /health` is unauthenticated.
- Every MCP request requires `Authorization: Bearer <token>`, compared in constant time with the token stored in SSM Parameter Store (or `MCP_BEARER_TOKEN` locally).
- Missing or invalid tokens receive `401 Unauthorized` with `WWW-Authenticate: Bearer`; if the server has no token configured it answers `503 Service Unavailable`.
- Client configuration template: `.mcp.json`.

See `mcp-server/README.md`.

## Local checks

```bash
cd packages/ds_tokens && flutter test
cd packages/ds_starter && flutter test
cd mcp-server && npm install && npm run build && npm run smoke
```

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
