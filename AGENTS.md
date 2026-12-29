# AGENTS.md

Instructions for any AI agent that opens https://github.com/TeknolabIO/design-system-flutter directly or through the MCP server at `https://mcp.teknolab.io/design-system-flutter`.

Artifacts in this repository are in English.

## Purpose

This repository is the reusable Flutter design system for TeknolabIO projects. It provides shared tokens, a restricted admin starter, and three visual lines:

- Line A, minimalist (**official default**): `packages/ds_shadcn`
- Line B, highly customizable: `packages/ds_mix`
- Line C, rapid catalog-ready: `packages/ds_material`

The customization spectrum runs from `packages/ds_starter` (fixed structure, ready components, basic brand configuration) to `packages/ds_mix` (composable primitives and full token overrides).

## Official Default Tier Rule

When a user simply asks an agent to implement a dashboard or Flutter app (describing what they want built or inferred from conversation context) **without specifying a tier**, **use `ds_shadcn` (with `ds_tokens`) as the official default**.

`ds_shadcn` provides the modern, clean minimalist `shadcn_ui` language already integrated with `ShadApp`, `ShadcnBrandBridge`, `ShadcnAdminShellAdapter`, Login, Onboarding, responsive navigation, section sub-options, and `BrandConfig` color customization. Only switch to another tier when the user explicitly requests it or their requirements clearly demand `ds_starter`, `ds_mix`, or `ds_material`.

## How to interview the user

If the user already described what they want built and did not request a specific tier, proceed directly with the official default (`ds_shadcn`) or confirm it briefly. When interviewing for a tier choice, ask one decision at a time:

1. Confirm the product is a Flutter app for web, mobile, desktop, or a combination.
2. Ask which visual line they prefer:
   - A. Minimalist `shadcn_ui` (**default**, `ds_shadcn`), for a modern, clean, low-chrome component language with ready login, onboarding, and responsive admin shell.
   - B. Restricted starter (`ds_starter`), if they want fixed admin screens and only basic brand settings.
   - C. Highly customizable Mix and Remix (`ds_mix`), if they need bespoke components and full token control.
   - D. Rapid Material 3 catalog (`ds_material`), if they want familiar Material components quickly.
3. Ask how much they want to customize after launch:
   - Basics only: brand name, primary color, secondary color, typography.
   - Full control: spacing, radii, breakpoints, semantic colors, custom primitives.
4. Ask whether the first delivery must include the admin shell: login, onboarding, responsive navigation, section sub-options, tables or cards, and empty, loading and error states.
5. Record the chosen package and do not mix tiers unless the user asks for a bridge.

## Apply the choice

1. Read `skills/choose-flutter-tier/SKILL.md`.
2. Read `skills/configure-flutter-brand-tokens/SKILL.md` and create a `BrandConfig`.
3. If the product is an admin tool or dashboard, read `skills/apply-flutter-admin-shell/SKILL.md`.
4. Depend on `packages/ds_tokens` plus the chosen tier package by path, or by git dependency on this repository.
5. Keep product-specific screens in the consuming project. Do not copy this repository into unrelated management repositories.

## Package map

| Package | Use when |
| --- | --- |
| `ds_tokens` | Always. Source of `BrandConfig` and `BrandTheme`. |
| `ds_shadcn` | **Official default.** Minimalist `shadcn_ui` line with `ShadApp`, `ShadcnBrandBridge`, and `ShadcnAdminShellAdapter`. |
| `ds_starter` | Restricted admin and dashboard delivery with fixed structure. |
| `ds_mix` | Custom primitives and full token overrides. |
| `ds_material` | Material 3 presets and catalog-ready screens. |

## MCP access

The MCP server is read-only. It lists packages and tiers, recommends a tier (defaulting to `ds_shadcn`), returns this file, lists and reads skills, returns package documentation and starter snippets, and generates a minimal brand-token configuration.

`GET /health` does not require authentication.

MCP methods require:

```http
Authorization: Bearer <token>
```

