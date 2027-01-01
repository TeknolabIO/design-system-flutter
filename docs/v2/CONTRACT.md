# Component contract

Status: canonical API for v2.0. Decisions recorded here are final. This file is the single source of truth for names and parameters. Other v2 documents refer to it and do not redefine the API.

Conventions:

- Every parameter listed without `required` is optional and shows its default.
- `enabled` defaults to `true` on every interactive component. `enabled: false` means the control is visible, announced as disabled, and cannot be activated by pointer, keyboard or semantics actions.
- A null callback disables a control only when that callback is its activation path, matching Flutter conventions for buttons and value controls: `onPressed: null` on `DsButton`, `DsIconButton` and `DsFab`, and `onChanged: null` on `DsCheckbox`, `DsRadio`, `DsSwitch`, `DsSelect`, `DsRadioGroup`, `DsSegmentedControl` and `DsTabs`.
- A null callback does not disable a component when it only means "not interactive". This covers display chips (`DsChip` with no `onSelected` or `onDeleted`), disclosure rows without `onToggle`, read-only date pickers (`DsDateTimePicker` without a change callback, which still shows and allows reading the calendar), and controller-only text fields. A `DsTextField` is disabled only by `enabled: false`.
- Sizes use `DsSize { sm, md, lg }` unless a component documents its own size enum kept for compatibility.
- Callbacks are nullable. Widgets are controlled unless stated otherwise.
- Appearance parameters that only make sense for one underlayer are not part of the contract.

## Shared types

| Type | Values or fields |
| --- | --- |
| `DsSize` | `sm`, `md`, `lg` |
| `DsTone` | `neutral`, `primary`, `secondary`, `success`, `warning`, `danger`, `info` |
| `DsButtonVariant` | `primary`, `secondary`, `outline`, `ghost`, `destructive` |
| `DsFieldStyle` | `outlined` (label in the top border, default for text fields and selects that sit in forms), `labelAbove` |
| `DsFieldVariant` | `outline`, `filled`, `underline` |
| `DsTierId` | `starter`, `shadcn`, `mix`, `material` |
| `DsDensity` | `comfortable`, `standard`, `compact` |

Decision: in v2, both `DsTextField` and `DsSelect` default to `DsFieldStyle.outlined`, the outlined look with a floating label. `DsSelect` defaults to `labelAbove` in v1, so this is a visual default change. `labelAbove` remains available by passing `style: DsFieldStyle.labelAbove`.

## Common behaviour

| State | Required behaviour |
| --- | --- |
| Disabled | No pointer, keyboard or semantic activation. Announced as disabled. Visually distinct in every tier, including high contrast. |
| Read-only | Applies to text entry. Value is visible, selectable and focusable, not editable, and announced as read-only. |
| Loading | Applies to buttons. Shows progress, blocks activation, keeps the button size, announced as busy. |
| Error | Error text is shown, associated with the field in semantics, and the border uses the danger tone. |
| Selected | Announced as selected. Used by chips, tabs, navigation, segmented controls and table rows. |
| Focus | Keyboard focus is visible in every tier and contrast mode. |
| Hover | Pointer hover has a visible affordance where the platform has a pointer. |
| Keyboard | Enter and Space activate buttons, checkboxes, switches and radios. Arrow keys move within radio groups, tabs, segmented controls and menus. Escape closes overlays. |
| Semantics | Each control exposes role, label, value, enabled, selected/checked, and hint where relevant. Icon-only controls require a tooltip or semantic label. |
| Hit target | Interactive controls are at least 48x48 logical pixels in the hit area on touch platforms, even if the painted control is smaller. The 48x48 minimum enlarges the hit area without changing the layout size. |

## Atoms

### DsButton
Labeled action.
`DsButton({Key? key, required String label, VoidCallback? onPressed, DsButtonVariant variant = DsButtonVariant.primary, Widget? icon, Widget? leading, IconData? trailingIcon, bool loading = false, DsSize size = DsSize.md, bool expand = false, bool enabled = true, String? tooltip})`
States: disabled, loading, focus, hover. `icon` and `leading` are both accepted; `leading` wins if both are set, matching current catalog behaviour. Canonical replacement for `DsButton`, `DsCatalogButton` and `DsMixButton`.

