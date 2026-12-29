# ds_tokens

Shared brand tokens for every Flutter tier in this repository.

## What it provides

- BrandConfig: brand name, primary and secondary colors, neutral scale, semantic colors, typography, spacing, radii and breakpoints.
- BrandConfig.basic: the restricted entry point. A consuming project sets the brand name, primary color and secondary color, and optionally a font family.
- BrandTheme.light and BrandTheme.dark: Material 3 ThemeData builders that install a DsTokens ThemeExtension.
- context.brand and context.dsTokens: read tokens from the widget tree.

## Dependency

Use a path dependency on packages/ds_tokens from the chosen tier or from a consuming app that vendors this repository.

## Theme and contrast

- DsThemeMode: light, dark and system.
- DsContrastMode: normal and high.
- DsTone: semantic tones shared by chips, badges, metrics and charts.
- DsOpacity: disabled, muted, hover, pressed, overlay and soft steps.
- BrandConfig.resolveColors: resolves colors for a brightness and contrast combination.


## Form field states: disabled, read-only and multiline

Every tier exports these widgets: ds_foundation widgets through ds_starter, ds_shadcn, ds_mix and ds_material; DsTextField is defined in ds_starter and re-exported by ds_shadcn, ds_mix and ds_material.

### Parameters

| Widget | Parameter | Type | Default | Behavior |
| --- | --- | --- | --- | --- |
| DsCatalogTextField | enabled | bool | true | false: muted fill, border and text, muted label, not focusable, ignores input. |
| DsCatalogTextField | readOnly | bool | false | Keeps the normal look and focus, blocks edits; the text stays selectable and copyable. Use for immutable IDs. |
| DsCatalogTextField | minLines | int? | null | Minimum visible lines. |
| DsCatalogTextField | maxLines | int? | 1 | 1 keeps the single-line field. Above 1, or null for unlimited growth, makes it multiline with a multiline keyboard and the newline input action. |
| DsCatalogTextField | keyboardType, textInputAction, onSubmitted | optional | null | Override the automatic multiline keyboard and action. |
| DsTextField | enabled | bool | true | false: muted label, text and fill, not focusable, ignores input. |
| DsTextField | readOnly | bool | false | Same as DsCatalogTextField. |
| DsTextField | minLines | int? | null | Same as DsCatalogTextField. |
| DsTextField | maxLines | int? | 1 | Same as DsCatalogTextField. |
| DsTextField | textInputAction, onChanged | optional | null | Input action override and change callback. |
| DsSelect | enabled | bool | true | false: muted, cannot be opened, even if onChanged is set. |
| DsSwitch, DsCheckbox, DsRadio, DsRadioGroup | enabled | bool | true | false: the control is disabled and its label muted. |
| DsSegmentedControl | enabled | bool | true | false: muted and ignores taps. |
| DsQuantityStepper | enabled | bool | true | false: both buttons disabled and the value muted. |
| DsDateTimePicker | enabled | bool | true | false: muted and ignores day, month and time changes. |
| DsFileDrop | enabled | bool | true | false: muted and ignores browsing and drops. |

Disabled and read-only are different: use enabled: false when the value is inherited or unavailable (for example while "Use default" is selected), and readOnly: true when the value is fixed but should look normal and remain copyable. Passing onChanged: null still disables selects, toggles and steppers as before.

There is no DsSlider, DsDropdown or DsCatalogSelect in the catalog; use DsSelect for dropdowns.

### Example: multiline prompt and read-only ID

```dart
DsCatalogTextField(
  label: 'Balancer prompt',
  controller: promptController,
  minLines: 3,
  maxLines: 8,
);

DsCatalogTextField(
  label: 'Node Group ID',
  controller: TextEditingController(text: nodeGroupId),
  readOnly: true,
);
```

### Example: "Use default" disables inherited fields

```dart
final customized = mode == 'custom';

DsRadioGroup<String>(
  groupValue: mode,
  onChanged: (value) => setState(() => mode = value ?? mode),
  options: const [
    DsRadioOption(value: 'default', label: 'Use default'),
    DsRadioOption(value: 'custom', label: 'Customized'),
  ],
);
DsTextField(
  label: 'VFS cache max size',
  controller: customized ? customCache : defaultCache,
  enabled: customized,
);
DsSelect<String>(
  label: 'VFS cache mode',
  value: customized ? customMode : defaultMode,
  enabled: customized,
  onChanged: (value) => setState(() => customMode = value),
  items: const [
    DsSelectItem(value: 'writes', label: 'writes'),
    DsSelectItem(value: 'full', label: 'full'),
  ],
);
DsSwitch(
  value: customized ? customWriteBack : defaultWriteBack,
  label: 'VFS write back',
  enabled: customized,
  onChanged: (value) => setState(() => customWriteBack = value),
);
```

## DsSelect outlined style

DsSelect has a `style` parameter of type `DsFieldStyle`:

| Value | Meaning |
| --- | --- |
| `DsFieldStyle.labelAbove` (default) | Current look: label above the control. |
| `DsFieldStyle.outlined` | Outlined control with the label sitting in the top border, styled exactly like `DsTextField` (same decoration, height, padding, radius, colors and typography), so a select and text fields align horizontally in a grid. |

The outlined style uses `dsOutlinedFieldDecoration`, the decoration shared with `DsTextField` in ds_foundation, so the two controls cannot drift apart. `DsTextField` is defined in ds_starter and re-exported by ds_shadcn, ds_mix and ds_material; `DsSelect` and `DsFieldStyle` are in ds_foundation and exported by every tier.

Outlined `DsSelect` also accepts `helper` (`String?`, default `null`) and `errorText` (`String?`, default `null`), matching `DsTextField`. `enabled` (`bool`, default `true`) works in both styles; in the outlined style a disabled select looks exactly like a disabled `DsTextField`. `helper` and `errorText` are ignored by `DsFieldStyle.labelAbove`.

```dart
Row(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Expanded(child: DsTextField(label: 'VFS cache max size', controller: cache, enabled: customized)),
    const SizedBox(width: 16),
    Expanded(
      child: DsSelect<String>(
        label: 'VFS cache mode',
        style: DsFieldStyle.outlined,
        value: mode,
        enabled: customized,
        onChanged: (value) => setState(() => mode = value),
        items: const [
          DsSelectItem(value: 'writes', label: 'writes'),
          DsSelectItem(value: 'full', label: 'full'),
        ],
      ),
    ),
    const SizedBox(width: 16),
    Expanded(child: DsTextField(label: 'VFS cache max age', controller: age, enabled: customized)),
  ],
);
```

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