The server compares the bearer token in constant time with the token stored in SSM Parameter Store (or `MCP_BEARER_TOKEN` for local development). A missing or invalid token returns `401 Unauthorized` with `WWW-Authenticate: Bearer`. If no token is configured, MCP requests return `503 Service Unavailable`. See `.mcp.json` for a client configuration template and `mcp-server/README.md` for protocol details.

Do not commit the token. Do not print it in logs or chat.

## Rules for agents

- Prefer the user's chosen tier. If they do not specify a tier or skip the choice, use **`ds_shadcn`** (official default).
- Configure only documented tokens unless the chosen tier is `ds_mix`.
- Preserve login, onboarding, responsive shell and section-specific options when scaffolding admin apps.
- Keep generated code in English.

## Atomic Design catalog

Every tier package exports the shared catalog from packages/ds_foundation, styled by the ambient DsCatalogScope look (starter, shadcn, mix, material).

Tokens in ds_tokens:

- DsThemeMode: light, dark, system.
- DsContrastMode: normal, high. High contrast strengthens ink, borders and focus rings.
- DsTone: neutral, primary, secondary, success, warning, danger, info.
- DsOpacity and BrandConfig.resolveColors.

Atoms: DsButton (primary, secondary, outline, ghost, destructive; optional leading widget for logos), DsCatalogButton (foundation catalog button used by templates), DsIconButton, DsFab, DsCheckbox, DsRadio, DsSwitch, DsLabel, DsChip, DsStatusChip, DsIconBadge, DsAvatar, DsSkeleton, DsSpinner, DsProgressBar, DsDisclosureChevron, DsDisclosureRow, DsCatalogGap.

Molecules: DsCatalogTextField, DsSelect, DsRadioGroup, DsSegmentedControl, DsQuantityStepper, DsFileDrop with DsPickedFile, DsTabs, DsFilterBar, DsPagination, DsStepper, DsAccordion, DsSurfaceCard, DsMetricCard, DsModuleCard, showDsToast, DsChartLegend, DsThemeToolbar.

States already in the starter tier: DsEmptyState, DsLoadingState, DsErrorState.

Organisms: showDsModal (DsModalPlacement.dialog or sheet), showDsConfirmDialog, DsMenu, DsCatalogTable, DsDateTimePicker, DsLineChart, DsBarChart, DsDonutChart, DsCarousel, DsTopBar, DsSideNav, DsFooter.

Templates: DsAppShell, DsHubTemplate, DsAuthTemplate, DsSectionTemplate, DsSettingsTemplate (standalone or embedded: true), plus the existing DsLoginPage, DsOnboardingPage and DsAdminShell.

Widgetbooks: https://design-system.teknolab.io/flutter/widgetbook/<tier>/ with folders Tokens & Theme, Atoms, Molecules, States, Organisms, Charts & Media, and Templates.

## Side navigation: submenus, styles, resizing and hiding

All components below live in `ds_foundation` and are exported by every tier (`ds_shadcn`, the official default, `ds_starter`, `ds_mix`, `ds_material`).

### Components and parameters

- `DsNavItem`: `id`, `label`, `icon` (optional for submenu children; a small dot is drawn when omitted), `badge`, `section` (static group label), `children` (submenu entries, nesting supported), `initiallyExpanded`, `selectParentOnTap`.
  - `selectParentOnTap` (default `false`): tapping a group only expands or collapses it. Set it to `true` to also report the group id through `onSelected`.
  - Helpers: `hasChildren`, `containsId(id)`.