### DsIconButton
`DsIconButton({Key? key, required IconData icon, VoidCallback? onPressed, String? tooltip, DsIconButtonVariant variant = DsIconButtonVariant.ghost, DsTone tone = DsTone.neutral, DsSize size = DsSize.md, bool enabled = true})`
`tooltip` is required for accessibility when the icon has no text; if absent, the contract uses a debug warning and the icon name is not a sufficient label.

### DsFab
`DsFab({Key? key, required IconData icon, String? label, VoidCallback? onPressed, String? tooltip, bool enabled = true})`

### DsTextField
`DsTextField({Key? key, required String label, TextEditingController? controller, String? hint, String? helper, String? errorText, bool obscureText = false, TextInputType? keyboardType, ValueChanged<String>? onSubmitted, ValueChanged<String>? onChanged, Widget? suffix, Widget? prefixIcon, Iterable<String>? autofillHints, bool enabled = true, bool readOnly = false, int? minLines, int? maxLines = 1, TextInputAction? textInputAction, DsFieldStyle style = DsFieldStyle.outlined, DsFieldVariant variant = DsFieldVariant.outline})`
States: disabled, readOnly, error, focus. Multiline when `maxLines` is null or greater than 1. Canonical replacement for `DsTextField` and `DsCatalogTextField`.

### DsCheckbox
`DsCheckbox({Key? key, required bool? value, ValueChanged<bool?>? onChanged, String? label, bool tristate = false, bool enabled = true})`

### DsRadio
`DsRadio<T>({Key? key, required T value, required T? groupValue, ValueChanged<T?>? onChanged, String? label, bool enabled = true})`

### DsSwitch
`DsSwitch({Key? key, required bool value, ValueChanged<bool>? onChanged, String? label, bool enabled = true})`

### DsLabel
`DsLabel({Key? key, required String text, bool requiredField = false, bool disabled = false})`

### DsChip
`DsChip({Key? key, required String label, DsChipKind kind = DsChipKind.status, DsTone tone = DsTone.neutral, bool selected = false, IconData? icon, ValueChanged<bool>? onSelected, VoidCallback? onDeleted, bool enabled = true})`

### DsBadge
`DsBadge({Key? key, required String label, DsTone tone = DsTone.neutral, IconData? icon})`
Canonical replacement for `DsBadge` and `DsStatusChip`. `DsBadgeTone` maps onto `DsTone`.

### DsAvatar
`DsAvatar({Key? key, String? initials, ImageProvider? image, DsAvatarSize size = DsAvatarSize.md, DsTone tone = DsTone.primary})`

### DsIconBadge
`DsIconBadge({Key? key, required IconData icon, DsTone tone = DsTone.primary, double size = 36})`

### DsSkeleton
`DsSkeleton({Key? key, double? width, double height = 16, int lines = 1, bool circle = false})`

### DsSpinner
`DsSpinner({Key? key, DsSpinnerSize size = DsSpinnerSize.md, DsTone tone = DsTone.primary, String? label})`

### DsProgressBar
`DsProgressBar({Key? key, double? value, DsTone tone = DsTone.primary, String? label})`
`value == null` means indeterminate.

### DsDivider
`DsDivider({Key? key, String? label, bool vertical = false, double height = 24})`

### DsTooltip
`DsTooltip({Key? key, required String message, required Widget child, bool preferBelow = false})`

### DsDisclosureChevron
`DsDisclosureChevron({Key? key, required bool expanded})`

## Molecules

### DsSelect
`DsSelect<T>({Key? key, required String label, required List<DsSelectItem<T>> items, T? value, ValueChanged<T?>? onChanged, String hint = 'Select', bool enabled = true, DsFieldStyle style = DsFieldStyle.outlined, String? helper, String? errorText})`
The default style is `DsFieldStyle.outlined`. Outlined style matches `DsTextField` height, padding, radius, colors and typography, including disabled.

### DsRadioGroup
`DsRadioGroup<T>({Key? key, required List<DsRadioOption<T>> options, required T? groupValue, ValueChanged<T?>? onChanged, String? label, bool enabled = true})`

### DsSegmentedControl
`DsSegmentedControl<T>({Key? key, required List<DsSegment<T>> segments, required T value, ValueChanged<T>? onChanged, DsSegmentedStyle style = DsSegmentedStyle.pill, bool enabled = true})`

### DsQuantityStepper
`DsQuantityStepper({Key? key, required int value, ValueChanged<int>? onChanged, int min = 0, int max = 99, int step = 1, bool enabled = true})`

