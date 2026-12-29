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

Widget _viewport(Widget child) {
  return SizedBox.expand(child: child);
}

WidgetbookUseCase _case(String name, WidgetBuilder builder) {
  return WidgetbookUseCase(name: name, builder: builder);
}

Widget _brandBadge(BuildContext context, {String label = 'Teknolab'}) {
  final paint = DsPaint.of(context);
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: paint.colors.primary,
          borderRadius: paint.controlShape,
        ),
        child: Icon(Icons.layers_outlined, size: 17, color: paint.colors.onPrimary),
      ),
      const SizedBox(width: 10),
      Text(
        label,
        style: TextStyle(
          color: paint.colors.ink,
          fontWeight: FontWeight.w800,
          fontSize: 15,
          letterSpacing: -0.2,
        ),
      ),
    ],
  );
}

/// Shared foundation components grouped by Atomic Design layer so main.dart can
/// merge them seamlessly into one unified numbered tree per tier.
List<WidgetbookComponent> buildFoundationThemeComponents() => [
  WidgetbookComponent(
    name: 'DsThemeToolbar',
    useCases: [
      _case('Theme and contrast', (context) => _frame(const _ThemeToolbarDemo())),
    ],
  ),
  WidgetbookComponent(
    name: 'Contrast Tokens',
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
                Container(height: 6, decoration: BoxDecoration(color: colors.border, borderRadius: BorderRadius.circular(3))),
                const SizedBox(height: 8),
                Text('Muted text sample', style: TextStyle(color: colors.muted)),
                Text('Primary ink text sample', style: TextStyle(color: colors.ink)),
              ],
            ),
          );
        }

        return _frame(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                swatch('Normal contrast', normal),
                const SizedBox(height: 12),
                DsCatalogScope(
                  contrast: DsContrastMode.high,
                  look: DsCatalogScope.maybeOf(context)?.look ?? DsVisualLook.starter,
                  child: swatch('High contrast', high),
                ),
              ],
            ),
          ),
        );
      }),
    ],
  ),
];

List<WidgetbookComponent> buildFoundationAtomComponents() => [
  WidgetbookComponent(
    name: 'Buttons & Icon Buttons',
    useCases: [
      _case('DsButton variants, DsIconButton & DsFab', (context) {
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
              DsCatalogButton(label: 'Catalog primary', onPressed: () {}),
              DsCatalogButton(label: 'Catalog outline', variant: DsCatalogButtonVariant.outline, onPressed: () {}),
              DsButton(
                label: 'Continue with GitHub',
                variant: DsButtonVariant.outline,
                leading: const _BrandLogo(letter: 'G', color: Color(0xFF24292F)),
                onPressed: () {},
              ),
              DsButton(
                label: 'Continue with Google',
                variant: DsButtonVariant.outline,
                leading: const _BrandLogo(letter: 'G', color: Color(0xFF4285F4)),
                onPressed: () {},
              ),
              DsIconButton(icon: Icons.chevron_left, tooltip: 'Disabled prev', variant: DsIconButtonVariant.outline),
              DsIconButton(icon: Icons.chevron_right, tooltip: 'Enabled next', variant: DsIconButtonVariant.outline, onPressed: () {}),
              DsIconButton(icon: Icons.tune, tooltip: 'Filter', variant: DsIconButtonVariant.filled, onPressed: () {}),
              DsTooltip(
                message: 'Create a new workspace item',
                child: DsFab(icon: Icons.add, label: 'Create', onPressed: () {}),
              ),
            ],
          ),
        );
      }),
    ],
  ),
  WidgetbookComponent(
    name: 'Controls',
    useCases: [
      _case('Checkbox, radio, switch, label & divider', (context) => _frame(const _ControlsDemo())),
    ],
  ),
  WidgetbookComponent(
    name: 'Chips, Badges & Avatars',
    useCases: [
      _case('Chips, status chips, icon badges & avatars', (context) {
        return _frame(
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const DsStatusChip(label: 'Active', tone: DsTone.success),
              const DsStatusChip(label: 'Pending', tone: DsTone.warning),
              const DsStatusChip(label: 'Failed', tone: DsTone.danger),
              DsChip(label: 'Filter', selected: true, kind: DsChipKind.filter, onSelected: (_) {}),
              const DsIconBadge(icon: Icons.bolt, tone: DsTone.primary),
              const DsIconBadge(icon: Icons.verified_outlined, tone: DsTone.success),
              const DsAvatar(initials: 'LM', size: DsAvatarSize.sm, tone: DsTone.primary),
              const DsAvatar(initials: 'DS', size: DsAvatarSize.md, tone: DsTone.secondary),
              const DsAvatar(initials: 'IO', size: DsAvatarSize.lg, tone: DsTone.info),
            ],
          ),
        );
      }),
    ],
  ),
  WidgetbookComponent(
    name: 'Loading, Disclosure & Tooltip',
    useCases: [
      _case('Skeleton, spinner, progress, disclosure, tooltip & gap', (context) {
        return _frame(
          SizedBox(
            width: 360,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const DsSkeleton(width: 240, lines: 2),
                const SizedBox(height: 16),
                const DsSpinner(label: 'Syncing catalog'),
                const SizedBox(height: 16),
                const DsProgressBar(value: 0.68, label: 'Upload progress', tone: DsTone.primary),
                const SizedBox(height: 16),
                const DsDivider(label: 'Details'),
                const SizedBox(height: 12),
                DsTooltip(
                  message: 'Click to expand configuration details',
                  child: DsDisclosureRow(
                    title: 'Advanced settings',
                    subtitle: 'Show webhook and region options',
                    expanded: true,
                    onToggle: () {},
                  ),
                ),
                const SizedBox(height: 12),
                const DsCatalogGap(name: 'ColorPicker', note: 'Planned for v2'),
              ],
            ),
          ),
        );
      }),
    ],
  ),
];

List<WidgetbookComponent> buildFoundationMoleculeComponents() => [
  WidgetbookComponent(
    name: 'Alerts & Breadcrumbs',
    useCases: [
      _case('DsAlert tones & DsBreadcrumbs', (context) {
        return _frame(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DsBreadcrumbs(
                  items: [
                    DsBreadcrumbItem(label: 'Workspace', icon: Icons.home_outlined, onTap: () {}),
                    DsBreadcrumbItem(label: 'Settings', onTap: () {}),
                    const DsBreadcrumbItem(label: 'API Keys'),
                  ],
                ),
                const SizedBox(height: 16),
                const DsAlert(
                  title: 'Deployment succeeded',
                  description: 'All 4 Flutter Widgetbooks and the live MCP endpoint are healthy.',
                  tone: DsTone.success,
                ),
                const SizedBox(height: 12),
                const DsAlert(
                  title: 'Scheduled maintenance',
                  description: 'eu-west-1 read replicas will rotate on Sunday at 03:00 UTC.',
                  tone: DsTone.info,
                ),
                const SizedBox(height: 12),
                const DsAlert(
                  title: 'Approaching quota limit',
                  description: '85% of monthly compute credits have been used.',
                  tone: DsTone.warning,
                ),
                const SizedBox(height: 12),
                DsAlert(
                  title: 'Webhook delivery failed',
                  description: 'Endpoint returned HTTP 502 three times in a row.',
                  tone: DsTone.danger,
                  onDismiss: () {},
                ),
              ],
            ),
          ),
        );
      }),
    ],
  ),
  WidgetbookComponent(
    name: 'Form Fields & Pickers',
    useCases: [
      _case('TextField, Select, RadioGroup, Segmented, Stepper & FileDrop', (context) => _frame(const _FieldsDemo())),
      _case('DsSelect outlined style (DsTextField look)', (context) => _frame(const _OutlinedSelectDemo())),
      _case('DsStepper label position', (context) => _frame(const _StepperLabelPositionDemo())),
      _case('Disabled / read-only / multiline fields', (context) => _frame(const _FieldStatesDemo())),
    ],
  ),
  WidgetbookComponent(
    name: 'Navigation & Filters',
    useCases: [
      _case('Tabs, FilterBar, Pagination, Stepper & Accordion', (context) => _frame(const _NavMoleculesDemo())),
    ],
  ),
  WidgetbookComponent(
    name: 'Cards, Metrics & Feedback',
    useCases: [
      _case('SurfaceCard, MetricCard, ModuleCard, Toast & ChartLegend', (context) => _frame(const _CardsDemo())),
    ],
  ),
];