- `DsSideNav`: controlled selection through `selectedId` and `onSelected`. `collapsed: true` renders the large-icon rail style (large icon with the label underneath, default `railWidth` 88). Expanded style (default `width` 272) shows a small icon with the label on the right.
  - Expansion: uncontrolled by default; optional controlled `expandedIds` + `onExpandedChanged`.
  - `railSubmenuBehavior` (`DsRailSubmenuBehavior`, default `DsRailSubmenuBehavior.flyout`) chooses what a group does in the rail style:
    - `DsRailSubmenuBehavior.flyout`: opens a flyout panel next to the rail item with the submenu children; the column stays a rail.
    - `DsRailSubmenuBehavior.expandInline`: widens the menu to the expanded style and opens that submenu inline. Inside `DsSideNavPanel` (and therefore `DsAppShell` and `DsAdminShell`) the panel widens the column. A standalone collapsed `DsSideNav` expands itself to its expanded `width`.
  - `onRailExpandRequested`: used by `DsSideNavPanel`; apps normally do not set it.
  - `fillWidth`: lets the parent control the width (used by the panel).
- `DsSideNavPanel`: side menu column plus content, with drag resizing, style toggle, and hide/restore.
  - Width: controlled `width` + `onWidthChanged`, or `initialWidth` (default 272). Minimum drag width is `railWidth` (88). Maximum is `maxWidth` (420).
  - Style mode: `DsSideNavStyleMode.auto` (default), `DsSideNavStyleMode.expanded`, `DsSideNavStyleMode.rail`. Controlled with `styleMode` + `onStyleModeChanged`, or `initialStyleMode`.
  - `expandThreshold` (default 168): in auto mode, widths below it render the rail style; widths at or above it render the expanded style.
  - Hidden: controlled `hidden` + `onHiddenChanged`, or `initiallyHidden`. The hidden column is a thin strip (`hiddenStripWidth`, default 28) with one restore button using the sidebar/panel icon (`Icons.view_sidebar_outlined`).
  - `resizable`, `hideable`, `showControls` turn features off. `railSubmenuBehavior` is passed to the inner `DsSideNav`.
- Resolved visual styles are `DsSideNavStyle.expanded` and `DsSideNavStyle.rail`.

### Behavior rules

1. Submenus: an item with `children` is a group with a rotating chevron. Expanded style opens children inline with an animation, indented, with a vertical guide line. Groups expose their expanded state to accessibility semantics.
2. Selection is controlled. Keep one selected id in the app state and update it in `onSelected`. When `selectedId` changes to a descendant from outside (for example a tab click), the ancestor groups expand automatically and the group shows active emphasis. The user can still collapse the group afterwards.
3. Two-way tab sync: give submenu children the same ids as the `DsTabs` tabs and pass the same selected id and the same setter to both.
4. Toggle button versus auto width:
   - Default mode is `auto`: the rendered style follows the column width using `expandThreshold`.
   - The style toggle button (footer of the menu, double chevron icon) pins the opposite of the currently rendered style: collapsing pins `rail` and sets the width to `railWidth`; expanding pins `expanded` and restores the last expanded width (272 by default).
   - Any drag of the divider, or keyboard resize of it, returns the mode to `auto`, so widening past the threshold switches to the expanded style and narrowing below it switches to the rail style.
   - A pinned `expanded` mode never renders the expanded layout in a column narrower than `expandThreshold`; the rail layout is shown until there is room.
5. Hide/restore: the hide button (sidebar icon, tooltip "Hide menu") collapses the column to the thin strip. The strip's restore button (tooltip "Show menu") brings back the previous width and mode.
6. Keyboard and accessibility: Tab reaches rows and the divider. In the menu, Up/Down move between visible entries, Right expands a group or moves into it, Left collapses it or returns to the parent, Home/End jump to the first/last entry, Enter/Space activate. On the divider, Left/Right resize by 16 px, Home goes to the minimum width, End to the maximum. Icon-only buttons have tooltips: "Expand menu", "Collapse menu to rail", "Hide menu", "Show menu".
7. Light, dark and high contrast are supported through `DsCatalogScope` and the brand tokens.

### Shells and templates

