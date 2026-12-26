# ds_foundation

Shared Atomic Design catalog for every TeknolabIO Flutter tier.

DsCatalogScope installs the tier look and DsContrastMode. Components read DsPaint so the same widgets render with starter, shadcn, mix or material geometry.

The four tier packages re-export this catalog.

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