### DsTabs
`DsTabs({Key? key, required List<DsTabItem> tabs, required String selectedId, ValueChanged<String>? onSelected, DsTabsStyle style = DsTabsStyle.underline, bool enabled = true})`

### DsFilterBar
`DsFilterBar({Key? key, String searchHint = 'Search', ValueChanged<String>? onSearchChanged, List<DsChip> filters = const [], Set<String> selectedFilters = const {}, ValueChanged<String>? onFilterToggled, VoidCallback? onClear, List<Widget> actions = const []})`

### DsPagination
`DsPagination({Key? key, required int page, required int pageCount, int? totalCount, ValueChanged<int>? onPageChanged, bool enabled = true})`

### DsStepper
`DsStepper({Key? key, required List<String> steps, required int currentIndex, DsStepLabelPosition labelPosition = DsStepLabelPosition.right})`

`DsStepLabelPosition` is `top`, `bottom`, `left`, `right`. The default `right` keeps the label beside the circle, which is the v1 layout. `left` mirrors `right`. `top` and `bottom` centre the label above or below the circle, wrap it onto up to two lines instead of ellipsizing, distribute steps evenly, and align connectors to the circle centres. `DsStepper` has no subtitle.

Added in v1 commit `c2ebf17`.

### Locale policy

Calendar month names, weekday names, the first day of the week, and displayed dates and times follow a locale. The resolution order is the widget `locale`, then `DsLocaleScope`, then `Localizations.maybeLocaleOf(context)`, then the platform locale, then `en_US`. Names and formats come from `package:intl` date symbols, which are bundled and load synchronously, including on web and Wasm.

`DsLocaleScope({Key? key, required Locale locale, required Widget child})` is an `InheritedWidget` that sets the app-level locale for design-system dates and calendars. `DsLocaleScope.maybeOf(context)` returns the nearest scope locale, or null. A widget's own `locale` wins over the scope, and the scope wins over the app locale.

The first day of the week follows `DateSymbols.FIRSTDAYOFWEEK`. In `intl` 0.20.3, `en_US`, `pt_BR` and `ja_JP` start on Sunday; `es_ES`, `fr_FR`, `de_DE` and `en_GB` start on Monday.

Tooltips and accessibility names use `MaterialLocalizations` when the app provides it, and otherwise keep the English default. Apps are not required to add `flutter_localizations`. Translated Material strings appear only when the app installs those delegates and lists the locale in `supportedLocales`.

Each of these strings also has an override parameter. Summary prefixes `Selected:` and `From … (pick end)` stay English unless `selectedLabelBuilder` or `rangeStartLabelBuilder` is set. `Close drawer`, `Previous slide`, `Next slide`, `Decrease`, `Increase`, and the expand, collapse, hide and resize side-navigation labels have no Material equivalent and stay English unless overridden.

Added in v1 commit `bbca4ed`.


### DsAccordion
`DsAccordion({Key? key, required List<DsAccordionItem> items, int? initiallyExpanded = 0})`

### DsDisclosureRow
`DsDisclosureRow({Key? key, required String title, required bool expanded, String? subtitle, Widget? leading, VoidCallback? onToggle})`

### DsCard
`DsCard({Key? key, required Widget child, EdgeInsetsGeometry? padding, VoidCallback? onTap})`
Canonical replacement for `DsCard` and `DsSurfaceCard`.

### DsMetricCard
`DsMetricCard({Key? key, required String label, required String value, String? delta, DsTone tone = DsTone.primary, DsMetricLayout layout = DsMetricLayout.expanded, IconData? icon})`
Canonical replacement for `DsMetricCard` and `DsStatCard`.

### DsModuleCard
`DsModuleCard({Key? key, required String title, String? subtitle, IconData icon = Icons.widgets_outlined, String? status, DsTone statusTone = DsTone.neutral, String? actionLabel, VoidCallback? onAction})`

### DsAlert
`DsAlert({Key? key, required String title, String? description, DsTone tone = DsTone.info, IconData? icon, Widget? action, VoidCallback? onDismiss, String? dismissTooltip})`

`dismissTooltip` defaults to `null`. When it is null, the dismiss tooltip is `MaterialLocalizations.modalBarrierDismissLabel` if that localization is available, otherwise `Dismiss`.