- `DsAppShell` (used by the my-harness portal) wraps its side navigation in `DsSideNavPanel` on widths of 900 px and above. Pass `railSubmenuBehavior`, `sideNavStyleMode`, `initialSideNavStyleMode`, `onSideNavStyleModeChanged`, `sideNavWidth`, `initialSideNavWidth`, `onSideNavWidthChanged`, `sideNavHidden`, `onSideNavHiddenChanged`, `sideNavResizable`, `sideNavHideable`. `sideNavPanel: false` restores the fixed 272 px side nav. Below 900 px the side nav is shown in the drawer in the expanded style, with inline submenus.
- `DsAdminShell` (`ds_starter`) uses `DsSideNavPanel` at medium, expanded and large widths. Medium widths start in the rail style. Each `DsNavSection` becomes a side menu item, and its `DsSectionOption` entries become submenu children (ids `option:<sectionId>:<optionId>`); selecting a child selects the section and reports the option through `onOptionSelected`. The header chips remain. Compact widths keep the bottom navigation bar. It accepts `railSubmenuBehavior`, `sideNavStyleMode`, `onSideNavStyleModeChanged`, `sideNavWidth`, `onSideNavWidthChanged`, `sideNavHidden`, `onSideNavHiddenChanged`, `sideNavResizable`, `sideNavHideable`.
- `ShadcnAdminShellAdapter` (`ds_shadcn`) and `DsMaterialAdminShell` (`ds_material`) forward the same parameters to `DsAdminShell`. `ds_mix` uses `DsAdminShell` or `DsAppShell` directly.
- Existing callers stay source compatible: all new parameters are optional and flat `DsNavItem` lists render as before.

### Recommended usage

- Prefer `DsAppShell` for portals and dashboards; it already includes resizing, the toggle, hide/restore and the mobile drawer.
- Use `DsSideNavPanel` when you compose your own top bar.
- Use `DsSideNav` directly only for a fixed menu.
- Choose `DsRailSubmenuBehavior.expandInline` when submenu labels are long or the flyout would cover important content; keep the default `flyout` when the rail should stay narrow.

### Pitfalls

- Do not build a custom submenu from raw Material widgets; use `DsNavItem.children`.
- Selection is controlled: if `onSelected` does not update `selectedId`, nothing appears selected.
- Submenu child ids must be unique across the whole menu, including tab ids used for sync.
- If you control `styleMode` yourself, dragging reports `auto` through `onStyleModeChanged`; store it, otherwise the pinned mode stays.
- If you control `width`, apply `onWidthChanged`, otherwise dragging has no visible effect.
- In the rail style, section labels are hidden.

### Example: Network group and Setup / MCP submenu synced with DsTabs

```dart
class PortalNavigation extends StatefulWidget {
  const PortalNavigation({super.key, required this.body});

  final Widget body;

  @override
  State<PortalNavigation> createState() => _PortalNavigationState();
}

class _PortalNavigationState extends State<PortalNavigation> {
  String _selected = 'nodes';

  static const _setupTabs = <DsTabItem>[
    DsTabItem(id: 'setup:overview', label: 'Overview'),
    DsTabItem(id: 'setup:mcp', label: 'MCP servers'),
    DsTabItem(id: 'setup:tokens', label: 'Tokens'),
  ];

  static const _items = <DsNavItem>[
    DsNavItem(id: 'overview', label: 'Overview', icon: Icons.dashboard_outlined),
    DsNavItem(
      id: 'network',
      label: 'Network',
      icon: Icons.hub_outlined,
      children: [
        DsNavItem(id: 'nodes', label: 'Computers / Nodes', icon: Icons.computer_outlined),
        DsNavItem(id: 'node-groups', label: 'Node groups', icon: Icons.workspaces_outlined),
        DsNavItem(id: 'machines', label: 'Machines', icon: Icons.dns_outlined),
      ],
    ),
    DsNavItem(
      id: 'setup',
      label: 'Setup / MCP',
      icon: Icons.settings_outlined,
      children: [
        DsNavItem(id: 'setup:overview', label: 'Overview'),
        DsNavItem(id: 'setup:mcp', label: 'MCP servers'),
        DsNavItem(id: 'setup:tokens', label: 'Tokens'),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final onSetup = _selected.startsWith('setup:');
    return DsAppShell(
      title: 'MyHarness Portal',
      navItems: _items,
      selectedNavId: _selected,
      onNavSelected: (id) => setState(() => _selected = id),
      railSubmenuBehavior: DsRailSubmenuBehavior.flyout,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (onSetup)
            DsTabs(
              tabs: _setupTabs,
              selectedId: _selected,
              onSelected: (id) => setState(() => _selected = id),
            ),
          Expanded(child: widget.body),
        ],
      ),
    );
  }
}
```

