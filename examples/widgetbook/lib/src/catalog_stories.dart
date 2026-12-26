import 'package:ds_shadcn/ds_shadcn.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

DsVisualLook catalogLookForTier(String tier) {
  switch (tier) {
    case 'shadcn':
      return DsVisualLook.shadcn;
    case 'mix':
      return DsVisualLook.mix;
    case 'material':
      return DsVisualLook.material;
    default:
      return DsVisualLook.starter;
  }
}

Widget _frame(Widget child) {
  return Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: child,
    ),
  );
}

WidgetbookUseCase _case(String name, WidgetBuilder builder) {
  return WidgetbookUseCase(name: name, builder: builder);
}

List<WidgetbookNode> buildCatalogFolders() {
  return [
    WidgetbookFolder(
      name: 'Tokens & Theme',
      children: [
        WidgetbookComponent(
          name: 'DsThemeToolbar',
          useCases: [
            _case('Theme and contrast', (context) => _frame(const _ThemeToolbarDemo())),
          ],
        ),
        WidgetbookComponent(
          name: 'Contrast tokens',
          useCases: [
            _case('Normal and high contrast', (context) {
              final brand = context.brand;
              final normal = brand.resolveColors(brightness: Theme.of(context).brightness);
              final high = brand.resolveColors(
                brightness: Theme.of(context).brightness,
                contrast: DsContrastMode.high,
              );
              Widget swatch(String label, DsResolvedColors colors) {
                return DsSurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: TextStyle(color: colors.ink, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      Container(height: 8, color: colors.border),
                      const SizedBox(height: 8),
                      Text('Muted text', style: TextStyle(color: colors.muted)),
                      Text('Ink text', style: TextStyle(color: colors.ink)),
                    ],
                  ),
                );
              }
              return _frame(
                Column(
                  children: [
                    swatch('Normal', normal),
                    const SizedBox(height: 12),
                    DsCatalogScope(
                      contrast: DsContrastMode.high,
                      look: DsCatalogScope.maybeOf(context)?.look ?? DsVisualLook.starter,
                      child: swatch('High contrast', high),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ],
    ),
    WidgetbookFolder(
      name: 'Atoms',
      children: [
        WidgetbookComponent(
          name: 'Buttons',
          useCases: [
            _case('Variants, icon and FAB', (context) {
              return _frame(
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    DsButton(label: 'Primary', onPressed: () {}),
                    DsButton(label: 'Secondary', variant: DsButtonVariant.secondary, onPressed: () {}),
                    DsButton(label: 'Outline', variant: DsButtonVariant.outline, onPressed: () {}),
                    DsButton(label: 'Ghost', variant: DsButtonVariant.ghost, onPressed: () {}),
                    DsButton(label: 'Destructive', variant: DsButtonVariant.destructive, onPressed: () {}),
                    DsIconButton(icon: Icons.edit_outlined, tooltip: 'Edit', variant: DsIconButtonVariant.outline, onPressed: () {}),
                    DsFab(icon: Icons.add, label: 'Create', onPressed: () {}),
                  ],
                ),
              );
            }),
          ],
        ),
        WidgetbookComponent(
          name: 'Form controls',
          useCases: [
            _case('Checkbox, radio, switch, label', (context) => _frame(const _ControlsDemo())),
          ],
        ),
        WidgetbookComponent(
          name: 'Chips, badges and avatar',
          useCases: [
            _case('Status, filter, icon badge, avatar', (context) {
              return _frame(
                const Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    DsStatusChip(label: 'Active', tone: DsTone.success),
                    DsStatusChip(label: 'Pending', tone: DsTone.warning),
                    DsChip(label: 'Filter', kind: DsChipKind.filter, selected: true, tone: DsTone.primary),
                    DsIconBadge(icon: Icons.bolt_outlined, tone: DsTone.info),
                    DsAvatar(initials: 'TL', size: DsAvatarSize.sm),
                    DsAvatar(initials: 'DS', size: DsAvatarSize.md, tone: DsTone.secondary),
                    DsAvatar(initials: 'IO', size: DsAvatarSize.lg, tone: DsTone.success),
                  ],
                ),
              );
            }),
          ],
        ),
        WidgetbookComponent(
          name: 'Loading and progress',
          useCases: [
            _case('Skeleton, spinner, progress', (context) {
              return _frame(
                const SizedBox(
                  width: 320,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DsSkeleton(width: 220, height: 18),
                      SizedBox(height: 12),
                      DsSkeleton(width: 260, height: 12, lines: 3),
                      SizedBox(height: 16),
                      DsSpinner(label: 'Loading'),
                      SizedBox(height: 16),
                      DsProgressBar(value: 0.62, label: 'Determinate'),
                      SizedBox(height: 12),
                      DsProgressBar(label: 'Indeterminate', tone: DsTone.info),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
        WidgetbookComponent(
          name: 'Disclosure and catalog gap',
          useCases: [
            _case('Chevron, row and gap', (context) {
              return _frame(
                const SizedBox(
                  width: 360,
                  child: Column(
                    children: [
                      DsDisclosureRow(title: 'Advanced options', subtitle: 'Collapsed row', expanded: false),
                      DsDisclosureRow(title: 'Advanced options', subtitle: 'Expanded row', expanded: true),
                      SizedBox(height: 12),
                      DsCatalogGap(name: 'DsExampleMissing', note: 'Placeholder for a control that a screen proposal still needs.'),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ],
    ),
    WidgetbookFolder(
      name: 'Molecules',
      children: [
        WidgetbookComponent(
          name: 'Fields and selection',
          useCases: [
            _case('Text field, select, radio group', (context) => _frame(const _FieldsDemo())),
          ],
        ),
        WidgetbookComponent(
          name: 'Segmented control and quantity',
          useCases: [
            _case('Segments and stepper', (context) => _frame(const _SegmentDemo())),
          ],
        ),
        WidgetbookComponent(
          name: 'File drop',
          useCases: [
            _case('Drop and browse', (context) => _frame(const SizedBox(width: 420, child: _FileDropDemo()))),
          ],
        ),
        WidgetbookComponent(
          name: 'Navigation and filters',
          useCases: [
            _case('Tabs, filter bar, pagination, stepper, accordion', (context) => _frame(const _NavDemo())),
          ],
        ),
        WidgetbookComponent(
          name: 'Cards and feedback',
          useCases: [
            _case('Surface, metric, module, legend, toast', (context) => _frame(const _CardsDemo())),
          ],
        ),
      ],
    ),
    WidgetbookFolder(
      name: 'States',
      children: [
        WidgetbookComponent(
          name: 'Empty, loading and error',
          useCases: [
            _case('Catalog states', (context) {
              return _frame(
                const Column(
                  children: [
                    DsEmptyState(title: 'Nothing here', message: 'Create the first item to get started.'),
                    SizedBox(height: 16),
                    DsLoadingState(label: 'Loading'),
                    SizedBox(height: 16),
                    DsErrorState(title: 'Could not load', message: 'Try again in a moment.'),
                  ],
                ),
              );
            }),
          ],
        ),
      ],
    ),
    WidgetbookFolder(
      name: 'Organisms',
      children: [
        WidgetbookComponent(
          name: 'Overlays and menus',
          useCases: [
            _case('Modal, confirm and menu', (context) => _frame(const _OverlayDemo())),
          ],
        ),
        WidgetbookComponent(
          name: 'Table and date picker',
          useCases: [
            _case('Sortable table and calendar', (context) => _frame(const _TableDemo())),
          ],
        ),
        WidgetbookComponent(
          name: 'Navigation chrome',
          useCases: [
            _case('Top bar, side nav and footer', (context) {
              return SizedBox(
                height: 360,
                child: Column(
                  children: [
                    const DsTopBar(title: 'Workspace'),
                    Expanded(
                      child: Row(
                        children: [
                          DsSideNav(
                            selectedId: 'home',
                            items: const [
                              DsNavItem(id: 'home', label: 'Home', icon: Icons.home_outlined),
                              DsNavItem(id: 'reports', label: 'Reports', icon: Icons.bar_chart_outlined),
                            ],
                            onSelected: (_) {},
                          ),
                          const Expanded(child: Center(child: Text('Body'))),
                        ],
                      ),
                    ),
                    const DsFooter(text: 'TeknolabIO Design System'),
                  ],
                ),
              );
            }),
          ],
        ),
      ],
    ),
    WidgetbookFolder(
      name: 'Charts & Media',
      children: [
        WidgetbookComponent(
          name: 'Charts',
          useCases: [
            _case('Line, bar and donut', (context) {
              final paint = DsPaint.of(context);
              return _frame(
                SizedBox(
                  width: 520,
                  child: Column(
                    children: [
                      const DsLineChart(
                        points: [
                          DsLinePoint(0, 2),
                          DsLinePoint(1, 5),
                          DsLinePoint(2, 3),
                          DsLinePoint(3, 8),
                          DsLinePoint(4, 6),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const DsBarChart(
                        data: [
                          DsBarDatum(label: 'Mon', value: 4),
                          DsBarDatum(label: 'Tue', value: 7),
                          DsBarDatum(label: 'Wed', value: 5),
                          DsBarDatum(label: 'Thu', value: 9),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const DsBarChart(
                        orientation: DsBarOrientation.horizontal,
                        data: [
                          DsBarDatum(label: 'Web', value: 8),
                          DsBarDatum(label: 'Mobile', value: 5),
                          DsBarDatum(label: 'Desktop', value: 3),
                        ],
                      ),
                      const SizedBox(height: 16),
                      DsDonutChart(
                        centerLabel: '64%',
                        slices: [
                          DsDonutSlice(label: 'Done', value: 64, color: paint.colors.primary),
                          DsDonutSlice(label: 'Open', value: 36, color: paint.colors.secondary),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DsChartLegend(
                        items: [
                          DsChartLegendItem(label: 'Done', color: paint.colors.primary),
                          DsChartLegendItem(label: 'Open', color: paint.colors.secondary),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
        WidgetbookComponent(
          name: 'Carousel',
          useCases: [
            _case('Paged slides', (context) {
              return _frame(
                SizedBox(
                  width: 480,
                  child: DsCarousel(
                    children: [
                      for (final label in const ['Slide A', 'Slide B', 'Slide C'])
                        DsSurfaceCard(child: Center(child: Text(label))),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ],
    ),
    WidgetbookFolder(
      name: 'Templates',
      children: [
        WidgetbookComponent(
          name: 'DsAppShell',
          useCases: [
            _case('Responsive shell', (context) {
              return SizedBox(
                height: 420,
                child: DsAppShell(
                  title: 'Teknolab',
                  selectedNavId: 'home',
                  navItems: const [
                    DsNavItem(id: 'home', label: 'Home', icon: Icons.home_outlined),
                    DsNavItem(id: 'team', label: 'Team', icon: Icons.group_outlined),
                  ],
                  footer: const DsFooter(text: 'TeknolabIO'),
                  body: const Center(child: Text('App shell body')),
                ),
              );
            }),
          ],
        ),
        WidgetbookComponent(
          name: 'DsHubTemplate',
          useCases: [
            _case('KPI hub', (context) {
              return const DsHubTemplate(
                title: 'Overview',
                subtitle: 'Workspace metrics',
                metrics: [
                  DsMetricCard(label: 'Active', value: '128', delta: '+12%', tone: DsTone.success),
                  DsMetricCard(label: 'Pending', value: '14', delta: '-2%', tone: DsTone.warning),
                  DsMetricCard(label: 'Errors', value: '3', tone: DsTone.danger, layout: DsMetricLayout.compact),
                ],
                body: DsModuleCard(title: 'Releases', subtitle: 'Latest pipeline', status: 'Healthy', statusTone: DsTone.success),
              );
            }),
          ],
        ),
        WidgetbookComponent(
          name: 'DsAuthTemplate',
          useCases: [
            _case('Centered auth card', (context) {
              return const DsAuthTemplate(
                title: 'Sign in',
                subtitle: 'Use your workspace account',
                child: Column(
                  children: [
                    DsCatalogTextField(label: 'Email', hint: 'you@example.com'),
                    SizedBox(height: 12),
                    DsCatalogTextField(label: 'Password', obscureText: true),
                  ],
                ),
              );
            }),
          ],
        ),
        WidgetbookComponent(
          name: 'DsSectionTemplate',
          useCases: [
            _case('Section inside a shell', (context) {
              return const DsSectionTemplate(
                title: 'Members',
                subtitle: 'People with access',
                child: Text('Section content'),
              );
            }),
          ],
        ),
      ],
    ),
  ];
}

class _ThemeToolbarDemo extends StatefulWidget {
  const _ThemeToolbarDemo();
  @override
  State<_ThemeToolbarDemo> createState() => _ThemeToolbarDemoState();
}

class _ThemeToolbarDemoState extends State<_ThemeToolbarDemo> {
  DsThemeMode _mode = DsThemeMode.system;
  DsContrastMode _contrast = DsContrastMode.normal;

  @override
  Widget build(BuildContext context) {
    return DsCatalogScope(
      look: DsCatalogScope.maybeOf(context)?.look ?? DsVisualLook.starter,
      contrast: _contrast,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DsThemeToolbar(
            themeMode: _mode,
            contrastMode: _contrast,
            onThemeModeChanged: (mode) => setState(() => _mode = mode),
            onContrastModeChanged: (mode) => setState(() => _contrast = mode),
          ),
          const SizedBox(height: 16),
          DsSurfaceCard(
            child: Text(_contrast == DsContrastMode.high ? 'High contrast preview' : 'Normal contrast preview'),
          ),
        ],
      ),
    );
  }
}

class _ControlsDemo extends StatefulWidget {
  const _ControlsDemo();
  @override
  State<_ControlsDemo> createState() => _ControlsDemoState();
}

class _ControlsDemoState extends State<_ControlsDemo> {
  bool _checked = true;
  bool _on = true;
  String _choice = 'a';

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const DsLabel(text: 'Workspace', requiredField: true),
        DsCheckbox(value: _checked, label: 'Remember me', onChanged: (value) => setState(() => _checked = value ?? false)),
        DsRadio<String>(value: 'a', groupValue: _choice, label: 'Option A', onChanged: (value) => setState(() => _choice = value ?? 'a')),
        DsRadio<String>(value: 'b', groupValue: _choice, label: 'Option B', onChanged: (value) => setState(() => _choice = value ?? 'b')),
        DsSwitch(value: _on, label: 'Notifications', onChanged: (value) => setState(() => _on = value)),
      ],
    );
  }
}

class _FieldsDemo extends StatefulWidget {
  const _FieldsDemo();
  @override
  State<_FieldsDemo> createState() => _FieldsDemoState();
}

class _FieldsDemoState extends State<_FieldsDemo> {
  String? _plan = 'pro';
  String? _role = 'admin';

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 360,
      child: Column(
        children: [
          const DsCatalogTextField(label: 'Name', hint: 'Ada Lovelace', helper: 'Shown on invoices'),
          const SizedBox(height: 12),
          const DsCatalogTextField(label: 'Email', variant: DsFieldVariant.filled, errorText: 'Enter a valid email'),
          const SizedBox(height: 12),
          DsSelect<String>(
            label: 'Plan',
            value: _plan,
            items: const [
              DsSelectItem(value: 'pro', label: 'Pro'),
              DsSelectItem(value: 'team', label: 'Team'),
            ],
            onChanged: (value) => setState(() => _plan = value),
          ),
          const SizedBox(height: 12),
          DsRadioGroup<String>(
            label: 'Role',
            groupValue: _role,
            options: const [
              DsRadioOption(value: 'admin', label: 'Admin'),
              DsRadioOption(value: 'viewer', label: 'Viewer'),
            ],
            onChanged: (value) => setState(() => _role = value),
          ),
        ],
      ),
    );
  }
}

class _SegmentDemo extends StatefulWidget {
  const _SegmentDemo();
  @override
  State<_SegmentDemo> createState() => _SegmentDemoState();
}

class _SegmentDemoState extends State<_SegmentDemo> {
  String _view = 'list';
  int _qty = 2;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DsSegmentedControl<String>(
          value: _view,
          onChanged: (value) => setState(() => _view = value),
          segments: const [
            DsSegment(value: 'list', label: 'List'),
            DsSegment(value: 'grid', label: 'Grid'),
          ],
        ),
        const SizedBox(height: 16),
        DsQuantityStepper(value: _qty, onChanged: (value) => setState(() => _qty = value)),
      ],
    );
  }
}

class _FileDropDemo extends StatefulWidget {
  const _FileDropDemo();
  @override
  State<_FileDropDemo> createState() => _FileDropDemoState();
}

class _FileDropDemoState extends State<_FileDropDemo> {
  List<DsPickedFile> _files = const [];

  @override
  Widget build(BuildContext context) {
    return DsFileDrop(
      files: _files,
      onBrowse: () async => const [DsPickedFile(name: 'brand-guide.pdf', sizeBytes: 2048, mimeType: 'application/pdf')],
      onFilesChanged: (files) => setState(() => _files = files),
    );
  }
}

class _NavDemo extends StatefulWidget {
  const _NavDemo();
  @override
  State<_NavDemo> createState() => _NavDemoState();
}

class _NavDemoState extends State<_NavDemo> {
  String _tab = 'all';
  int _page = 1;
  final Set<String> _filters = {'Open'};

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 560,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DsTabs(
            selectedId: _tab,
            onSelected: (id) => setState(() => _tab = id),
            tabs: const [
              DsTabItem(id: 'all', label: 'All'),
              DsTabItem(id: 'open', label: 'Open'),
              DsTabItem(id: 'done', label: 'Done'),
            ],
          ),
          const SizedBox(height: 12),
          DsFilterBar(
            filters: const ['Open', 'Mine', 'Archived'],
            selectedFilters: _filters,
            onFilterToggled: (filter) => setState(() {
              if (!_filters.add(filter)) _filters.remove(filter);
            }),
            onClear: () => setState(_filters.clear),
          ),
          const SizedBox(height: 12),
          DsPagination(page: _page, pageCount: 6, totalCount: 54, onPageChanged: (page) => setState(() => _page = page)),
          const SizedBox(height: 16),
          const DsStepper(steps: ['Account', 'Workspace', 'Review'], currentIndex: 1),
          const SizedBox(height: 16),
          const DsAccordion(
            items: [
              DsAccordionItem(title: 'Billing', child: Text('Invoices and payment methods.')),
              DsAccordionItem(title: 'Security', child: Text('Sessions and access keys.')),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardsDemo extends StatelessWidget {
  const _CardsDemo();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 420,
      child: Column(
        children: [
          const DsMetricCard(label: 'Revenue', value: 'R\$ 48k', delta: '+8%', icon: Icons.trending_up, tone: DsTone.success),
          const SizedBox(height: 12),
          const DsModuleCard(
            title: 'Catalog',
            subtitle: 'Shared components',
            status: 'Ready',
            statusTone: DsTone.info,
            actionLabel: 'Open',
          ),
          const SizedBox(height: 12),
          Builder(
            builder: (context) => OutlinedButton(
              onPressed: () => showDsToast(context, message: 'Saved', tone: DsTone.success),
              child: const Text('Show toast'),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverlayDemo extends StatelessWidget {
  const _OverlayDemo();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        OutlinedButton(
          onPressed: () => showDsModal<void>(
            context,
            title: 'Dialog',
            builder: (context) => const Text('Dialog content'),
          ),
          child: const Text('Open dialog'),
        ),
        OutlinedButton(
          onPressed: () => showDsModal<void>(
            context,
            title: 'Sheet',
            placement: DsModalPlacement.sheet,
            builder: (context) => const Text('Sheet content'),
          ),
          child: const Text('Open sheet'),
        ),
        OutlinedButton(
          onPressed: () => showDsConfirmDialog(context, title: 'Delete item?', message: 'This cannot be undone.', destructive: true),
          child: const Text('Confirm destructive'),
        ),
        DsMenu(
          items: [
            DsMenuItem(label: 'Edit', icon: Icons.edit_outlined, shortcut: 'E', onSelected: () {}),
            DsMenuItem(label: 'Delete', icon: Icons.delete_outline, destructive: true, dividerBefore: true, onSelected: () {}),
          ],
        ),
      ],
    );
  }
}

class _TableDemo extends StatefulWidget {
  const _TableDemo();
  @override
  State<_TableDemo> createState() => _TableDemoState();
}

class _TableDemoState extends State<_TableDemo> {
  int _page = 1;
  bool _asc = true;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 560,
      child: Column(
        children: [
          DsCatalogTable(
            columns: const [
              DsTableColumn(label: 'Name'),
              DsTableColumn(label: 'Status'),
            ],
            rows: const [
              [Text('Alpha'), Text('Active')],
              [Text('Beta'), Text('Paused')],
            ],
            sortColumnIndex: 0,
            sortAscending: _asc,
            onSort: (index, ascending) => setState(() => _asc = ascending),
            page: _page,
            pageCount: 3,
            totalCount: 12,
            onPageChanged: (page) => setState(() => _page = page),
          ),
          const SizedBox(height: 16),
          const DsDateTimePicker(),
          const SizedBox(height: 16),
          const DsDateTimePicker(mode: DsDateTimeMode.range),
          const SizedBox(height: 16),
          const DsDateTimePicker(mode: DsDateTimeMode.time),
        ],
      ),
    );
  }
}