List<WidgetbookComponent> buildFoundationOrganismComponents() => [
  WidgetbookComponent(
    name: 'Overlays, Drawer & Menus',
    useCases: [
      _case('Modal, Sheet, Drawer, ConfirmDialog & Menu', (context) => _frame(const _OverlaysDemo())),
    ],
  ),
  WidgetbookComponent(
    name: 'Tables & Date/Time Pickers',
    useCases: [
      _case('DsCatalogTable & DsDateTimePicker', (context) => _frame(const _TableDemo())),
      _case('DsDateTimePicker locale', (context) => _frame(const _DatePickerLocaleDemo())),
    ],
  ),
  WidgetbookComponent(
    name: 'Command Palette & Timeline',
    useCases: [
      _case('DsCommandPalette (Cmd+K) & DsTimeline', (context) {
        final commands = [
          DsCommandItem(id: 'new-release', label: 'Create new release', subtitle: 'Tag and publish to production', icon: Icons.rocket_launch_outlined, group: 'Actions', shortcut: '⌘R', onSelected: () {}),
          DsCommandItem(id: 'invite', label: 'Invite team member', subtitle: 'Send workspace invitation', icon: Icons.person_add_outlined, group: 'Actions', shortcut: '⌘I', onSelected: () {}),
          DsCommandItem(id: 'overview', label: 'Go to Overview', icon: Icons.dashboard_outlined, group: 'Navigation', shortcut: 'G O', onSelected: () {}),
          DsCommandItem(id: 'settings', label: 'Go to Settings', icon: Icons.settings_outlined, group: 'Navigation', shortcut: 'G S', onSelected: () {}),
        ];
        return _frame(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: DsButton(
                    label: 'Open Command Palette (⌘K)',
                    onPressed: () => showDsCommandPalette(context, items: commands),
                  ),
                ),
                const SizedBox(height: 16),
                DsCommandPalette(items: commands),
                const SizedBox(height: 24),
                const DsSurfaceCard(
                  child: DsTimeline(
                    items: [
                      DsTimelineItem(
                        title: 'Production deploy succeeded',
                        timestamp: '2 mins ago',
                        description: 'Published 4 Flutter Widgetbooks and verified SHA-256 live.',
                        tone: DsTone.success,
                        icon: Icons.check,
                      ),
                      DsTimelineItem(
                        title: 'WebAssembly dry-run passed',
                        timestamp: '14 mins ago',
                        description: 'Zero dart:html warnings across all 8 packages.',
                        tone: DsTone.info,
                        icon: Icons.bolt,
                      ),
                      DsTimelineItem(
                        title: 'Quota threshold warning',
                        timestamp: 'Yesterday',
                        description: 'Build minutes reached 80% of monthly allocation.',
                        tone: DsTone.warning,
                        icon: Icons.warning_amber_rounded,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    ],
  ),
  WidgetbookComponent(
    name: 'Navigation Chrome',
    useCases: [
      _case('DsSideNav expandable submenu', (context) => _viewport(const _SideNavSubmenuDemo())),
      _case(
        'DsSideNav rail submenu: expand inline',
        (context) => _viewport(
          const _SideNavSubmenuDemo(railSubmenuBehavior: DsRailSubmenuBehavior.expandInline),
        ),
      ),
      _case('DsTopBar, DsSideNav & DsFooter', (context) {
        return _frame(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: SizedBox(
              height: 360,
              child: ClipRRect(
                borderRadius: DsPaint.of(context).shape,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: DsPaint.of(context).colors.border),
                    borderRadius: DsPaint.of(context).shape,
                  ),
                  child: Column(
                    children: [
                      DsTopBar(
                        breadcrumb: 'Teknolab / Production',
                        title: 'Workspace Console',
                        actions: [
                          DsIconButton(icon: Icons.notifications_none, tooltip: 'Alerts', onPressed: () {}),
                          const DsAvatar(initials: 'LM', size: DsAvatarSize.sm),
                        ],
                      ),
                      Expanded(
                        child: Row(
                          children: [
                            DsSideNav(
                              selectedId: 'overview',
                              items: const [
                                DsNavItem(id: 'overview', label: 'Overview', icon: Icons.dashboard_outlined, section: 'Workspace'),
                                DsNavItem(id: 'deployments', label: 'Deployments', icon: Icons.rocket_launch_outlined, badge: '3', section: 'Workspace'),
                                DsNavItem(id: 'settings', label: 'Settings', icon: Icons.settings_outlined, section: 'System'),
                              ],
                              onSelected: (_) {},
                            ),
                            Expanded(
                              child: ColoredBox(
                                color: DsPaint.of(context).colors.canvas,
                                child: const Center(child: Text('Workspace canvas')),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const DsFooter(
                        text: 'TeknolabIO Design System v0.1',
                        status: DsStatusChip(label: 'All systems operational', tone: DsTone.success),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    ],
  ),
];

List<WidgetbookComponent> buildFoundationChartMediaComponents() => [
  WidgetbookComponent(
    name: 'Charts',
    useCases: [
      _case('Line, Vertical Bar, Horizontal Bar & Donut', (context) {
        final paint = DsPaint.of(context);
        return _frame(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DsSurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Monthly Recurring Revenue', style: TextStyle(color: paint.colors.ink, fontWeight: FontWeight.w700, fontSize: 15)),
                      const SizedBox(height: 2),
                      Text('Last 6 months across active workspaces', style: TextStyle(color: paint.colors.muted, fontSize: 12.5)),
                      const SizedBox(height: 16),
                      const DsLineChart(
                        points: [
                          DsLinePoint(0, 28),
                          DsLinePoint(1, 34),
                          DsLinePoint(2, 31),
                          DsLinePoint(3, 44),
                          DsLinePoint(4, 49),
                          DsLinePoint(5, 58),
                        ],
                        xLabels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
                        valuePrefix: r'$',
                        valueSuffix: 'k',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                DsSurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Weekly Deployments', style: TextStyle(color: paint.colors.ink, fontWeight: FontWeight.w700, fontSize: 15)),
                      const SizedBox(height: 2),
                      Text('Production releases per weekday', style: TextStyle(color: paint.colors.muted, fontSize: 12.5)),
                      const SizedBox(height: 16),
                      const DsBarChart(
                        data: [
                          DsBarDatum(label: 'Mon', value: 14),
                          DsBarDatum(label: 'Tue', value: 26),
                          DsBarDatum(label: 'Wed', value: 19),
                          DsBarDatum(label: 'Thu', value: 34),
                          DsBarDatum(label: 'Fri', value: 28),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                DsSurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Active Sessions by Platform', style: TextStyle(color: paint.colors.ink, fontWeight: FontWeight.w700, fontSize: 15)),
                      const SizedBox(height: 14),
                      const DsBarChart(
                        orientation: DsBarOrientation.horizontal,
                        height: 132,
                        valueSuffix: '%',
                        data: [
                          DsBarDatum(label: 'Web', value: 54),
                          DsBarDatum(label: 'Mobile', value: 31),
                          DsBarDatum(label: 'Desktop', value: 15),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const DsSurfaceCard(
                  child: Center(
                    child: DsDonutChart(
                      centerLabel: '64%',
                      centerSubtitle: 'Completed',
                      slices: [
                        DsDonutSlice(label: 'Shipped', value: 64, tone: DsTone.primary),
                        DsDonutSlice(label: 'In Review', value: 22, tone: DsTone.secondary),
                        DsDonutSlice(label: 'Queued', value: 14, tone: DsTone.warning),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    ],
  ),
  WidgetbookComponent(
    name: 'DsCarousel',
    useCases: [
      _case('Feature showcase slides', (context) {
        return _frame(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: DsCarousel(
              height: 256,
              children: [
                _CarouselSlideCard(
                  badge: 'RELEASE 2.4',
                  badgeTone: DsTone.primary,
                  icon: Icons.auto_awesome_outlined,
                  title: 'Unified Multi-Tier Design System',
                  description:
                      'Ship consistent interfaces across Web, iOS, Android, and Desktop with shared tokens and WCAG high-contrast support.',
                  metricLabel: '4 Flutter tiers',
                  ctaLabel: 'Explore tokens',
                ),
                _CarouselSlideCard(
                  badge: 'PERFORMANCE',
                  badgeTone: DsTone.success,
                  icon: Icons.speed_outlined,
                  title: 'WebAssembly Ready Out of the Box',
                  description:
                      'Zero legacy dart:html imports. Built with package:web and dart:js_interop for fast, silky-smooth Wasm deployments.',
                  metricLabel: '60 fps rendering',
                  ctaLabel: 'View benchmarks',
                ),
                _CarouselSlideCard(
                  badge: 'GOVERNANCE',
                  badgeTone: DsTone.info,
                  icon: Icons.hub_outlined,
                  title: 'Live MCP Catalog Discovery',
                  description:
                      'Connect coding assistants directly to the TeknolabIO MCP endpoint to query components, tokens, and templates in real time.',
                  metricLabel: '40+ components',
                  ctaLabel: 'Connect MCP',
                ),
              ],
            ),
          ),
        );
      }),
    ],
  ),
];

List<WidgetbookComponent> buildFoundationTemplateComponents() => [
  WidgetbookComponent(
    name: 'DsAppShell',
    useCases: [
      _case('Responsive SaaS shell', (context) => _viewport(const _AppShellDemo())),
    ],
  ),
  WidgetbookComponent(
    name: 'DsHubTemplate',
    useCases: [
      _case('Executive KPI dashboard', (context) => _viewport(const _HubTemplateDemo())),
    ],
  ),
  WidgetbookComponent(
    name: 'DsAuthTemplate',
    useCases: [
      _case('Sign-in card', (context) => _viewport(const _AuthTemplateDemo())),
    ],
  ),
  WidgetbookComponent(
    name: 'DsOnboardingTemplate',
    useCases: [
      _case('Multi-step onboarding with stepper', (context) => _viewport(const _OnboardingTemplateDemo())),
    ],
  ),
  WidgetbookComponent(
    name: 'DsSectionTemplate',
    useCases: [
      _case('Admin CRUD section', (context) => _viewport(const _SectionTemplateDemo())),
    ],
  ),
  WidgetbookComponent(
    name: 'DsSettingsTemplate',
    useCases: [
      _case('Sectioned settings & preferences', (context) => _viewport(const _SettingsTemplateDemo())),
      _case('Embedded in DsSectionTemplate (Setup / Parameters)', (context) => _viewport(const _EmbeddedSettingsDemo())),
      _case('Use default vs Customized (disabled inherited fields)', (context) => _viewport(const _UseDefaultSettingsDemo())),
    ],
  ),
  WidgetbookComponent(
    name: 'DsDetailTemplate',
    useCases: [
      _case('Entity detail with metadata & timeline', (context) => _viewport(const _DetailTemplateDemo())),
    ],
  ),
];

class _CarouselSlideCard extends StatelessWidget {
  const _CarouselSlideCard({
    required this.badge,
    required this.badgeTone,
    required this.icon,
    required this.title,
    required this.description,
    required this.metricLabel,
    required this.ctaLabel,
  });

  final String badge;
  final DsTone badgeTone;
  final IconData icon;
  final String title;
  final String description;
  final String metricLabel;
  final String ctaLabel;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final accent = paint.tone(badgeTone);
    return Container(
      padding: const EdgeInsets.fromLTRB(64, 24, 64, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: paint.colors.isDark ? 0.16 : 0.08),
            paint.colors.surface,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              DsIconBadge(icon: icon, tone: badgeTone, size: 34),
              const SizedBox(width: 10),
              DsStatusChip(label: badge, tone: badgeTone),
              const Spacer(),
              Text(
                metricLabel,
                style: TextStyle(
                  color: paint.colors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: paint.colors.ink,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: paint.colors.muted,
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                ctaLabel,
                style: TextStyle(
                  color: accent,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.arrow_forward, size: 15, color: accent),
            ],
          ),
        ],
      ),
    );
  }
}

class _AppShellDemo extends StatefulWidget {
  const _AppShellDemo();
  @override
  State<_AppShellDemo> createState() => _AppShellDemoState();
}

class _AppShellDemoState extends State<_AppShellDemo> {
  String _selected = 'overview';

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return DsAppShell(
      breadcrumb: 'Teknolab / Production',
      title: 'Workspace Overview',
      selectedNavId: _selected,
      onNavSelected: (id) => setState(() => _selected = id),
      brandHeader: _brandBadge(context, label: 'Teknolab'),
      sideNavFooter: Row(
        children: [
          const DsAvatar(initials: 'LM', size: DsAvatarSize.sm, tone: DsTone.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Leandro Sales', overflow: TextOverflow.ellipsis, style: TextStyle(color: paint.colors.ink, fontSize: 13, fontWeight: FontWeight.w600)),
                Text('Owner · Pro plan', overflow: TextOverflow.ellipsis, style: TextStyle(color: paint.colors.muted, fontSize: 11.5)),
              ],
            ),
          ),
        ],
      ),
      navItems: const [
        DsNavItem(id: 'overview', label: 'Overview', icon: Icons.dashboard_outlined, section: 'Workspace'),
        DsNavItem(id: 'projects', label: 'Projects', icon: Icons.folder_outlined, badge: '12', section: 'Workspace'),
        DsNavItem(id: 'releases', label: 'Releases', icon: Icons.rocket_launch_outlined, badge: '3', section: 'Workspace'),
        DsNavItem(id: 'members', label: 'Team & Roles', icon: Icons.group_outlined, section: 'Organization'),
        DsNavItem(id: 'billing', label: 'Billing', icon: Icons.credit_card_outlined, section: 'Organization'),
        DsNavItem(id: 'settings', label: 'Settings', icon: Icons.settings_outlined, section: 'Organization'),
      ],
      actions: [
        DsIconButton(icon: Icons.notifications_none, tooltip: 'Notifications', onPressed: () {}),
        DsButton(label: 'New deploy', onPressed: () {}),
      ],
      footer: const DsFooter(
        text: '© 2026 TeknolabIO · v2.4.0',
        status: DsStatusChip(label: 'Healthy', tone: DsTone.success),
      ),
      body: const _HubTemplateDemo(),
    );
  }
}

class _HubTemplateDemo extends StatelessWidget {
  const _HubTemplateDemo();

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return DsHubTemplate(
      eyebrow: 'Workspace analytics',
      title: 'Executive Overview',
      subtitle: 'Real-time operational health, revenue growth, and release velocity.',
      actions: [
        DsButton(label: 'Export CSV', variant: DsButtonVariant.outline, onPressed: () {}),
        DsButton(label: 'New release', onPressed: () {}),
      ],
      metrics: const [
        DsMetricCard(label: 'Monthly Revenue', value: r'$58.4k', delta: '+18.4% MoM', icon: Icons.trending_up, tone: DsTone.success),
        DsMetricCard(label: 'Active Workspaces', value: '1,284', delta: '+12.1%', icon: Icons.workspaces_outlined, tone: DsTone.primary),
        DsMetricCard(label: 'Avg. Latency', value: '42 ms', delta: '-6 ms', icon: Icons.bolt_outlined, tone: DsTone.info),
        DsMetricCard(label: 'Open Incidents', value: '2', delta: '1 critical', icon: Icons.warning_amber_rounded, tone: DsTone.warning),
      ],
      body: DsSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Revenue Trajectory', style: TextStyle(color: paint.colors.ink, fontSize: 16, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text('Net recurring revenue across all tiers', style: TextStyle(color: paint.colors.muted, fontSize: 12.5)),
                    ],
                  ),
                ),
                const DsStatusChip(label: '+18.4%', tone: DsTone.success),
              ],
            ),
            const SizedBox(height: 18),
            const DsLineChart(
              height: 230,
              points: [
                DsLinePoint(0, 28),
                DsLinePoint(1, 34),
                DsLinePoint(2, 31),
                DsLinePoint(3, 44),
                DsLinePoint(4, 49),
                DsLinePoint(5, 58),
              ],
              valuePrefix: r'$',
              valueSuffix: 'k',
            ),
          ],
        ),
      ),
      secondaryBody: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DsModuleCard(
            title: 'Production Pipeline',
            subtitle: 'us-east-1 · 4 Widgetbooks',
            icon: Icons.rocket_launch_outlined,
            status: 'Healthy',
            statusTone: DsTone.success,
            onAction: () {},
          ),
          const SizedBox(height: 12),
          DsModuleCard(
            title: 'MCP Catalog Endpoint',
            subtitle: '99.98% uptime (30d)',
            icon: Icons.hub_outlined,
            status: 'Live',
            statusTone: DsTone.info,
            onAction: () {},
          ),
          const SizedBox(height: 12),
          const DsAlert(
            title: 'Wasm build verified',
            description: 'All 4 Flutter tiers compile cleanly to WebAssembly.',
            tone: DsTone.success,
          ),
        ],
      ),
    );
  }
}

class _AuthTemplateDemo extends StatelessWidget {
  const _AuthTemplateDemo();

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return DsAuthTemplate(
      brandMark: _brandBadge(context, label: 'Teknolab'),
      eyebrow: 'Workspace access',
      title: 'Welcome back',
      subtitle: 'Sign in with your workspace email or single sign-on to continue.',
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("Don't have an account?", style: TextStyle(color: paint.colors.muted, fontSize: 13)),
          const SizedBox(width: 6),
          Text('Request access', style: TextStyle(color: paint.colors.primary, fontSize: 13, fontWeight: FontWeight.w700)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const DsCatalogTextField(label: 'Work email', hint: 'you@teknolab.io'),
          const SizedBox(height: 14),
          const DsCatalogTextField(label: 'Password', hint: '••••••••••••', obscureText: true),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: DsCheckbox(value: true, label: 'Remember this device', onChanged: (_) {})),
              Text('Forgot?', style: TextStyle(color: paint.colors.primary, fontSize: 12.5, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 18),
          DsButton(label: 'Sign in to workspace', onPressed: () {}),
          const SizedBox(height: 18),
          const DsDivider(label: 'or continue with'),
          const SizedBox(height: 16),
          DsButton(label: 'Continue with GitHub SSO', variant: DsButtonVariant.outline, onPressed: () {}),
        ],
      ),
    );
  }
}

class _OnboardingTemplateDemo extends StatefulWidget {
  const _OnboardingTemplateDemo();
  @override
  State<_OnboardingTemplateDemo> createState() => _OnboardingTemplateDemoState();
}

class _OnboardingTemplateDemoState extends State<_OnboardingTemplateDemo> {
  int _step = 1;
  String? _tier = 'shadcn';
  bool _wasm = true;
  bool _highContrast = true;

  static const _steps = ['Workspace', 'Design Tier', 'Review'];

  @override
  Widget build(BuildContext context) {
    final titles = [
      ('Create your workspace', 'Give your product team a shared home for tokens and templates.'),
      ('Choose your visual tier', 'Pick the default Flutter design language for your application.'),
      ('Ready to launch', 'Confirm your settings and generate the starter repository.'),
    ];

    Widget content;
    if (_step == 0) {
      content = const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DsCatalogTextField(label: 'Workspace name', hint: 'Acme Cloud Console'),
          SizedBox(height: 14),
          DsCatalogTextField(label: 'Primary domain', hint: 'app.acme.io', helper: 'Used for SSO callbacks and preview links'),
        ],
      );
    } else if (_step == 1) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DsRadioGroup<String>(
            groupValue: _tier,
            onChanged: (v) => setState(() => _tier = v),
            options: const [
              DsRadioOption(value: 'shadcn', label: 'ds_shadcn — Minimalist crisp SaaS (Default)'),
              DsRadioOption(value: 'starter', label: 'ds_starter — Clean balanced multiplatform'),
              DsRadioOption(value: 'mix', label: 'ds_mix — Expressive composable styling'),
              DsRadioOption(value: 'material', label: 'ds_material — Material 3 enterprise presets'),
            ],
          ),
          const SizedBox(height: 14),
          DsSwitch(value: _wasm, label: 'Enable Flutter WebAssembly target', onChanged: (v) => setState(() => _wasm = v)),
          DsSwitch(value: _highContrast, label: 'Include WCAG high-contrast tokens', onChanged: (v) => setState(() => _highContrast = v)),
        ],
      );
    } else {
      content = const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DsAlert(
            title: 'Everything is configured',
            description: 'Your workspace, tier tokens, and Widgetbook catalog are ready to scaffold.',
            tone: DsTone.success,
          ),
          SizedBox(height: 14),
          DsModuleCard(
            title: 'Selected Tier: ds_shadcn',
            subtitle: 'WebAssembly + High-contrast tokens enabled',
            icon: Icons.check_circle_outline,
            status: 'Ready',
            statusTone: DsTone.success,
          ),
        ],
      );
    }

    return DsOnboardingTemplate(
      brandMark: _brandBadge(context, label: 'Teknolab Setup'),
      steps: _steps,
      currentStep: _step,
      title: titles[_step].$1,
      subtitle: titles[_step].$2,
      onBack: _step > 0 ? () => setState(() => _step--) : null,
      onSkip: _step < _steps.length - 1 ? () => setState(() => _step = _steps.length - 1) : null,
      onContinue: () => setState(() => _step = (_step + 1) % _steps.length),
      child: content,
    );
  }
}

class _SectionTemplateDemo extends StatefulWidget {
  const _SectionTemplateDemo();
  @override
  State<_SectionTemplateDemo> createState() => _SectionTemplateDemoState();
}

class _SectionTemplateDemoState extends State<_SectionTemplateDemo> {
  String _tab = 'all';
  final Set<String> _filters = {'Active'};
  int _page = 1;
  bool _asc = true;

  @override
  Widget build(BuildContext context) {
    return DsSectionTemplate(
      breadcrumb: 'Workspace / Organization / Team',
      title: 'Team Members',
      subtitle: 'Manage workspace roles, permissions, and pending invitations.',
      wrapInCard: false,
      actions: [
        DsButton(label: 'Export', variant: DsButtonVariant.outline, onPressed: () {}),
        DsButton(label: 'Invite member', onPressed: () {}),
      ],
      toolbar: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DsTabs(
            selectedId: _tab,
            onSelected: (id) => setState(() => _tab = id),
            tabs: const [
              DsTabItem(id: 'all', label: 'All members (24)'),
              DsTabItem(id: 'admins', label: 'Admins (4)'),
              DsTabItem(id: 'pending', label: 'Pending invites (2)'),
            ],
          ),
          const SizedBox(height: 14),
          DsFilterBar(
            searchHint: 'Filter by name or email…',
            filters: const ['Active', 'Invited', 'Owner', 'Reviewer'],
            selectedFilters: _filters,
            onFilterToggled: (f) => setState(() {
              if (!_filters.add(f)) _filters.remove(f);
            }),
            onClear: () => setState(_filters.clear),
          ),
        ],
      ),
      child: DsCatalogTable(
        columns: const [
          DsTableColumn(label: 'Member'),
          DsTableColumn(label: 'Role'),
          DsTableColumn(label: 'Status', sortable: false),
          DsTableColumn(label: 'Last Active'),
        ],
        rows: const [
          [
            Row(mainAxisSize: MainAxisSize.min, children: [DsAvatar(initials: 'LM', size: DsAvatarSize.sm), SizedBox(width: 10), Text('Leandro Sales')]),
            Text('Owner'),
            DsStatusChip(label: 'Active', tone: DsTone.success),
            Text('2 mins ago'),
          ],
          [
            Row(mainAxisSize: MainAxisSize.min, children: [DsAvatar(initials: 'AC', size: DsAvatarSize.sm, tone: DsTone.secondary), SizedBox(width: 10), Text('Ana Costa')]),
            Text('Design Lead'),
            DsStatusChip(label: 'Active', tone: DsTone.success),
            Text('18 mins ago'),
          ],
          [
            Row(mainAxisSize: MainAxisSize.min, children: [DsAvatar(initials: 'RM', size: DsAvatarSize.sm, tone: DsTone.info), SizedBox(width: 10), Text('Rafael Mendes')]),
            Text('Engineer'),
            DsStatusChip(label: 'Invited', tone: DsTone.warning),
            Text('Yesterday'),
          ],
        ],
        sortColumnIndex: 0,
        sortAscending: _asc,
        onSort: (_, asc) => setState(() => _asc = asc),
        page: _page,
        pageCount: 3,
        totalCount: 24,
        onPageChanged: (p) => setState(() => _page = p),
      ),
    );
  }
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
    return SizedBox(
      width: 340,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DsLabel(text: 'Workspace preferences', requiredField: true),
          const SizedBox(height: 8),
          DsCheckbox(value: _checked, label: 'Remember me', onChanged: (value) => setState(() => _checked = value ?? false)),
          DsRadio<String>(value: 'a', groupValue: _choice, label: 'Option A', onChanged: (value) => setState(() => _choice = value ?? 'a')),
          DsRadio<String>(value: 'b', groupValue: _choice, label: 'Option B', onChanged: (value) => setState(() => _choice = value ?? 'b')),
          const SizedBox(height: 8),
          const DsDivider(label: 'Notifications'),
          const SizedBox(height: 8),
          DsSwitch(value: _on, label: 'Email alerts', onChanged: (value) => setState(() => _on = value)),
        ],
      ),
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
  String _density = 'cozy';
  int _seats = 3;
  List<DsPickedFile> _files = const [];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 380,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const DsCatalogTextField(label: 'Name', hint: 'Ada Lovelace', helper: 'Shown on invoices'),
          const SizedBox(height: 12),
          const DsCatalogTextField(label: 'Email', variant: DsFieldVariant.filled, errorText: 'Enter a valid email'),
          const SizedBox(height: 12),
          DsSelect<String>(
            label: 'Plan',
            value: _plan,
            onChanged: (value) => setState(() => _plan = value),
            items: const [
              DsSelectItem(value: 'starter', label: 'Starter'),
              DsSelectItem(value: 'pro', label: 'Pro'),
              DsSelectItem(value: 'enterprise', label: 'Enterprise'),
            ],
          ),
          const SizedBox(height: 12),
          DsRadioGroup<String>(
            groupValue: _role,
            onChanged: (value) => setState(() => _role = value),
            options: const [
              DsRadioOption(value: 'admin', label: 'Admin'),
              DsRadioOption(value: 'viewer', label: 'Viewer'),
            ],
          ),
          const SizedBox(height: 12),
          DsSegmentedControl<String>(
            value: _density,
            onChanged: (value) => setState(() => _density = value),
            segments: const [
              DsSegment(value: 'compact', label: 'Compact'),
              DsSegment(value: 'cozy', label: 'Cozy'),
            ],
          ),
          const SizedBox(height: 12),
          DsQuantityStepper(value: _seats, min: 1, max: 20, onChanged: (value) => setState(() => _seats = value)),
          const SizedBox(height: 12),
          DsFileDrop(
            files: _files,
            onFilesChanged: (picked) => setState(() => _files = picked),
          ),
        ],
      ),
    );
  }
}

