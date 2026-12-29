# Capability matrix

Status: design input. Based on the current source at `6530693` and on the installed underlayers: `shadcn_ui` 0.61.2, Flutter Material 3 from the Flutter SDK in use, Mix 2.5.0 and Remix 0.2.0.

## Legend

| Code | Meaning |
| --- | --- |
| N | Native: the underlayer widget provides the capability the contract needs. |
| G | Gap filled by the design system on top of an underlayer widget (wrapper, chrome, guarded callbacks, semantics). |
| C | Custom painted by the design system and themed with tier tokens. Allowed only to fill a gap: no suitable underlayer widget, or the underlayer widget cannot meet the contract. |
| P | Partial: native for some states, gap-filled for others. |

Today, most catalog components are custom painted in every tier and only read `DsPaint`. The "current" column records that. The tier columns record the v2 target.

Decision: adapters use the underlayer's native widget whenever it meets the contract. Custom painting is allowed only to fill gaps, and each custom-painted case is documented below.

The starter tier has no external underlayer. Its own painting is the starter implementation, so `C` in the starter column means "painted by the starter adapter", not a gap.

## Underlayer facts used

- `shadcn_ui` components include button, icon button, input, textarea, checkbox, switch, radio, select, tabs, accordion, avatar, badge, alert, breadcrumb, card, calendar, date picker, time picker, dialog, sheet, popover, tooltip, progress, separator, table, toast/sonner, toggle, toggle group, slider, form fields, and `ShadDisabled`.
- `ShadButton` has `enabled` and no `loading` parameter. `ShadInput` has `enabled` and `readOnly`. `ShadCheckbox`, `ShadSwitch`, `ShadRadio` and `ShadSelect` have `enabled`.
- `ShadInput` shows a placeholder. Label, description and error text are provided by form fields such as `ShadInputFormField` and `ShadSelectFormField`, not by the bare input.
- Remix 0.2.0 components: accordion, avatar, badge, button, callout, card, checkbox, dialog, divider, icon button, menu, progress, radio, select, slider, spinner, switch, tabs, text field, toggle, tooltip.
- `RemixButton` has `enabled`, `loading`, `semanticLabel`. `RemixTextField` has `enabled`, `readOnly`, `label`, `helperText`. `RemixSelect`, `RemixCheckbox`, `RemixSwitch` and `RemixToggle` have `enabled`.
- Remix has no table, pagination, side navigation, file drop, charts, stepper or date picker.
- Material 3 has buttons, `TextField`, `Checkbox`, `Switch`, `Radio`, `DropdownMenu` (enabled, label, helper, error), `SegmentedButton`, `TabBar`, `NavigationRail`, `NavigationDrawer`, `NavigationBar`, `DataTable`, `DatePicker`, `TimePicker`, `Dialog`, `SnackBar`, `Tooltip`, `Chip`, `Badge`, `Card`, `LinearProgressIndicator`, `CircularProgressIndicator`, `Stepper`, `ExpansionTile`. Material has no file drop and no command palette.
- Material density presets exist today as `DsMaterialPreset`. In v2, density is the generic `DsApp.density` option, honoured by every tier.

## Matrix

