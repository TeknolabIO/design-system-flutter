# Migration

Status: plan for v2.0 and v3.0. Not implemented.

## Strategy

- v2.0 introduces the canonical contract and keeps deprecated aliases for every old public name that changes. An alias is a typedef when the API is identical, or a forwarding widget when parameters must be mapped.
- Every alias carries `@Deprecated` with the canonical name and "Removed in v3.0."
- Apps migrate with `dart fix` using data-driven fixes in `lib/fix_data.yaml` of the package that declares the alias, plus a written guide for changes that data-driven fixes cannot express.
- v3.0 removes aliases after consuming apps have migrated, including the compatibility re-exports from the tier packages. The MCP servers are rewritten in Go in v3 ([leandromsales/bot-design-system#24](https://github.com/leandromsales/bot-design-system/issues/24)).

## Old name to canonical name

| Old name | Old package | Canonical v2 | Change |
| --- | --- | --- | --- |
| `DsCatalogButton` | ds_foundation | `DsButton` | Rename. `DsCatalogButtonVariant` becomes `DsButtonVariant`. `DsCatalogButtonSize` becomes `DsSize` (`sm`, `md`; `lg` is new). |
| `DsButton` | ds_starter | `DsButton` | Same name. Gains `trailingIcon`, `size`, `expand`, `enabled`, `tooltip`. |
| `DsMixButton` | ds_mix | `DsButton` | Rename. The `style` override is removed from the public API; custom styling is requested from the design system. |
| `DsCatalogTextField` | ds_foundation | `DsTextField` | Rename. Adds `suffix` and `autofillHints` from starter `DsTextField`. Keeps `variant` and `prefixIcon`. |
| `DsTextField` | ds_starter | `DsTextField` | Same name. Gains `prefixIcon`, `variant`, `style`. |
| `DsSurfaceCard` | ds_foundation | `DsCard` | Rename. |
| `DsCard` | ds_starter | `DsCard` | Same name. |
| `DsStatusChip` | ds_foundation | `DsBadge` | Rename. Tone type becomes `DsTone`. |
| `DsBadge` | ds_starter | `DsBadge` | Same name. `DsBadgeTone` maps to `DsTone`. |
| `DsStatCard` | ds_starter | `DsMetricCard` | Rename. |
| `DsDataTable` | ds_starter | `DsTable` | Rename. Gains sorting, status and pagination parameters. |
| `DsCatalogTable` | ds_foundation | `DsTable` | Rename. |
| `ShadcnAdminShellAdapter` | ds_shadcn | `DsAdminShell` | Rename. Same section parameters. |
| `DsMaterialAdminShell` | ds_material | `DsAdminShell` | Rename. |
| `DsAdminShell` | ds_starter | `DsAdminShell` | Unchanged. |
| `DsStarterApp` | ds_starter | `DsApp` | Replace with `DsApp(tier: dsStarterTier(), ...)`. `ThemeMode` maps to `DsThemeMode`. |
| `ShadcnBrandApp` | ds_shadcn | `DsApp` | Replace with `DsApp(tier: dsShadcnTier(), ...)`. `brightness` maps to `themeMode`. |
| `DsMaterialApp` | ds_material | `DsApp` | Replace with `DsApp(tier: dsMaterialTier(), ...)`. `DsMaterialPreset.comfortable` and `compact` map to `DsApp.density`. `DsMaterialPreset.highContrast` maps to `contrastMode: DsContrastMode.high`. |
| `DsMixScope` | ds_mix | `DsApp` or internal | App-root use moves to `DsApp(tier: dsMixTier())`. |
| `ShadcnBrandBridge` | ds_shadcn | internal | Not public in v2. |
| `DsMixTokens`, `DsMixSurface` | ds_mix | internal | Not public in v2. |
| `DsLoginPage` | ds_starter | `DsLoginPage` | Unchanged name. |
| `DsAuthTemplate` | ds_foundation | `DsAuthTemplate` | Unchanged name. |
| `DsOnboardingPage` | ds_starter | `DsOnboardingPage` | Unchanged name. |
| Underlayer imports (`ShadButton`, `Mix`, `RemixButton`, ...) | re-exported | none | Remove. Use the contract component. If none fits, request it from the design system. |

Imports change from a tier package to `package:ds/ds.dart`. In v2.0 the tier packages re-export the facade and the deprecated aliases, so old imports keep compiling. They do not export underlayers.

## Visual default change: DsSelect

In v1, `DsSelect.style` defaults to `DsFieldStyle.labelAbove`. In v2, it defaults to `DsFieldStyle.outlined`, aligned with `DsTextField`. A v1 call that does not pass `style` therefore changes appearance. To keep the old look, pass `style: DsFieldStyle.labelAbove`. `dart fix` does not add that argument automatically; the migration guide lists it as a manual check.


## Deprecation messages

Examples:

```dart
@Deprecated('Use DsButton instead. Removed in v3.0.')
typedef DsCatalogButton = DsButton;
```

When a typedef cannot preserve a renamed parameter or enum, use a forwarding widget with the old constructor and map to the canonical widget.

## dart fix plan

1. Declare aliases in the v2 libraries that apps import, so analyzer diagnostics point at the alias.
2. Add `lib/fix_data.yaml` entries for renames that data-driven fixes support: class renames, typedef renames, and import URI changes where the fix format allows.
3. Verify each fix on a fixture app that uses the old names, including renamed imports.
4. Document manual steps for cases fixes cannot express: replacing a tier app root with `DsApp`, removing underlayer widgets, and replacing `DsMixButton.style`.
5. Publish the fix list through the MCP migration tool.

Import migration: apps currently import `package:ds_shadcn/ds_shadcn.dart` and similar. Decision: v2.0 tier packages re-export the facade and the deprecated aliases, so existing imports keep compiling, and they still do not export underlayers. Apps then move imports to `package:ds/ds.dart`. New code depends only on `ds`.

## App developer guide

1. Add a dependency on `ds` and keep `ds_tokens`.
2. Replace the tier app root with `DsApp` and pass the tier factory once.
3. Replace tier package imports with `package:ds/ds.dart`.
4. Run `dart fix --apply`.
5. Fix remaining deprecation warnings using the table above.
6. Remove any underlayer widget usage.
7. Run the app in each tier by changing only the tier factory, and check screens.

## MyHarness

MyHarness is expected to migrate first. Its screens should only use contract components, including settings forms that place an outlined `DsSelect` beside `DsTextField`, and disabled inherited fields. No MyHarness-specific API is added to the contract for that migration.

## Additions that do not rename APIs

- `DsStepper.labelPosition` defaults to `DsStepLabelPosition.right`, the previous layout. No migration is required.
- `DsOnboardingTemplate.stepLabelBuilder` defaults to the previous `STEP X OF Y` text. Other new label parameters keep their previous English defaults. No migration is required.