class _NavMoleculesDemo extends StatefulWidget {
  const _NavMoleculesDemo();
  @override
  State<_NavMoleculesDemo> createState() => _NavMoleculesDemoState();
}

class _NavMoleculesDemoState extends State<_NavMoleculesDemo> {
  String _tab = 'overview';
  final Set<String> _filters = {'Active'};
  int _page = 2;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 560,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DsTabs(
            selectedId: _tab,
            onSelected: (value) => setState(() => _tab = value),
            tabs: const [
              DsTabItem(id: 'overview', label: 'Overview'),
              DsTabItem(id: 'activity', label: 'Activity'),
              DsTabItem(id: 'settings', label: 'Settings'),
            ],
          ),
          const SizedBox(height: 16),
          DsFilterBar(
            filters: const ['Active', 'Draft', 'Archived'],
            selectedFilters: _filters,
            onFilterToggled: (filter) => setState(() {
              if (!_filters.add(filter)) _filters.remove(filter);
            }),
            onClear: () => setState(_filters.clear),
          ),
          const SizedBox(height: 16),
          DsPagination(
            page: _page,
            pageCount: 6,
            totalCount: 54,
            onPageChanged: (page) => setState(() => _page = page),
          ),
          const SizedBox(height: 20),
          const DsStepper(steps: ['Account', 'Workspace', 'Review'], currentIndex: 1),
          const SizedBox(height: 20),
          const DsAccordion(
            items: [
              DsAccordionItem(
                title: 'Tokens & Themes',
                subtitle: 'Light, dark and WCAG high contrast',
                child: Text('Every tier resolves colors through BrandConfig.resolveColors.'),
              ),
              DsAccordionItem(
                title: 'Multiplatform & Wasm',
                subtitle: 'Web, iOS, Android, macOS, Linux, Windows',
                child: Text('Zero dart:html dependencies; compiles cleanly to WebAssembly.'),
              ),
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
      width: 520,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const DsMetricCard(label: 'Revenue', value: r'R$ 48k', delta: '+8.4%', icon: Icons.trending_up, tone: DsTone.success),
          const SizedBox(height: 12),
          DsModuleCard(
            title: 'Deployments',
            subtitle: 'Last deploy 12 minutes ago',
            icon: Icons.rocket_launch_outlined,
            status: 'Ready',
            statusTone: DsTone.success,
            actionLabel: 'Open',
            onAction: () => showDsToast(context, message: 'Opening deployments', tone: DsTone.info),
          ),
          const SizedBox(height: 12),
          DsChartLegend(
            items: [
              DsChartLegendItem(label: 'Web (54%)', color: DsPaint.of(context).colors.primary),
              DsChartLegendItem(label: 'Mobile (31%)', color: DsPaint.of(context).colors.secondary),
              DsChartLegendItem(label: 'Desktop (15%)', color: DsPaint.of(context).colors.info),
            ],
          ),
        ],
      ),
    );
  }
}