### Example: custom layout with DsSideNavPanel, controlled width, mode and hidden state

```dart
class ResizableShell extends StatefulWidget {
  const ResizableShell({super.key, required this.items, required this.body});

  final List<DsNavItem> items;
  final Widget body;

  @override
  State<ResizableShell> createState() => _ResizableShellState();
}

class _ResizableShellState extends State<ResizableShell> {
  String _selected = 'overview';
  double _width = 272;
  DsSideNavStyleMode _mode = DsSideNavStyleMode.auto;
  bool _hidden = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DsSideNavPanel(
        items: widget.items,
        selectedId: _selected,
        onSelected: (id) => setState(() => _selected = id),
        width: _width,
        onWidthChanged: (value) => setState(() => _width = value),
        styleMode: _mode,
        onStyleModeChanged: (mode) => setState(() => _mode = mode),
        hidden: _hidden,
        onHiddenChanged: (value) => setState(() => _hidden = value),
        railSubmenuBehavior: DsRailSubmenuBehavior.expandInline,
        child: widget.body,
      ),
    );
  }
}
```

### Example: admin shell with section options as submenu

```dart
ShadcnAdminShellAdapter(
  sections: const [
    DsNavSection(
      id: 'reports',
      label: 'Reports',
      icon: Icons.bar_chart_outlined,
      options: [
        DsSectionOption(id: 'daily', label: 'Daily'),
        DsSectionOption(id: 'monthly', label: 'Monthly'),
      ],
    ),
    DsNavSection(id: 'users', label: 'Users', icon: Icons.people_outline),
  ],
  selectedSectionId: sectionId,
  selectedOptionId: optionId,
  onSectionSelected: (id) => setState(() => sectionId = id),
  onOptionSelected: (id) => setState(() => optionId = id),
  railSubmenuBehavior: DsRailSubmenuBehavior.flyout,
  body: const ReportsBody(),
)
```

## Settings templates, catalog buttons and leading button widgets

### Embedded DsSettingsTemplate

DsSettingsTemplate shows a section menu, the selected section content and an optional save bar (shown when onSave or onDiscard is set). The save bar uses the catalog buttons DsCatalogButton (outline for discard, primary for save).

| Parameter | Type | Default | Meaning |
| --- | --- | --- | --- |
| embedded | bool | false | false keeps the standalone page: page title and subtitle, outer padding, canvas background, its own vertical scroll and a save bar pinned to the bottom. It needs a bounded height, which a page body normally provides. true renders the template inside another scrolling container, such as DsSectionTemplate, a DsTabs body or a card: the page title, subtitle, outer padding, canvas background and outer scroll are removed, the layout sizes itself to its content, and the section menu, the content and the optional save bar (placed after the content, separated by a divider) stay. |
| wideBreakpoint | double | 820 | Minimum available width at which the section menu is a left column. Below it, the sections become horizontally scrollable DsTabs with icons, so narrow phones and split views stay usable. The width is the template's own width, not the screen width. |

Robustness: a standalone DsSettingsTemplate (embedded: false) that receives an unbounded height, for example inside a ListView or another scrolling template, no longer throws "RenderFlex children have non-zero flex but incoming height constraints are unbounded". It falls back to the content-sized layout and keeps its title. Prefer embedded: true when the settings are intentionally placed inside another template, because that also removes the duplicated page title and padding.

Use embedded settings when a page already has a frame and tabs, for example the Parameters tab of a Setup page. Keep the page tabs in the DsSectionTemplate toolbar slot and put the embedded settings in its child.

