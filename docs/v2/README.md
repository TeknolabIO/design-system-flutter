# Design system v2: unified component contract

Status: design and groundwork only. Nothing in this directory is implemented yet.
Branch: `v2`, created from `main` at `6530693`. `main` stays on the v1 API until v2 is implemented and released.

## Why

Today an app chooses a tier by importing a tier package, and the tier packages do not expose one API:

- `ds_shadcn` re-exports `shadcn_ui`, and `ds_mix` re-exports `mix` and `remix`, so apps can reach the underlayers.
- Several components exist twice with different names and parameters: `DsTextField` and `DsCatalogTextField`, `DsButton` and `DsCatalogButton` (plus `DsMixButton`), `DsCard` and `DsSurfaceCard`, `DsBadge` and `DsStatusChip`, `DsDataTable` and `DsCatalogTable`, `DsStatCard` and `DsMetricCard`.
- Shells and app roots are tier-specific: `DsAdminShell`, `DsAppShell`, `ShadcnAdminShellAdapter`, `DsMaterialAdminShell`, `DsStarterApp`, `ShadcnBrandApp`, `DsMaterialApp`, `DsMixScope`.
- Most catalog widgets are painted by `ds_foundation` and only change radii, heights and colors through `DsCatalogScope`/`DsPaint`. The underlayers are mostly used for theming and in Widgetbook tier stories, not as the component implementation.

v2 makes the design system expose one component contract: the same names and the same API in every tier, built on hidden underlayers (our starter painting, `shadcn_ui`, Material 3, Mix/Remix). Apps never import or see an underlayer. Switching tier is one configuration at startup, with no screen changes. When an underlayer lacks a capability that the contract requires, the design system supplies it on top of that underlayer (adapter/proxy), so every tier honours the same behaviour.

## Documents

| Document | Contents |
| --- | --- |
| [ARCHITECTURE.md](ARCHITECTURE.md) | v2 package layout, tier registration, renderer interfaces, gap filling, tier selection, dependency rules. |
| [CONTRACT.md](CONTRACT.md) | Canonical components by Atomic Design level, names, parameter APIs, required behaviour, states, semantics and sizes. Single source of truth for the API. |
| [CAPABILITY_MATRIX.md](CAPABILITY_MATRIX.md) | Per component and tier: native underlayer support, gap filled by the design system, or custom painted. |
| [MIGRATION.md](MIGRATION.md) | Old name to new name and API, deprecation strategy for v2.0 and removal in v3.0, `dart fix` plan, app guide. |
| [CONFORMANCE_TESTS.md](CONFORMANCE_TESTS.md) | Shared conformance suite run against every tier adapter, visual policy, release gate. |
| [WORK_BREAKDOWN.md](WORK_BREAKDOWN.md) | Phases, work packages for parallel implementers, dependencies, critical path, branch and review workflow. |
| [MCP_REVIEW.md](MCP_REVIEW.md) | Work package for rewriting the MCP server, skills and agent docs around the v2 contract, including migration guidance. |
| [INVENTORY.md](INVENTORY.md) | Reading guide for the generated public API inventory, with duplicates and re-exports. |
| [inventory/api-inventory.md](inventory/api-inventory.md) | Generated table of every public declaration and export. |
| [inventory/api-inventory.json](inventory/api-inventory.json) | Same inventory, machine readable, including constructors and members. |
| [adr/](adr/) | Architecture decision records, including ADR 0008 with the confirmed decisions. |

## Decisions already made by Leandro

1. One component contract, same names and same API, on top of hidden underlayers.
2. Apps never touch underlayers. No re-exports of `shadcn_ui`, `mix` or `remix`, and no tier-specific widgets or shells in the public API.
3. Switching the design system is a single configuration at app startup, with zero screen code changes.
4. Where an underlayer lacks a capability, the design system fills the gap on top so every tier honours the contract.
5. The contract defines behaviour: states (enabled/disabled, readOnly, loading, error, selected, focus/hover), sizes, keyboard, accessibility and semantics. Appearance belongs to each tier.
6. One shared conformance suite runs against every tier adapter and blocks release on failure.
7. Anything outside the contract is requested from the design system instead of imported from an underlayer.
8. Migration uses Dart data-driven fixes (`lib/fix_data.yaml`, `dart fix`).
9. v2.0 keeps deprecated aliases (typedefs or forwarding widgets with `@Deprecated` messages that point to the canonical name) plus migration notes. v3.0 removes them after all apps migrate.

## Decisions

Leandro confirmed these decisions. They are final for implementation.

1. Apps depend only on the facade package `ds`. The four tier packages `ds_starter`, `ds_shadcn`, `ds_mix` and `ds_material` keep their names and become adapter packages. See [ADR 0001](adr/0001-package-layout.md) and [ADR 0002](adr/0002-facade-package.md).
2. In v2, `DsSelect` defaults to `DsFieldStyle.outlined`, aligned with `DsTextField`. This is a visual default change and is recorded in [MIGRATION.md](MIGRATION.md).
3. Density is a generic `DsApp` option, `DsDensity`, honoured by every tier. It is not a Material-only option.
4. In v2.0, the tier packages re-export the deprecated aliases, so old imports keep compiling. They still do not export underlayers.
5. Adapters use the underlayer's native widget whenever it meets the contract. Custom painting is allowed only to fill gaps, and each such case is documented in [CAPABILITY_MATRIX.md](CAPABILITY_MATRIX.md).
6. The v2 MCP review stays in TypeScript. In v3, when deprecated aliases are removed and MCP instructions are cleaned up, the MCP servers are rewritten in Go ([leandromsales/bot-design-system#24](https://github.com/leandromsales/bot-design-system/issues/24)). See [MCP_REVIEW.md](MCP_REVIEW.md).

Tier renderers are registered by a `DsTier` object passed to `DsApp`, not by widget subclassing. See [ADR 0003](adr/0003-tier-registration.md).

## Groundwork on this branch

- `tool/api_inventory`: generator for the inventory. Run `dart run tool/api_inventory/bin/api_inventory.dart` from the repository root, or pass `--check` to fail when the committed inventory is stale.
- `packages/ds_contract`: skeleton only. It declares the tier identifiers, the renderer registry shape and marker types so the architecture can be read as code. It renders nothing and is not exported to apps.
- `.github/workflows/v2-design.yml`: checks that the inventory is up to date and that the skeleton analyzes. It does not gate `main`.