class _OverlaysDemo extends StatelessWidget {
  const _OverlaysDemo();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        DsButton(
          label: 'Open modal',
          onPressed: () => showDsModal(
            context,
            title: 'Create project',
            builder: (context) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const DsCatalogTextField(label: 'Project name', hint: 'Supercash Admin'),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    DsButton(label: 'Cancel', variant: DsButtonVariant.ghost, onPressed: () => Navigator.of(context).pop()),
                    const SizedBox(width: 8),
                    DsButton(label: 'Create', onPressed: () => Navigator.of(context).pop()),
                  ],
                ),
              ],
            ),
          ),
        ),
        DsButton(
          label: 'Open sheet',
          variant: DsButtonVariant.outline,
          onPressed: () => showDsModal(
            context,
            title: 'Quick filters',
            placement: DsModalPlacement.sheet,
            builder: (context) => const Text('Apply date, status, and owner filters.'),
          ),
        ),
        DsButton(
          label: 'Open drawer',
          variant: DsButtonVariant.secondary,
          onPressed: () => showDsDrawer(
            context,
            title: 'Deployment details',
            subtitle: 'prod-us-east-1 · commit 1a76fec',
            builder: (context) => const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DsAlert(title: 'Build succeeded', description: 'All 8 packages passed analyze and test.', tone: DsTone.success),
                SizedBox(height: 16),
                DsCatalogTextField(label: 'Release notes', hint: 'Optional summary for teammates'),
              ],
            ),
            actions: [
              DsButton(label: 'Close', variant: DsButtonVariant.outline, onPressed: () => Navigator.of(context).pop()),
              DsButton(label: 'Promote', onPressed: () => Navigator.of(context).pop()),
            ],
          ),
        ),
        DsButton(
          label: 'Confirm destructive',
          variant: DsButtonVariant.destructive,
          onPressed: () => showDsConfirmDialog(
            context,
            title: 'Delete workspace?',
            message: 'This action cannot be undone and removes all preview environments.',
            destructive: true,
          ),
        ),
        DsMenu(
          items: [
            DsMenuItem(label: 'Edit', icon: Icons.edit_outlined, shortcut: 'E', onSelected: () {}),
            DsMenuItem(label: 'Duplicate', icon: Icons.copy_outlined, shortcut: 'D', onSelected: () {}),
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
    final now = DateTime.now();
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DsCatalogTable(
            columns: const [
              DsTableColumn(label: 'Project'),
              DsTableColumn(label: 'Owner'),
              DsTableColumn(label: 'Status', sortable: false),
              DsTableColumn(label: 'Updated'),
            ],
            rows: const [
              [Text('Supercash Web'), Text('Leandro'), DsStatusChip(label: 'Active', tone: DsTone.success), Text('2m ago')],
              [Text('Enlive Admin'), Text('Ana'), DsStatusChip(label: 'Active', tone: DsTone.success), Text('1h ago')],
              [Text('GovBR Bridge'), Text('Rafael'), DsStatusChip(label: 'Paused', tone: DsTone.warning), Text('3d ago')],
            ],
            sortColumnIndex: 0,
            sortAscending: _asc,
            onSort: (_, ascending) => setState(() => _asc = ascending),
            page: _page,
            pageCount: 3,
            totalCount: 12,
            onPageChanged: (page) => setState(() => _page = page),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: [
              DsDateTimePicker(initialDate: now),
              DsDateTimePicker(
                mode: DsDateTimeMode.range,
                initialRange: DsDateTimeRange(
                  start: DateTime(now.year, now.month, 8),
                  end: DateTime(now.year, now.month, 16),
                ),
              ),
              const DsDateTimePicker(mode: DsDateTimeMode.time),
            ],
          ),
        ],
      ),
    );
  }
}