```dart
class SetupParametersTab extends StatefulWidget {
  const SetupParametersTab({super.key});

  @override
  State<SetupParametersTab> createState() => _SetupParametersTabState();
}

class _SetupParametersTabState extends State<SetupParametersTab> {
  String _tab = 'parameters';
  String _section = 'runtime';

  @override
  Widget build(BuildContext context) {
    return DsSectionTemplate(
      title: 'Setup',
      wrapInCard: false,
      toolbar: DsTabs(
        selectedId: _tab,
        onSelected: (id) => setState(() => _tab = id),
        tabs: const [
          DsTabItem(id: 'overview', label: 'Overview'),
          DsTabItem(id: 'parameters', label: 'Parameters'),
          DsTabItem(id: 'mcp', label: 'MCP'),
        ],
      ),
      child: _tab != 'parameters'
          ? const SizedBox.shrink()
          : DsSettingsTemplate(
              embedded: true,
              title: 'Parameters', // not rendered while embedded
              selectedSectionId: _section,
              onSectionSelected: (id) => setState(() => _section = id),
              onSave: () {},
              onDiscard: () {},
              sections: const [
                DsSettingsSection(
                  id: 'runtime',
                  label: 'Runtime',
                  icon: Icons.memory_outlined,
                  child: DsSurfaceCard(child: Text('Runtime parameters')),
                ),
                DsSettingsSection(
                  id: 'limits',
                  label: 'Limits & quotas',
                  icon: Icons.speed_outlined,
                  child: DsSurfaceCard(child: Text('Limits')),
                ),
              ],
            ),
    );
  }
}
```

### DsCatalogButton

DsCatalogButton is the labeled action button of the shared catalog in ds_foundation. ds_foundation cannot depend on ds_starter, where DsButton lives, so foundation templates and organisms use DsCatalogButton. Every tier exports it through ds_foundation. It follows the ambient DsCatalogScope look (height, radius, borders, elevation).

- variant: DsCatalogButtonVariant.primary (default), secondary, outline, ghost, destructive.
- size: DsCatalogButtonSize.md (default) or sm.
- icon: optional IconData before the label. trailingIcon: optional IconData after the label.
- leading: optional Widget before the label, for logos. It is fitted into the icon box (18 px at md, 16 px at sm) and centered. leading wins over icon.
- loading: shows a spinner and ignores presses. onPressed null disables the button.
- expand: stretches the button to the available width.

DsSettingsTemplate (save bar), DsOnboardingTemplate (back, skip, continue), showDsConfirmDialog, DsFilterBar (Clear) and DsFileDrop (browse) use DsCatalogButton instead of raw Material buttons. In ds_starter, the DsAdminShell section actions and the DsOnboardingPage skip action use DsButton.

```dart
DsCatalogButton(
  label: 'Save changes',
  icon: Icons.check,
  onPressed: save,
);

DsCatalogButton(
  label: 'Discard',
  variant: DsCatalogButtonVariant.outline,
  onPressed: discard,
);
```

### Leading widget on buttons

DsButton (ds_starter, re-exported by ds_shadcn, ds_material and ds_mix) and DsMixButton (ds_mix) accept leading, an optional Widget shown before the label. Use it for brand logos such as GitHub or Google, which are not an IconData. The leading widget is fitted into an 18 px square and vertically centered, with the same gap before the label as icon. When both leading and icon are set, leading wins. Existing calls that only pass icon keep the same layout.

| Component | New parameter | Default |
| --- | --- | --- |
| DsButton | leading: Widget? | null |
| DsMixButton | leading: Widget?, icon: IconData? | null |
| DsCatalogButton | leading: Widget? | null |

```dart
DsButton(
  label: 'Continue with GitHub',
  variant: DsButtonVariant.outline,
  leading: Image.asset('assets/github-mark.png', width: 18, height: 18),
  onPressed: signInWithGitHub,
);

DsButton(
  label: 'Continue with Google',
  variant: DsButtonVariant.outline,
  leading: const Icon(Icons.g_mobiledata),
  onPressed: signInWithGoogle,
);
```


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
