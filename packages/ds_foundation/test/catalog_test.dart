import 'package:ds_foundation/ds_foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(
  Widget child, {
  DsVisualLook look = DsVisualLook.shadcn,
  DsContrastMode contrast = DsContrastMode.normal,
  Brightness brightness = Brightness.dark,
}) {
  final theme = brightness == Brightness.dark
      ? BrandTheme.dark(const BrandConfig())
      : BrandTheme.light(const BrandConfig());
  return MaterialApp(
    theme: theme,
    home: DsCatalogScope(
      look: look,
      contrast: contrast,
      child: Scaffold(body: child),
    ),
  );
}

void main() {
  test('high contrast strengthens borders', () {
    const brand = BrandConfig();
    final normal = brand.resolveColors();
    final high = brand.resolveColors(contrast: DsContrastMode.high);
    expect(high.borderWidth, greaterThan(normal.borderWidth));
    expect(high.border, high.ink);
  });

  testWidgets('DsDateTimePicker renders real month/year and day numbers with zero escaped interpolations', (tester) async {
    await tester.pumpWidget(
      _host(
        SingleChildScrollView(
          child: DsDateTimePicker(initialDate: DateTime(2026, 12, 26)),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('26'), findsOneWidget);
    expect(find.textContaining(r'${'), findsNothing);
    expect(find.byIcon(Icons.chevron_left), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
  });

  testWidgets('DsStepper renders numeric step labels and checkmarks with zero escaped interpolations', (tester) async {
    await tester.pumpWidget(
      _host(
        const DsStepper(steps: ['Account', 'Workspace', 'Review'], currentIndex: 1),
      ),
    );
    await tester.pump();
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.textContaining(r'${'), findsNothing);
  });

  testWidgets('DsIconButton, DsPagination, and DsCarousel render visible non-zero Icon widgets', (tester) async {
    await tester.pumpWidget(
      _host(
        ListView(
          children: [
            const DsIconButton(icon: Icons.chevron_left, variant: DsIconButtonVariant.outline),
            DsIconButton(icon: Icons.chevron_right, variant: DsIconButtonVariant.outline, onPressed: () {}),
            DsPagination(page: 2, pageCount: 5, totalCount: 42, onPageChanged: (_) {}),
            const DsCarousel(
              children: [
                Center(child: Text('Slide 1')),
                Center(child: Text('Slide 2')),
              ],
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    final icons = tester.widgetList<Icon>(find.byType(Icon)).toList();
    expect(icons.length, greaterThanOrEqualTo(6));
    for (final icon in icons) {
      expect(icon.size ?? 24, greaterThan(0));
      expect(icon.color, isNotNull);
      expect(icon.color!.a, greaterThan(0.35));
    }
  });

  testWidgets('DsAlert, DsBreadcrumbs, DsDivider, DsTooltip, and DsTabs render cleanly', (tester) async {
    await tester.pumpWidget(
      _host(
        ListView(
          children: [
            DsBreadcrumbs(
              items: [
                DsBreadcrumbItem(label: 'Workspace', onTap: () {}),
                const DsBreadcrumbItem(label: 'Settings'),
              ],
            ),
            const DsAlert(
              title: 'Healthy',
              description: 'All systems operational.',
              tone: DsTone.success,
            ),
            const DsDivider(label: 'or continue with'),
            const DsTooltip(message: 'Info', child: Text('Hover target')),
            DsTabs(
              selectedId: 'a',
              onSelected: (_) {},
              tabs: const [
                DsTabItem(id: 'a', label: 'Tab A'),
                DsTabItem(id: 'b', label: 'Tab B'),
              ],
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Healthy'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('or continue with'), findsOneWidget);
  });

  testWidgets('Charts and all 5 templates render without overflow on desktop and mobile', (tester) async {
    final viewports = <Size>[
      const Size(1280, 800),
      const Size(390, 844),
    ];

    for (final size in viewports) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      // Charts
      await tester.pumpWidget(
        _host(
          ListView(
            children: const [
              DsLineChart(
                points: [DsLinePoint(0, 10), DsLinePoint(1, 25), DsLinePoint(2, 18), DsLinePoint(3, 40)],
                xLabels: ['Jan', 'Feb', 'Mar', 'Apr'],
              ),
              DsBarChart(data: [DsBarDatum(label: 'Mon', value: 14), DsBarDatum(label: 'Tue', value: 26)]),
              DsBarChart(
                orientation: DsBarOrientation.horizontal,
                height: 120,
                data: [DsBarDatum(label: 'Web', value: 60), DsBarDatum(label: 'Mobile', value: 40)],
              ),
              DsDonutChart(
                centerLabel: '64%',
                centerSubtitle: 'Done',
                slices: [
                  DsDonutSlice(label: 'Done', value: 64, tone: DsTone.primary),
                  DsDonutSlice(label: 'Open', value: 36, tone: DsTone.secondary),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      // DsAppShell
      await tester.pumpWidget(
        _host(
          DsAppShell(
            title: 'Console',
            selectedNavId: 'home',
            navItems: const [
              DsNavItem(id: 'home', label: 'Home', icon: Icons.home_outlined, section: 'Main'),
              DsNavItem(id: 'team', label: 'Team', icon: Icons.group_outlined, badge: '4', section: 'Main'),
            ],
            footer: const DsFooter(text: 'TeknolabIO'),
            body: const Center(child: Text('Body')),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      // DsHubTemplate
      await tester.pumpWidget(
        _host(
          const DsHubTemplate(
            eyebrow: 'Analytics',
            title: 'Overview',
            subtitle: 'Workspace health',
            metrics: [
              DsMetricCard(label: 'Revenue', value: r'$48k', delta: '+12%', tone: DsTone.success),
              DsMetricCard(label: 'Users', value: '1,200', delta: '+8%', tone: DsTone.primary),
            ],
            body: DsSurfaceCard(child: Text('Primary chart')),
            secondaryBody: DsSurfaceCard(child: Text('Activity')),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      // DsAuthTemplate
      await tester.pumpWidget(
        _host(
          const DsAuthTemplate(
            eyebrow: 'Access',
            title: 'Sign in',
            subtitle: 'Welcome back',
            footer: Text('Request access'),
            child: Column(
              children: [
                DsCatalogTextField(label: 'Email', hint: 'you@example.com'),
                SizedBox(height: 12),
                DsDivider(label: 'or'),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      // DsOnboardingTemplate
      await tester.pumpWidget(
        _host(
          DsOnboardingTemplate(
            steps: const ['Workspace', 'Tier', 'Review'],
            currentStep: 1,
            title: 'Choose tier',
            subtitle: 'Pick your visual preset',
            onBack: () {},
            onSkip: () {},
            onContinue: () {},
            child: const Text('Step body'),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      // DsSectionTemplate + DsCatalogTable
      await tester.pumpWidget(
        _host(
          const DsSectionTemplate(
            breadcrumb: 'Workspace / Team',
            title: 'Members',
            subtitle: 'Manage roles',
            wrapInCard: false,
            child: DsCatalogTable(
              columns: [
                DsTableColumn(label: 'Name'),
                DsTableColumn(label: 'Status', sortable: false),
              ],
              rows: [
                [Text('Alpha'), DsStatusChip(label: 'Active', tone: DsTone.success)],
                [Text('Beta'), DsStatusChip(label: 'Paused', tone: DsTone.warning)],
              ],
              page: 1,
              pageCount: 3,
              totalCount: 12,
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('catalog atoms render for every look in light and dark mode', (tester) async {
    for (final look in DsVisualLook.values) {
      for (final brightness in Brightness.values) {
        await tester.pumpWidget(
          _host(
            ListView(
              children: const [
                DsIconButton(icon: Icons.add, tooltip: 'Add'),
                DsFab(icon: Icons.add, label: 'Create'),
                DsCheckbox(value: true, label: 'Check'),
                DsSwitch(value: true, label: 'On'),
                DsStatusChip(label: 'Active', tone: DsTone.success),
                DsAvatar(initials: 'TL'),
                DsSkeleton(width: 120, lines: 2),
                DsSpinner(),
                DsProgressBar(value: 0.4),
                DsCatalogGap(name: 'Missing'),
                DsMetricCard(label: 'Users', value: '12', delta: '+1'),
                DsPagination(page: 1, pageCount: 3, totalCount: 20),
                DsStepper(steps: ['One', 'Two'], currentIndex: 0),
              ],
            ),
            look: look,
            contrast: DsContrastMode.high,
            brightness: brightness,
          ),
        );
        await tester.pump();
        expect(find.text('Create'), findsOneWidget);
        expect(find.text('Active'), findsOneWidget);
      }
    }
  });

  testWidgets('DsCommandPalette, DsTimeline, DsSettingsTemplate, and DsDetailTemplate render without overflow', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _host(
        ListView(
          children: const [
            DsCommandPalette(
              items: [
                DsCommandItem(id: 'a', label: 'Create release', icon: Icons.rocket_launch_outlined, shortcut: '⌘R'),
                DsCommandItem(id: 'b', label: 'Open settings', icon: Icons.settings_outlined, group: 'Navigation'),
              ],
            ),
            SizedBox(height: 16),
            DsTimeline(
              items: [
                DsTimelineItem(title: 'Deployed', timestamp: '2m ago', description: 'Live', tone: DsTone.success),
                DsTimelineItem(title: 'Tested', timestamp: '10m ago', tone: DsTone.info),
              ],
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Create release'), findsOneWidget);
    expect(find.text('Deployed'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      _host(
        DsSettingsTemplate(
          title: 'Settings',
          selectedSectionId: 'general',
          onSectionSelected: (_) {},
          onSave: () {},
          onDiscard: () {},
          sections: const [
            DsSettingsSection(id: 'general', label: 'General', icon: Icons.tune, child: Text('General body')),
          ],
        ),
      ),
    );
    await tester.pump();
    expect(find.text('General body'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      _host(
        const DsDetailTemplate(
          title: 'Release v2.4.0',
          breadcrumbs: [DsBreadcrumbItem(label: 'Releases'), DsBreadcrumbItem(label: 'v2.4.0')],
          status: DsStatusChip(label: 'Live', tone: DsTone.success),
          metadata: [DsDetailMetaItem(label: 'Commit', value: Text('1a76fec'))],
          timeline: [DsTimelineItem(title: 'Published', timestamp: 'Now')],
          body: DsSurfaceCard(child: Text('Detail body')),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Detail body'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