### DsBreadcrumbs
`DsBreadcrumbs({Key? key, required List<DsBreadcrumbItem> items})`

### DsMenu
`DsMenu({Key? key, required List<DsMenuItem> items, IconData icon = Icons.more_horiz, String? tooltip, bool enabled = true})`

`tooltip` defaults to `null`. When it is null, the tooltip is `MaterialLocalizations.showMenuTooltip` if that localization is available, otherwise `Open menu`.

### DsToast
Shown with `showDsToast(BuildContext context, {required String message, DsTone tone = DsTone.neutral, String? actionLabel, VoidCallback? onAction})`.

### DsModal
`showDsModal(BuildContext context, {required Widget child, String? title, DsModalPlacement placement = DsModalPlacement.dialog})` and `showDsConfirmDialog(...)`.

### DsTable
`DsTable({Key? key, required List<DsTableColumn> columns, required List<List<Widget>> rows, int? sortColumnIndex, bool sortAscending = true, void Function(int column, bool ascending)? onSort, DsTableStatus status = DsTableStatus.ready, String emptyLabel = 'No rows', int? page, int? pageCount, int? totalCount, ValueChanged<int>? onPageChanged, String loadingLabel = 'Loading rows'})`
Canonical replacement for `DsCatalogTable` and `DsDataTable`.

### DsDateTimePicker
`DsDateTimePicker({Key? key, DsDateTimeMode mode = DsDateTimeMode.date, DateTime? initialDate, DsDateTimeRange? initialRange, TimeOfDay? initialTime, ValueChanged<DateTime>? onDateChanged, ValueChanged<DsDateTimeRange>? onRangeChanged, ValueChanged<TimeOfDay>? onTimeChanged, bool enabled = true, Locale? locale, String? previousMonthTooltip, String? nextMonthTooltip, String? selectTimeLabel, String Function(String formattedDate)? selectedLabelBuilder, String Function(String formattedDate)? rangeStartLabelBuilder})`

`locale` defaults to `null` and overrides the locale used for month names, weekday names, the first day of the week, and the displayed date and time. See "Locale policy". `previousMonthTooltip`, `nextMonthTooltip` and `selectTimeLabel` default to `null`; when null they use `MaterialLocalizations.previousMonthTooltip`, `nextMonthTooltip` and `timePickerDialHelpText` if available, otherwise `Previous month`, `Next month` and `Select Time`. `selectedLabelBuilder` and `rangeStartLabelBuilder` default to `null`, which keeps `Selected: <date>` and `From <date> (pick end)`.

### DsFileDrop
`DsFileDrop({Key? key, List<DsFileItem> files = const [], VoidCallback? onBrowse, ValueChanged<List<DsFileItem>>? onFilesChanged, String label = 'Drop files here', String browseLabel = 'Browse files', bool enabled = true})`

### DsThemeToolbar
`DsThemeToolbar({Key? key, required DsThemeMode themeMode, required DsContrastMode contrastMode, ValueChanged<DsThemeMode>? onThemeModeChanged, ValueChanged<DsContrastMode>? onContrastModeChanged})`

### DsChartLegend
`DsChartLegend({Key? key, required List<DsChartLegendItem> items})`

## Organisms

### Charts
- `DsLineChart({Key? key, required List<DsLinePoint> points, double height = 220, DsTone tone = DsTone.primary, List<String>? xLabels, String valuePrefix = '', String valueSuffix = '', bool showDots = true, bool showArea = true})`
- `DsBarChart({Key? key, required List<DsBarDatum> data, DsBarOrientation orientation = DsBarOrientation.vertical, double height = 220, DsTone tone = DsTone.primary, String valueSuffix = '', bool showValues = true})`
- `DsDonutChart({Key? key, required List<DsDonutSlice> slices, double size = 176, double strokeWidth = 22, String? centerLabel, String? centerSubtitle})`

### Navigation
- `DsTopBar` keeps its current parameters.
- `DsSideNav` keeps its current parameters, including submenu expansion and rail behaviour.
- `DsSideNavPanel` keeps its current parameters, including resizing, hiding and style mode.
- `DsFooter` keeps its current parameters.
- `showDsDrawer` and `showDsCommandPalette` keep their current signatures.

