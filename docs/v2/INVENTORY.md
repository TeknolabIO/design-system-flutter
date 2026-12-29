# Inventory guide

The full generated inventory is [inventory/api-inventory.md](inventory/api-inventory.md), with JSON in [inventory/api-inventory.json](inventory/api-inventory.json).

Regenerate from the repository root:

```bash
cd tool/api_inventory && dart pub get && cd ../..
dart run tool/api_inventory/bin/api_inventory.dart
dart run tool/api_inventory/bin/api_inventory.dart --check
```

## Counts

| Declaring package | Public declarations |
| --- | --- |
| ds_tokens | 21 |
| ds_foundation | 108 |
| ds_starter | 19 |
| ds_shadcn | 3 |
| ds_mix | 4 |
| ds_material | 4 |
| Total | 159 |

Declarations include widgets, data classes, enums, functions and extensions.

## Re-exports

| Package | Exports |
| --- | --- |
| ds_tokens | its own sources |
| ds_foundation | ds_tokens and its own sources |
| ds_starter | ds_tokens, ds_foundation and its own sources |
| ds_shadcn | ds_tokens, **shadcn_ui**, ds_starter and its own bridge |
| ds_mix | ds_tokens, **mix**, **remix**, ds_foundation, ds_starter and its own sources |
| ds_material | ds_starter, ds_tokens and its own presets |

The shadcn_ui, mix and remix re-exports are the underlayer leaks that v2 removes.

## Duplicates and overlaps

| Concern | Names today | Canonical v2 |
| --- | --- | --- |
| Button | `DsButton`, `DsCatalogButton`, `DsMixButton` | `DsButton` |
| Text field | `DsTextField`, `DsCatalogTextField` | `DsTextField` |
| Card | `DsCard`, `DsSurfaceCard` | `DsCard` |
| Badge | `DsBadge`, `DsStatusChip` | `DsBadge` |
| Metric | `DsStatCard`, `DsMetricCard` | `DsMetricCard` |
| Table | `DsDataTable`, `DsCatalogTable` | `DsTable` |
| Admin shell | `DsAdminShell`, `ShadcnAdminShellAdapter`, `DsMaterialAdminShell` | `DsAdminShell` |
| App root | `DsStarterApp`, `ShadcnBrandApp`, `DsMaterialApp`, `DsMixScope` | `DsApp` |
| Login | `DsLoginPage`, `DsAuthTemplate` | both kept: page and template |
| Onboarding | `DsOnboardingPage`, `DsOnboardingTemplate` | both kept: page and template |

## Tier-specific public API

- ds_shadcn: `ShadcnBrandBridge`, `ShadcnBrandApp`, `ShadcnAdminShellAdapter`, plus every `shadcn_ui` export.
- ds_mix: `DsMixTokens`, `DsMixScope`, `DsMixSurface`, `DsMixButton`, plus every `mix` and `remix` export.
- ds_material: `DsMaterialPreset`, `DsMaterialThemes`, `DsMaterialApp`, `DsMaterialAdminShell`.

## How tiers differ visually today

`DsCatalogScope` sets `DsVisualLook`. `DsPaint` then changes radius, control radius, control height and elevation. Control heights today: shadcn 36, starter 40, mix 42, material 44. Most components are the same painters. v2 keeps appearance per tier but moves rendering behind adapters, which may use underlayer widgets.