| Component | Current (all tiers) | starter | shadcn | mix | material | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| DsButton | C | C | P | N | N | shadcn: native enabled, loading filled by DS overlay. mix: RemixButton has loading. |
| DsIconButton | C | C | N | N | N | Tooltip/semantic label enforced by contract. |
| DsFab | C | C | C | C | N | shadcn and remix have no FAB, so the design system paints it. |
| DsTextField | C | C | P | P | N | shadcn: label/helper/error chrome from DS or form field. mix: RemixTextField has label and helper; error text filled by DS. readOnly native in shadcn, remix and Material. |
| DsCheckbox | C | C | N | N | N | Tristate: Material native; shadcn and remix need DS check. |
| DsRadio | C | C | N | N | N | |
| DsSwitch | C | C | N | N | N | |
| DsLabel | C | C | C | C | C | Text atom, shared. |
| DsChip | C | C | P | G | N | shadcn badge/toggle covers part; filter chip behaviour filled by DS. |
| DsBadge | C | C | N | N | N | |
| DsAvatar | C | C | N | N | N | |
| DsIconBadge | C | C | C | C | C | |
| DsSkeleton | C | C | C | C | C | No underlayer skeleton required. |
| DsSpinner | C | C | G | N | N | |
| DsProgressBar | C | C | N | N | N | |
| DsDivider | C | C | N | N | N | |
| DsTooltip | C | C | N | N | N | |
| DsSelect | C | C | P | P | N | Outlined floating label and helper/error alignment are DS chrome where the underlayer select does not match DsTextField. |
| DsRadioGroup | C | C | N | N | N | |
| DsSegmentedControl | C | C | P | G | N | shadcn toggle group is close; mix composes toggles. |
| DsQuantityStepper | C | C | C | C | C | |
| DsTabs | C | C | N | N | N | |
| DsFilterBar | C | C | C | C | C | Composition of contract fields. |
| DsPagination | C | C | C | C | C | |
| DsStepper | C | C | C | C | N | Material Stepper exists but is a different flow widget; keep DS painting unless it matches. |
| DsAccordion | C | C | N | N | P | Material ExpansionTile is partial. |
| DsCard | C | C | N | N | N | |
| DsMetricCard | C | C | C | C | C | |
| DsAlert | C | C | N | N | C | Remix callout can stand in for alert. |
| DsBreadcrumbs | C | C | N | C | C | |
| DsMenu | C | C | N | N | N | |
| DsToast | C | C | N | C | N | |
| DsModal | C | C | N | N | N | |
| DsTable | C | C | P | C | N | shadcn table has limited sorting/pagination; DS keeps sorting, loading, empty and pagination behaviour. |
| DsDateTimePicker | C | C | N | C | N | |
| DsFileDrop | C | C | C | C | C | Web drop handling stays in DS. |
| DsLineChart / DsBarChart / DsDonutChart | C | C | C | C | C | |
| DsSideNav / DsSideNavPanel / DsAdminShell / DsAppShell | C | C | C | C | C | Navigation structure is ours: submenus, rail, resize, hide. Material navigation widgets do not cover it. |
| DsSettingsTemplate and other templates | C | C | C | C | C | Built from contract components. |
| DsEmptyState / DsLoadingState / DsErrorState | C | C | C | C | C | |
| DsApp | tier roots | C | G | G | N | shadcn root must host ShadApp internally without exporting it. mix root installs MixScope internally. |

## Main gaps per tier

**starter.** No external underlayer. It keeps the current custom painting, moved behind renderer interfaces. Gaps are mostly missing contract states that v1 already added for fields, and unifying duplicate widgets.

**shadcn.** `ShadButton` has no loading state. Bare `ShadInput` and `ShadSelect` do not provide the contract label, helper and error layout by themselves. No FAB, file drop, charts, pagination, quantity stepper or admin navigation. The package currently re-exports all of `shadcn_ui`.

**mix / remix.** Remix covers buttons, fields, selection controls, tabs, menus, dialogs and progress, and `RemixButton` includes loading. It has no table, date picker, pagination, navigation shell, file drop or charts. Label-above versus outlined field chrome and error text need DS wrappers. The package currently re-exports `mix` and `remix`.

**material.** Strong native coverage for controls, inputs, menus, tables and pickers. Gaps are file drop, charts, command palette, and the admin side navigation behaviour (submenus, rail styles, resize, hide), which stay custom painted. Material density can change control heights, so alignment rules must be checked under each density.

## Alignment rule

Outlined `DsSelect` and `DsTextField` must keep equal rendered height inside one tier, enabled and disabled, as in the v1 test (56 px in the starter theme). Each adapter must pass that test.

## Custom-painted cases

Custom painting is used only where the underlayer has no widget that can meet the contract. Each case:

| Component | starter | shadcn | mix | material | Why custom painting is allowed |
| --- | --- | --- | --- | --- | --- |
| DsLabel, DsIconBadge, DsSkeleton | own painting | C | C | C | No underlayer widget for these atoms. |
| DsFab | own painting | C | C | native | shadcn_ui and Remix have no FAB. |
| DsQuantityStepper | own painting | C | C | C | No underlayer quantity stepper. |
| DsFilterBar, DsPagination | own painting | C | C | C | Compositions owned by the design system. |
| DsStepper | own painting | C | C | C | Material `Stepper` is a different flow widget and does not match the contract. |
| DsMetricCard, DsModuleCard | own painting | C | C | C | No underlayer metric or module card. |
| DsAlert | own painting | native | native (callout) | C | Material has no alert banner that matches the contract. |
| DsBreadcrumbs | own painting | native | C | C | Remix and Material have no breadcrumb widget. |
| DsToast | own painting | native | C | native | Remix has no toast. |
| DsTable | own painting | native plus DS behaviour | C | native | Remix has no table. shadcn table is used, and sorting, loading, empty and pagination stay in the design system. |
| DsDateTimePicker | own painting | native | C | native | Remix has no date or time picker. |
| DsFileDrop | own painting | C | C | C | No underlayer file drop. |
| Charts | own painting | C | C | C | No underlayer charts. |
| Side navigation and shells | own painting | C | C | C | Submenus, rail styles, resizing and hiding are not covered by underlayer navigation widgets. |
| Templates and feedback states | own painting | C | C | C | Built from contract components. |

Where the matrix marks `G` or `P`, the adapter uses the native underlayer widget and the design system adds the missing behaviour on top. Those are not custom-painted replacements.