### Feedback states
- `DsEmptyState({Key? key, required String title, String? message, String? actionLabel, VoidCallback? onAction, IconData icon = Icons.inbox_outlined})`
- `DsLoadingState({Key? key, String label = 'Loading'})`
- `DsErrorState({Key? key, required String title, String? message, VoidCallback? onRetry})`

### DsTimeline
`DsTimeline({Key? key, required List<DsTimelineItem> items})`

### DsCarousel
`DsCarousel({Key? key, required List<Widget> children, double height = 240, bool showControls = true, bool showCounter = true})`

## Templates and app root

### DsApp
`DsApp({Key? key, required DsTier tier, required BrandConfig brand, required Widget home, DsThemeMode themeMode = DsThemeMode.system, DsContrastMode contrastMode = DsContrastMode.normal, DsDensity density = DsDensity.comfortable, String? title})`

`density` is honoured by every tier, not only Material.
Canonical replacement for `DsStarterApp`, `ShadcnBrandApp`, `DsMaterialApp` and the app-level use of `DsMixScope`.

### DsAppShell
General shell: top bar, optional side navigation, body, optional footer. Keeps current parameters.

### DsAdminShell
Admin shell with sections, section options and section actions. Keeps current parameters, including side navigation controls.
Canonical replacement for `ShadcnAdminShellAdapter` and `DsMaterialAdminShell`, which already forward to `DsAdminShell`.
`DsAppShell` and `DsAdminShell` stay separate because their navigation models differ (flat nav items versus sections with options).

### Page templates
- `DsHubTemplate`
- `DsSectionTemplate`
- `DsAuthTemplate`
- `DsLoginPage`, composed from `DsAuthTemplate` and contract fields
- `DsOnboardingTemplate`
- `DsOnboardingPage`, composed from `DsOnboardingTemplate`
- `DsSettingsTemplate`, including `embedded`
- `DsDetailTemplate`

Templates keep their current parameters. They are built from contract components, so they change appearance with the tier without tier-specific template classes.

## Not in the contract

These stay internal or become unsupported for apps:

- `DsPaint`, `DsCatalogScope`, `DsCatalogCanvas`, `DsVisualLook`: internal tier plumbing. `DsCatalogScope` remains only as a deprecated bridge during v2 if existing apps set the look manually.
- `DsCatalogGap`: diagnostic placeholder, internal.
- `dsOutlinedFieldDecoration`: internal shared decoration.
- `wrapOsDropRegion`: internal.
- `ShadcnBrandBridge`, `DsMixTokens`, `DsMixScope`, `DsMixSurface`, `DsMaterialThemes`, `DsMaterialPreset`: tier internals. Density is public only as the generic `DsApp.density` option (`DsDensity`), honoured by every tier.
- Underlayer widgets.

## Count

Canonical public components and app roots: 66. Atoms 18, molecules 23, organisms 14 (three charts, six navigation entries including drawer and command palette, three feedback states, timeline and carousel), templates and app root 11.

Supporting public types (items, options, enums, tokens) are not counted as components.

## Localizable strings

Built-in user-visible English strings are parameters with the current English text as the default, so an app can localize them without changing the default appearance.

- `DsOnboardingTemplate.stepLabelBuilder` (`String Function(int current, int total)?`, default `null`). `current` is 1-based. A null builder produces `STEP X OF Y`.
- `DsOnboardingTemplate` already exposes `backLabel` (`Back`), `skipLabel` (`Skip for now`) and `continueLabel` (default `Continue`, or `Finish setup` on the last step).
- `DsOnboardingPage`: `skipLabel` (`Skip`), `backLabel` (`Back`), `nextLabel` (`Next`), `finishLabel` (`Finish`).
- `DsLoginPage`: `submitLabel` (`Sign in`), `forgotPasswordLabel` (`Forgot password`), `emailLabel` (`Email`), `passwordLabel` (`Password`), `showPasswordTooltip` (`Show password`), `hidePasswordTooltip` (`Hide password`).
- `DsFilterBar.clearLabel` (`Clear`).
- `DsErrorState.retryLabel` (`Try again`).
- `DsDetailTemplate.detailsLabel` (`Details`) and `timelineLabel` (`Activity Timeline`).
- `DsCatalogTable.loadingLabel` (`Loading rows`).

Policy for v2: every new user-visible string in the contract is a parameter with the English default. Strings that are still hardcoded, such as carousel, pagination and calendar semantics, should become parameters when those components are moved into the contract.

Added in v1 commit `c2ebf17`.
