---
name: apply-flutter-admin-shell
description: Scaffold the multiplatform Flutter admin and dashboard shell.
---

# Apply the Flutter admin shell

Use `ds_starter` unless the user chose another tier. The other tiers reuse or adapt the same shell.

## Required screens

1. Login: `DsLoginPage`.
2. Onboarding: `DsOnboardingPage` with `DsOnboardingStep` items.
3. Responsive shell: `DsAdminShell`.
   - Compact: bottom navigation.
   - Medium: navigation rail.
   - Expanded and large: side navigation.
4. Sections: `DsNavSection` with section-specific `DsSectionOption` items and `DsSectionAction` items.
5. Content: `DsDataTable`, `DsStatCard`, `DsCard`.
6. States: `DsEmptyState`, `DsLoadingState`, `DsErrorState`.

## Tier adapters

- `ds_shadcn`: wrap the app in `ShadcnBrandApp` and use `ShadcnAdminShellAdapter`.
- `ds_material`: wrap the app in `DsMaterialApp` and use `DsMaterialAdminShell`.
- `ds_mix`: wrap custom layouts in `DsMixScope` and compose `DsMixSurface` and `DsMixButton`. Keep the starter shell if the user still wants the restricted structure.

## Checklist

- Brand tokens are installed above the shell.
- Each section owns its sub-options.
- Empty, loading and error states are reachable.
- The layout is checked at compact, medium and expanded widths.

## Expanded catalog

Prefer the shared catalog exported by the chosen tier:

- Shell and pages: DsAppShell, DsHubTemplate, DsAuthTemplate, DsSectionTemplate.
- Theme: DsThemeToolbar with DsThemeMode and DsContrastMode.
- Feedback: showDsToast, DsEmptyState, DsLoadingState, DsErrorState.
- Data: DsCatalogTable, DsFilterBar, DsPagination, DsMetricCard.