class _SettingsTemplateDemo extends StatefulWidget {
  const _SettingsTemplateDemo();
  @override
  State<_SettingsTemplateDemo> createState() => _SettingsTemplateDemoState();
}

class _SettingsTemplateDemoState extends State<_SettingsTemplateDemo> {
  String _section = 'general';
  bool _wasm = true;
  bool _alerts = true;
  String? _region = 'us-east-1';

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return DsSettingsTemplate(
      title: 'Workspace Settings',
      subtitle: 'Configure workspace defaults, deployment targets, and security policies.',
      selectedSectionId: _section,
      onSectionSelected: (id) => setState(() => _section = id),
      onDiscard: () => showDsToast(context, message: 'Changes discarded', tone: DsTone.neutral),
      onSave: () => showDsToast(context, message: 'Settings saved', tone: DsTone.success),
      sections: [
        DsSettingsSection(
          id: 'general',
          label: 'General',
          icon: Icons.tune_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DsSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Workspace Identity', style: TextStyle(color: paint.colors.ink, fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 14),
                    const DsCatalogTextField(label: 'Workspace name', hint: 'Teknolab Production'),
                    const SizedBox(height: 14),
                    DsSelect<String>(
                      label: 'Primary AWS region',
                      value: _region,
                      onChanged: (v) => setState(() => _region = v),
                      items: const [
                        DsSelectItem(value: 'us-east-1', label: 'US East (N. Virginia)'),
                        DsSelectItem(value: 'sa-east-1', label: 'South America (São Paulo)'),
                        DsSelectItem(value: 'eu-west-1', label: 'Europe (Ireland)'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              DsSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Build & Notifications', style: TextStyle(color: paint.colors.ink, fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    DsSwitch(value: _wasm, label: 'Compile Flutter Web to WebAssembly', onChanged: (v) => setState(() => _wasm = v)),
                    DsSwitch(value: _alerts, label: 'Send deploy failure alerts', onChanged: (v) => setState(() => _alerts = v)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              DsAlert(
                title: 'Danger zone',
                description: 'Deleting this workspace permanently removes all environments and audit logs.',
                tone: DsTone.danger,
                action: DsButton(label: 'Delete workspace', variant: DsButtonVariant.destructive, onPressed: () {}),
              ),
            ],
          ),
        ),
        DsSettingsSection(
          id: 'security',
          label: 'Security & SSO',
          icon: Icons.shield_outlined,
          child: const DsSurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DsAlert(
                  title: 'SAML SSO is active',
                  description: 'All workspace members sign in through your identity provider.',
                  tone: DsTone.info,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailTemplateDemo extends StatelessWidget {
  const _DetailTemplateDemo();

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return DsDetailTemplate(
      breadcrumbs: [
        DsBreadcrumbItem(label: 'Workspace', icon: Icons.home_outlined, onTap: () {}),
        DsBreadcrumbItem(label: 'Releases', onTap: () {}),
        const DsBreadcrumbItem(label: 'v2.4.0'),
      ],
      title: 'Release v2.4.0',
      subtitle: 'Multi-tier Flutter Design System visual overhaul & Wasm parity',
      status: const DsStatusChip(label: 'Live in Production', tone: DsTone.success),
      actions: [
        DsButton(label: 'Rollback', variant: DsButtonVariant.outline, onPressed: () {}),
        DsButton(label: 'Promote to Edge', onPressed: () {}),
      ],
      metadata: const [
        DsDetailMetaItem(
          label: 'OWNER',
          value: Row(
            children: [
              DsAvatar(initials: 'LM', size: DsAvatarSize.sm),
              SizedBox(width: 8),
              Text('Leandro Sales'),
            ],
          ),
        ),
        DsDetailMetaItem(label: 'ENVIRONMENT', value: DsStatusChip(label: 'us-east-1', tone: DsTone.info)),
        DsDetailMetaItem(label: 'COMMIT', value: Text('1a76fec')),
        DsDetailMetaItem(label: 'TARGETS', value: Text('Web (Wasm), iOS, Android, Desktop')),
      ],
      body: DsSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Release Summary', style: TextStyle(color: paint.colors.ink, fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              'Unified all 4 Flutter tiers under a single 7-folder Atomic Design Widgetbook hierarchy, fixed font cache headers for MaterialIcons, and upgraded charts, carousel, and SaaS templates.',
              style: TextStyle(color: paint.colors.muted, fontSize: 13.5, height: 1.5),
            ),
            const SizedBox(height: 16),
            const DsProgressBar(value: 1.0, label: 'Rollout coverage (100%)', tone: DsTone.success),
          ],
        ),
      ),
      timeline: const [
        DsTimelineItem(
          title: 'CloudFront invalidation completed',
          timestamp: '2 mins ago',
          description: 'All edge POPs serving latest Widgetbook & showcase bundles.',
          tone: DsTone.success,
          icon: Icons.check,
        ),
        DsTimelineItem(
          title: 'Regression suite passed',
          timestamp: '9 mins ago',
          description: 'Desktop (1280×800) and mobile (390×844) layout checks verified.',
          tone: DsTone.info,
          icon: Icons.verified_outlined,
        ),
        DsTimelineItem(
          title: 'Release candidate tagged',
          timestamp: '24 mins ago',
          description: 'Triggered automated Wasm dry-run and gitleaks scan.',
          tone: DsTone.primary,
          icon: Icons.sell_outlined,
        ),
      ],
    );
  }
}

/// Demonstrates DsSideNav expandable submenus:
/// 1. "Network" groups related destinations.
/// 2. "Setup / MCP" exposes the page tabs as submenu options, with live
///    two-way sync between the submenu selection and DsTabs.
class _SideNavSubmenuDemo extends StatefulWidget {
  const _SideNavSubmenuDemo({this.railSubmenuBehavior = DsRailSubmenuBehavior.flyout});

  final DsRailSubmenuBehavior railSubmenuBehavior;

  @override
  State<_SideNavSubmenuDemo> createState() => _SideNavSubmenuDemoState();
}

class _SideNavSubmenuDemoState extends State<_SideNavSubmenuDemo> {
  static const _setupTabs = <DsTabItem>[
    DsTabItem(id: 'setup:overview', label: 'Overview', icon: Icons.dashboard_outlined),
    DsTabItem(id: 'setup:agents', label: 'Agents & CLI', icon: Icons.terminal_outlined),
    DsTabItem(id: 'setup:mcp', label: 'MCP servers', icon: Icons.hub_outlined),
    DsTabItem(id: 'setup:channels', label: 'Message channels', icon: Icons.forum_outlined),
  ];

  static const _items = <DsNavItem>[
    DsNavItem(id: 'overview', label: 'Overview', icon: Icons.space_dashboard_outlined, section: 'Portal'),
    DsNavItem(id: 'activities', label: 'Activities', icon: Icons.timeline_outlined, badge: '5', section: 'Portal'),
    DsNavItem(
      id: 'network',
      label: 'Network',
      icon: Icons.hub_outlined,
      section: 'Portal',
      children: [
        DsNavItem(id: 'nodes', label: 'Computers / Nodes', icon: Icons.computer_outlined, badge: '12'),
        DsNavItem(id: 'node-groups', label: 'Node groups', icon: Icons.workspaces_outlined),
        DsNavItem(id: 'machines', label: 'Machines', icon: Icons.dns_outlined),
      ],
    ),
    DsNavItem(id: 'bots', label: 'Bots', icon: Icons.smart_toy_outlined, section: 'Portal'),
    DsNavItem(
      id: 'setup',
      label: 'Setup / MCP',
      icon: Icons.settings_outlined,
      section: 'Configuration',
      children: [
        DsNavItem(id: 'setup:overview', label: 'Overview'),
        DsNavItem(id: 'setup:agents', label: 'Agents & CLI'),
        DsNavItem(id: 'setup:mcp', label: 'MCP servers'),
        DsNavItem(id: 'setup:channels', label: 'Message channels'),
      ],
    ),
    DsNavItem(id: 'webhooks', label: 'Webhooks', icon: Icons.webhook_outlined, section: 'Configuration'),
  ];

  String _selected = 'nodes';

  bool get _onSetup => _selected.startsWith('setup:');

  String _labelOf(String id) {
    String? search(List<DsNavItem> items) {
      for (final item in items) {
        if (item.id == id) return item.label;
        final nested = search(item.children);
        if (nested != null) return nested;
      }
      return null;
    }

    return search(_items) ?? id;
  }

  String? _parentOf(String id) {
    for (final item in _items) {
      if (item.children.any((child) => child.id == id)) return item.label;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final parent = _parentOf(_selected);
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;

        final content = ColoredBox(
          color: paint.colors.canvas,
          child: ListView(
            padding: EdgeInsets.all(compact ? 16 : 24),
            children: [
              if (_onSetup) ...[
                DsTabs(
                  tabs: _setupTabs,
                  selectedId: _selected,
                  onSelected: (id) => setState(() => _selected = id),
                ),
                const SizedBox(height: 16),
              ],
              DsSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _onSetup ? Icons.sync_alt : Icons.check_circle_outline,
                          size: 18,
                          color: paint.colors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _onSetup
                                ? 'Two-way sync: pick a submenu option or a tab'
                                : 'Selected destination',
                            style: TextStyle(color: paint.colors.ink, fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _onSetup
                          ? 'The "${_labelOf(_selected)}" tab is active. Selecting a tab here updates the "Setup / MCP" submenu, and selecting a submenu option switches this tab.'
                          : 'Showing "${_labelOf(_selected)}". Open "Setup / MCP" in the sidebar to see submenu options that mirror page tabs.',
                      style: TextStyle(color: paint.colors.muted, fontSize: 13, height: 1.45),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        DsStatusChip(label: 'selectedId: $_selected', tone: DsTone.primary),
                        if (parent != null) DsStatusChip(label: 'Group: $parent', tone: DsTone.neutral),
                      ],
                    ),
                    if (!_onSetup) ...[
                      const SizedBox(height: 14),
                      DsButton(
                        label: 'Open Setup / MCP',
                        icon: Icons.settings_outlined,
                        variant: DsButtonVariant.outline,
                        onPressed: () => setState(() => _selected = 'setup:overview'),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              DsSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Keyboard',
                      style: TextStyle(color: paint.colors.ink, fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tab focuses the menu. Up/Down move between visible entries, Right expands a group or enters it, Left collapses it or returns to the parent, Enter or Space activates.',
                      style: TextStyle(color: paint.colors.muted, fontSize: 13, height: 1.45),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

        return Column(
          children: [
            DsTopBar(
              breadcrumb: parent == null ? 'MyHarness / Portal' : 'MyHarness / Portal / $parent',
              title: _onSetup ? 'Setup / MCP' : _labelOf(_selected),
              leading: compact
                  ? DsIconButton(
                      icon: Icons.menu,
                      tooltip: 'Open navigation',
                      onPressed: () => showDsDrawer<void>(
                        context,
                        title: 'Navigation',
                        side: DsDrawerSide.left,
                        width: 280,
                        builder: (drawerContext) => DsSideNav(
                          items: _items,
                          selectedId: _selected,
                          onSelected: (id) {
                            setState(() => _selected = id);
                            Navigator.of(drawerContext).maybePop();
                          },
                        ),
                      ),
                    )
                  : null,
              actions: [
                DsIconButton(icon: Icons.notifications_none, tooltip: 'Notifications', onPressed: () {}),
              ],
            ),
            Expanded(
              child: compact
                  ? content
                  : DsSideNavPanel(
                      items: _items,
                      selectedId: _selected,
                      onSelected: (id) => setState(() => _selected = id),
                      railSubmenuBehavior: widget.railSubmenuBehavior,
                      header: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const DsAvatar(initials: 'MH', size: DsAvatarSize.sm, tone: DsTone.primary),
                          const SizedBox(width: 10),
                          Text(
                            'MyHarness',
                            style: TextStyle(color: paint.colors.ink, fontSize: 15, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      child: content,
                    ),
            ),
          ],
        );
      },
    );
  }
}

/// Small brand mark used to demonstrate button leading widgets.
class _BrandLogo extends StatelessWidget {
  const _BrandLogo({required this.letter, required this.color});

  final String letter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
      child: Text(
        letter,
        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800, height: 1),
      ),
    );
  }
}

class _EmbeddedSettingsDemo extends StatefulWidget {
  const _EmbeddedSettingsDemo();

  @override
  State<_EmbeddedSettingsDemo> createState() => _EmbeddedSettingsDemoState();
}

class _EmbeddedSettingsDemoState extends State<_EmbeddedSettingsDemo> {
  String _tab = 'parameters';
  String _section = 'runtime';
  bool _shortCircuit = true;
  bool _autoUpdate = false;
  String? _provider = 'bedrock';

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return DsSectionTemplate(
      breadcrumb: 'MyHarness / Setup',
      title: 'Setup',
      subtitle: 'Connect agents, review MCP endpoints and tune runtime parameters.',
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
          ? DsSurfaceCard(
              child: Text(
                '${_tab[0].toUpperCase()}${_tab.substring(1)} content',
                style: TextStyle(color: paint.colors.muted),
              ),
            )
          : DsSettingsTemplate(
              embedded: true,
              title: 'Parameters',
              selectedSectionId: _section,
              onSectionSelected: (id) => setState(() => _section = id),
              onDiscard: () => showDsToast(context, message: 'Changes discarded'),
              onSave: () => showDsToast(context, message: 'Parameters saved', tone: DsTone.success),
              sections: [
                DsSettingsSection(
                  id: 'runtime',
                  label: 'Runtime',
                  icon: Icons.memory_outlined,
                  child: DsSurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Runtime parameters', style: TextStyle(color: paint.colors.ink, fontSize: 15, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        DsSwitch(
                          value: _shortCircuit,
                          label: 'Skip CDK deploy when nothing changed',
                          onChanged: (v) => setState(() => _shortCircuit = v),
                        ),
                        DsSwitch(
                          value: _autoUpdate,
                          label: 'Update agent CLIs automatically',
                          onChanged: (v) => setState(() => _autoUpdate = v),
                        ),
                      ],
                    ),
                  ),
                ),
                DsSettingsSection(
                  id: 'models',
                  label: 'Model providers',
                  icon: Icons.smart_toy_outlined,
                  child: DsSurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Default provider', style: TextStyle(color: paint.colors.ink, fontSize: 15, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        DsSelect<String>(
                          label: 'Provider',
                          value: _provider,
                          onChanged: (v) => setState(() => _provider = v),
                          items: const [
                            DsSelectItem(value: 'bedrock', label: 'Amazon Bedrock'),
                            DsSelectItem(value: 'openai', label: 'OpenAI'),
                            DsSelectItem(value: 'local', label: 'Local model'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                DsSettingsSection(
                  id: 'limits',
                  label: 'Limits & quotas',
                  icon: Icons.speed_outlined,
                  child: const DsSurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DsCatalogTextField(label: 'Maximum concurrent nodes', hint: '8'),
                        SizedBox(height: 14),
                        DsCatalogTextField(label: 'Weekly usage reset (weekday)', hint: 'Monday'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _FieldStatesDemo extends StatelessWidget {
  const _FieldStatesDemo();

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    Widget heading(String text) => Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 12),
          child: Text(text, style: TextStyle(color: paint.colors.ink, fontSize: 15, fontWeight: FontWeight.w700)),
        );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 920),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading('DsCatalogTextField states'),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              SizedBox(width: 280, child: DsCatalogTextField(label: 'Default', controller: TextEditingController(text: 'Editable value'))),
              SizedBox(
                width: 280,
                child: DsCatalogTextField(
                  label: 'Node Group ID (read-only)',
                  controller: TextEditingController(text: 'ng-7f3a9c21'),
                  readOnly: true,
                  helper: 'Immutable. Select and copy the value.',
                ),
              ),
              SizedBox(
                width: 280,
                child: DsCatalogTextField(
                  label: 'Disabled',
                  controller: TextEditingController(text: 'Inherited value'),
                  enabled: false,
                  helper: 'Controlled by "Use default".',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DsCatalogTextField(
            label: 'Balancer prompt (multiline)',
            controller: TextEditingController(
              text: 'Route chat requests to the cheapest healthy node.\nPrefer nodes in the same region as the caller.\nFall back to the default group when every candidate is busy.',
            ),
            minLines: 3,
            maxLines: 6,
            helper: 'minLines: 3, maxLines: 6. Enter inserts a new line.',
          ),
          const SizedBox(height: 16),
          heading('DsTextField states'),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              SizedBox(width: 280, child: DsTextField(label: 'Default', controller: TextEditingController(text: 'Editable value'))),
              SizedBox(width: 280, child: DsTextField(label: 'Balancer ID (read-only)', controller: TextEditingController(text: 'bal-19d0e4'), readOnly: true)),
              SizedBox(width: 280, child: DsTextField(label: 'Disabled', controller: TextEditingController(text: 'Inherited value'), enabled: false)),
            ],
          ),
          const SizedBox(height: 12),
          DsTextField(
            label: 'Description (multiline)',
            controller: TextEditingController(text: 'First line of the description.\nSecond line.\nThird line.'),
            minLines: 3,
            maxLines: 5,
          ),
          const SizedBox(height: 16),
          heading('Other form controls, disabled'),
          Wrap(
            spacing: 24,
            runSpacing: 16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 240,
                child: DsSelect<String>(
                  label: 'Cache mode',
                  enabled: false,
                  value: 'writes',
                  onChanged: (_) {},
                  items: const [DsSelectItem(value: 'writes', label: 'writes'), DsSelectItem(value: 'full', label: 'full')],
                ),
              ),
              DsSwitch(value: true, label: 'Write back', enabled: false, onChanged: (_) {}),
              DsCheckbox(value: true, label: 'Pinned', enabled: false, onChanged: (_) {}),
              DsRadioGroup<String>(
                label: 'Source',
                enabled: false,
                groupValue: 'default',
                onChanged: (_) {},
                options: const [
                  DsRadioOption(value: 'default', label: 'Use default'),
                  DsRadioOption(value: 'custom', label: 'Customized'),
                ],
              ),
              DsSegmentedControl<String>(
                enabled: false,
                value: 'a',
                onChanged: (_) {},
                segments: const [DsSegment(value: 'a', label: 'Segment A'), DsSegment(value: 'b', label: 'Segment B')],
              ),
              DsQuantityStepper(value: 4, enabled: false, onChanged: (_) {}),
            ],
          ),
        ],
      ),
    );
  }
}

class _UseDefaultSettingsDemo extends StatefulWidget {
  const _UseDefaultSettingsDemo();

