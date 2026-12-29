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

## Side navigation: submenus, styles, resizing and hiding

- Use `DsAppShell` (preferred for portals and dashboards) or `DsSideNavPanel` for the side menu. Both provide drag resizing of the menu column, a style toggle, and hide/restore.
- Two styles: expanded (small icon, label on the right, inline submenus) and rail (large icon, label underneath). `DsSideNavStyleMode.auto` (default) picks the rail below `expandThreshold` (168 px) and expanded at or above it. The toggle button pins `expanded` or `rail`; dragging the divider returns to `auto`.
- The minimum drag width is the rail width (88 px). Hiding leaves a thin strip with a restore button.
- Submenus: `DsNavItem.children`. Selection is controlled by `selectedId`/`onSelected`; share the same id with `DsTabs` for two-way tab sync. Groups auto-expand when a descendant becomes selected.
- In the rail style, `railSubmenuBehavior` selects `DsRailSubmenuBehavior.flyout` (default, popover next to the item) or `DsRailSubmenuBehavior.expandInline` (widens the column and opens the submenu inline). Pass it through `DsAppShell`, `DsAdminShell`, `ShadcnAdminShellAdapter` or `DsMaterialAdminShell`.
- `DsAdminShell` shows `DsNavSection.options` as submenu children as well as header chips.
- Below 900 px `DsAppShell` uses a drawer with the expanded style and inline submenus.
- Full reference and copy-pasteable examples: "Side navigation: submenus, styles, resizing and hiding" in `AGENTS.md`.

## Settings templates, catalog buttons and leading button widgets

- Parameter settings belong in `DsSettingsTemplate`. Use it standalone for a full settings page.
- To show settings inside a page that already has a frame or tabs, such as the Parameters tab of a Setup page, keep the tabs in the `DsSectionTemplate` `toolbar` and put `DsSettingsTemplate(embedded: true, ...)` in its `child`. Embedded mode removes the settings title, outer padding, canvas background and outer scroll, keeps the section menu, content and optional save bar, and sizes to content. Below `wideBreakpoint` (default 820) the section menu becomes horizontal tabs.
- A standalone `DsSettingsTemplate` given an unbounded height falls back to a content-sized layout instead of throwing, but prefer `embedded: true` there.
- Use catalog buttons, not raw Material buttons: `DsButton` in tier code, `DsCatalogButton` inside `ds_foundation` templates. The settings save bar, onboarding actions, confirm dialog, filter clear and file browse already use them.
- For logo buttons (GitHub, Google), pass `leading: Widget?` to `DsButton`, `DsMixButton` or `DsCatalogButton`. It is sized like the icon and wins over `icon`.
- Full reference and copy-pasteable examples: "Settings templates, catalog buttons and leading button widgets" in `AGENTS.md`.

## Form field states: disabled, read-only and multiline

- `DsCatalogTextField` and `DsTextField` accept `enabled` (default `true`), `readOnly` (default `false`), `minLines` (default `null`) and `maxLines` (default `1`). Multiline fields use a multiline keyboard and the newline action.
- Use `enabled: false` for inherited or unavailable values, for example fields while "Use default" is selected: the field is muted and cannot be focused. Use `readOnly: true` for immutable IDs: normal look, not editable, still selectable and copyable.
- `DsSelect`, `DsSwitch`, `DsCheckbox`, `DsRadio`, `DsRadioGroup`, `DsSegmentedControl`, `DsQuantityStepper`, `DsDateTimePicker` and `DsFileDrop` also accept `enabled` (default `true`).
- Full reference and examples: "Form field states: disabled, read-only and multiline" in `AGENTS.md`.

## DsSelect outlined style

- `DsSelect.style` (`DsFieldStyle`, default `DsFieldStyle.labelAbove`) accepts `DsFieldStyle.outlined` to render the select like `DsTextField`: outlined, label in the top border, same height, so selects and text fields align in a grid.
- The outlined style supports `helper`, `errorText` and `enabled` like `DsTextField`. A disabled outlined select looks like a disabled `DsTextField`.
- Details: "DsSelect outlined style" in `AGENTS.md`.

## DsStepper label position

`DsStepper.labelPosition` (`DsStepLabelPosition`, default `DsStepLabelPosition.right`) places each step label relative to its circle.

| Value | Layout |
| --- | --- |
| `right` (default) | Label to the right of the circle. This is the previous layout, and a long label still ellipsizes. |
| `left` | Label to the left of the circle, mirroring `right`. |
| `bottom` | Label centred below the circle, wrapping onto up to two lines instead of ellipsizing. |
| `top` | Label centred above the circle, wrapping onto up to two lines instead of ellipsizing. |

With `top` or `bottom`, steps are evenly distributed and connectors are aligned to the circle centres. `DsStepper` has no subtitle or description. Use `bottom` when labels are long or the width is narrow, for example onboarding at 390 px.

```dart
DsStepper(
  steps: const ['Create your account', 'Configure the workspace settings', 'Review and finish onboarding'],
  currentIndex: 1,
  labelPosition: DsStepLabelPosition.bottom,
)
```

## Localizable labels

Built-in English strings can be replaced without changing the default text.

- `DsOnboardingTemplate.stepLabelBuilder` (`String Function(int current, int total)?`, default `null`). `current` is 1-based. When null, the label is `STEP X OF Y`, unchanged. Example: `(current, total) => 'Passo $current de $total'`.
- `DsOnboardingTemplate.backLabel` (`Back`), `skipLabel` (`Skip for now`) and `continueLabel` were already parameters. The continue button still defaults to `Continue`, or `Finish setup` on the last step.
- `DsOnboardingPage`: `skipLabel` (`Skip`), `backLabel` (`Back`), `nextLabel` (`Next`), `finishLabel` (`Finish`).
- `DsLoginPage`: `submitLabel` (`Sign in`), `forgotPasswordLabel` (`Forgot password`), `emailLabel` (`Email`), `passwordLabel` (`Password`), `showPasswordTooltip` (`Show password`), `hidePasswordTooltip` (`Hide password`).
- `DsFilterBar.clearLabel` (`Clear`). `searchHint` (`Search`) was already a parameter.
- `DsErrorState.retryLabel` (`Try again`).
- `DsDetailTemplate.detailsLabel` (`Details`) and `timelineLabel` (`Activity Timeline`).
- `DsCatalogTable.loadingLabel` (`Loading rows`). `emptyLabel` (`No rows`) was already a parameter.
- `DsFileDrop.label` (`Drop files here`) and `browseLabel` (`Browse files`), `DsSettingsTemplate.saveLabel` (`Save changes`) and `discardLabel` (`Discard`), and `DsLoadingState.label` (`Loading`) were already parameters.

Calendar names and the remaining tooltips are covered in the next section.

## Locale-aware calendar and tooltips

`DsDateTimePicker` takes month names, weekday names, the first day of the week, and the displayed date and time from a locale.

Resolution order:

1. The picker's own `locale` (`Locale?`, default `null`).
2. The nearest `DsLocaleScope.locale`.
3. `Localizations.maybeLocaleOf(context)`, which is the locale Flutter resolved for the app.
4. The platform locale.
5. `en_US`.

`DsLocaleScope` is an app-level default:

```dart
DsLocaleScope(
  locale: const Locale('pt', 'BR'),
  child: app,
)
```

A region such as `fr_FR` falls back to the language (`fr`) when `intl` has no regional symbols. `intl` date symbols are bundled, including on web and Wasm, and load synchronously. Apps do not call `initializeDateFormatting`.

The first day of the week follows `intl` `DateSymbols.FIRSTDAYOFWEEK` (0 = Monday, 6 = Sunday). `en_US`, `pt_BR` and `ja_JP` start on Sunday. `es_ES`, `fr_FR`, `de_DE` and `en_GB` start on Monday.

The month heading uses `DateFormat.yMMMM`, the selected date and range use `DateFormat.yMMMd`, and the time badge uses `DateFormat.jm` (12-hour or 24-hour per locale).

The app locale is the locale Flutter resolved. To let the system locale reach the calendar, list it in `MaterialApp.supportedLocales`. `flutter_localizations` is not required for calendar names. Without it, an unsupported locale can fall back to `en_US`; set `DsDateTimePicker.locale` or `DsLocaleScope` instead.

Summary prefixes stay English unless overridden:

- `selectedLabelBuilder`: `String Function(String formattedDate)?`, default `Selected: <date>`.
- `rangeStartLabelBuilder`: `String Function(String formattedDate)?`, default `From <date> (pick end)`.

Tooltips and accessibility names use `MaterialLocalizations` when that localization is in the tree. `MaterialApp` always installs English `DefaultMaterialLocalizations`. Translated strings need `flutter_localizations`:

```dart
MaterialApp(
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  supportedLocales: const [Locale('en', 'US'), Locale('pt', 'BR')],
)
```

Without those delegates, a `pt_BR` app still shows the English Material strings. The design system does not require `flutter_localizations`.

| Control | Default source | Override |
| --- | --- | --- |
| Previous / next month | `previousMonthTooltip` / `nextMonthTooltip` | `DsDateTimePicker.previousMonthTooltip`, `nextMonthTooltip` |
| Select time | `timePickerDialHelpText` | `DsDateTimePicker.selectTimeLabel` |
| Previous / next page | `previousPageTooltip` / `nextPageTooltip` | `DsPagination.previousPageTooltip`, `nextPageTooltip` |
| Dismiss alert | `modalBarrierDismissLabel` | `DsAlert.dismissTooltip` |
| Close drawer button | `closeButtonTooltip` | `showDsDrawer(closeTooltip: ...)` |
| Open menu | `showMenuTooltip` (`Show menu`; previously the fixed text `Open menu`) | `DsMenu.tooltip` |
| Open navigation | `openAppDrawerTooltip` (`Open navigation menu`; previously `Open navigation`) | `DsAppShell.openNavigationTooltip` |
| Show menu on the hidden side-nav strip | `showMenuTooltip` | `DsSideNavLabels.showMenuTooltip` |
| Previous / next slide | English `Previous slide` / `Next slide` | `DsCarousel.previousSlideTooltip`, `nextSlideTooltip` |
| Decrease / increase | English `Decrease` / `Increase` | `DsQuantityStepper.decreaseTooltip`, `increaseTooltip` |
| Close drawer barrier | English `Close drawer` | `showDsDrawer(barrierLabel: ...)` |
| Expand / collapse / hide menu, resize navigation | English | `DsSideNavLabels` and `DsAppShell.sideNavLabels` |