  @override
  State<_UseDefaultSettingsDemo> createState() => _UseDefaultSettingsDemoState();
}

class _UseDefaultSettingsDemoState extends State<_UseDefaultSettingsDemo> {
  String _section = 'customized';
  String _node = 'node-a';
  String _folder = 'workspace';
  String _mode = 'default';
  final _defaultCache = TextEditingController(text: '10G');
  final _defaultAge = TextEditingController(text: '1h');
  final _customCache = TextEditingController(text: '20G');
  final _customAge = TextEditingController(text: '30m');
  bool _defaultWriteBack = false;
  bool _customWriteBack = true;
  String? _defaultMode = 'writes';
  String? _customMode = 'full';

  @override
  void dispose() {
    _defaultCache.dispose();
    _defaultAge.dispose();
    _customCache.dispose();
    _customAge.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final knobMode = context.knobs.object.dropdown<String>(
      label: 'Mount parameters source',
      options: const ['From radio', 'Use default', 'Customized'],
      initialOption: 'From radio',
    );
    final mode = switch (knobMode) {
      'Use default' => 'default',
      'Customized' => 'custom',
      _ => _mode,
    };
    final customized = mode == 'custom';
    final cache = customized ? _customCache : _defaultCache;
    final age = customized ? _customAge : _defaultAge;
    return DsSectionTemplate(
      breadcrumb: 'My-Harness / Storage',
      title: 'Storage mount settings',
      subtitle: 'Default values apply to every node and folder unless customized.',
      wrapInCard: false,
      child: DsSettingsTemplate(
        embedded: true,
        title: 'Mount settings',
        selectedSectionId: _section,
        onSectionSelected: (id) => setState(() => _section = id),
        onSave: () => showDsToast(context, message: 'Mount settings saved', tone: DsTone.success),
        sections: [
          DsSettingsSection(
            id: 'default',
            label: 'Default mount settings',
            icon: Icons.tune_outlined,
            child: DsSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DsCatalogTextField(label: 'VFS cache max size', controller: _defaultCache),
                  const SizedBox(height: 14),
                  DsCatalogTextField(label: 'VFS cache max age', controller: _defaultAge),
                  const SizedBox(height: 14),
                  DsSelect<String>(
                    label: 'VFS cache mode',
                    value: _defaultMode,
                    onChanged: (v) => setState(() => _defaultMode = v),
                    items: const [
                      DsSelectItem(value: 'off', label: 'off'),
                      DsSelectItem(value: 'writes', label: 'writes'),
                      DsSelectItem(value: 'full', label: 'full'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  DsSwitch(value: _defaultWriteBack, label: 'VFS write back', onChanged: (v) => setState(() => _defaultWriteBack = v)),
                ],
              ),
            ),
          ),
          DsSettingsSection(
            id: 'customized',
            label: 'Customized mount settings',
            icon: Icons.dns_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DsSelect<String>(
                  label: 'Node',
                  value: _node,
                  onChanged: (v) => setState(() => _node = v ?? _node),
                  items: const [
                    DsSelectItem(value: 'node-a', label: 'asteroide-14'),
                    DsSelectItem(value: 'node-b', label: 'asteroide-16'),
                  ],
                ),
                const SizedBox(height: 14),
                DsTabs(
                  selectedId: _folder,
                  onSelected: (id) => setState(() => _folder = id),
                  tabs: const [
                    DsTabItem(id: 'user', label: 'user/'),
                    DsTabItem(id: 'workspace', label: 'Workspace'),
                    DsTabItem(id: 'backup', label: 'Backup'),
                    DsTabItem(id: 'public', label: 'Public'),
                  ],
                ),
                const SizedBox(height: 14),
                DsSurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Mount parameters', style: TextStyle(color: paint.colors.ink, fontSize: 15, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      DsRadioGroup<String>(
                        groupValue: mode,
                        onChanged: (v) => setState(() => _mode = v ?? _mode),
                        options: const [
                          DsRadioOption(value: 'default', label: 'Use default'),
                          DsRadioOption(value: 'custom', label: 'Customized'),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: DsTextField(label: 'VFS cache max size', controller: cache, enabled: customized)),
                          const SizedBox(width: 16),
                          Expanded(
                            child: DsSelect<String>(
                              label: 'VFS cache mode',
                              style: DsFieldStyle.outlined,
                              value: customized ? _customMode : _defaultMode,
                              enabled: customized,
                              onChanged: (v) => setState(() => _customMode = v),
                              items: const [
                                DsSelectItem(value: 'off', label: 'off'),
                                DsSelectItem(value: 'writes', label: 'writes'),
                                DsSelectItem(value: 'full', label: 'full'),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(child: DsTextField(label: 'VFS cache max age', controller: age, enabled: customized)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      DsSwitch(
                        value: customized ? _customWriteBack : _defaultWriteBack,
                        label: 'VFS write back',
                        enabled: customized,
                        onChanged: (v) => setState(() => _customWriteBack = v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OutlinedSelectDemo extends StatelessWidget {
  const _OutlinedSelectDemo();

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final style = context.knobs.object.dropdown<DsFieldStyle>(
      label: 'Select style',
      options: DsFieldStyle.values,
      initialOption: DsFieldStyle.outlined,
      labelBuilder: (s) => s.name,
    );
    final enabled = context.knobs.boolean(label: 'Enabled', initialValue: true);
    Widget heading(String text) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(text, style: TextStyle(color: paint.colors.ink, fontSize: 15, fontWeight: FontWeight.w700)),
        );
    Widget row(bool rowEnabled) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: DsTextField(
                label: 'VFS cache max size',
                controller: TextEditingController(text: '10G'),
                enabled: rowEnabled,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DsSelect<String>(
                label: 'VFS cache mode',
                style: style,
                enabled: rowEnabled,
                value: 'writes',
                onChanged: (_) {},
                items: const [
                  DsSelectItem(value: 'off', label: 'off'),
                  DsSelectItem(value: 'writes', label: 'writes'),
                  DsSelectItem(value: 'full', label: 'full'),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DsTextField(
                label: 'VFS cache max age',
                controller: TextEditingController(text: '1h'),
                enabled: rowEnabled,
              ),
            ),
          ],
        );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 960),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading('Enabled'),
          row(enabled),
          const SizedBox(height: 28),
          heading('Disabled'),
          row(false),
          const SizedBox(height: 28),
          heading('Outlined select with helper and error text'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: DsSelect<String>(
                  label: 'VFS cache mode',
                  style: DsFieldStyle.outlined,
                  value: 'writes',
                  onChanged: (_) {},
                  helper: 'Applies to this folder',
                  items: const [DsSelectItem(value: 'writes', label: 'writes')],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: DsSelect<String>(
                  label: 'VFS cache mode',
                  style: DsFieldStyle.outlined,
                  onChanged: (_) {},
                  errorText: 'Choose a cache mode',
                  items: const [DsSelectItem(value: 'writes', label: 'writes')],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: DsTextField(
                  label: 'VFS cache max age',
                  controller: TextEditingController(text: '1h'),
                  helper: 'Applies to this folder',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepperLabelPositionDemo extends StatelessWidget {
  const _StepperLabelPositionDemo();

  static const _long = [
    'Create your account',
    'Configure the workspace settings',
    'Review and finish onboarding',
  ];

  @override
  Widget build(BuildContext context) {
    final position = context.knobs.object.dropdown<DsStepLabelPosition>(
      label: 'Label position',
      options: DsStepLabelPosition.values,
      initialOption: DsStepLabelPosition.bottom,
      labelBuilder: (value) => value.name,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DsStepper(steps: _long, currentIndex: 1, labelPosition: position),
        const SizedBox(height: 32),
        SizedBox(
          width: 390,
          child: DsStepper(steps: _long, currentIndex: 1, labelPosition: position),
        ),
      ],
    );
  }
}

class _DatePickerLocaleDemo extends StatelessWidget {
  const _DatePickerLocaleDemo();

  static const _locales = <String, Locale>{
    'en_US': Locale('en', 'US'),
    'pt_BR': Locale('pt', 'BR'),
    'es_ES': Locale('es', 'ES'),
    'fr_FR': Locale('fr', 'FR'),
    'de_DE': Locale('de', 'DE'),
    'ja_JP': Locale('ja', 'JP'),
  };

  @override
  Widget build(BuildContext context) {
    final name = context.knobs.object.dropdown<String>(
      label: 'Locale',
      options: _locales.keys.toList(),
      initialOption: 'pt_BR',
    );
    final locale = _locales[name]!;
    final now = DateTime(2026, 3, 15);
    return DsLocaleScope(
      locale: locale,
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        alignment: WrapAlignment.center,
        children: [
          DsDateTimePicker(initialDate: now),
          DsDateTimePicker(
            mode: DsDateTimeMode.range,
            initialRange: DsDateTimeRange(
              start: DateTime(2026, 3, 8),
              end: DateTime(2026, 3, 16),
            ),
          ),
          const DsDateTimePicker(
            mode: DsDateTimeMode.time,
            initialTime: TimeOfDay(hour: 14, minute: 5),
          ),
        ],
      ),
    );
  }
}
