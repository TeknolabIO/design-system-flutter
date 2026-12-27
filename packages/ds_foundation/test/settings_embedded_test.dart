import 'package:ds_foundation/ds_foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(
  Widget child, {
  DsVisualLook look = DsVisualLook.shadcn,
  Brightness brightness = Brightness.light,
}) {
  final theme = brightness == Brightness.dark
      ? BrandTheme.dark(const BrandConfig())
      : BrandTheme.light(const BrandConfig());
  return MaterialApp(
    theme: theme,
    home: DsCatalogScope(
      look: look,
      child: Scaffold(body: child),
    ),
  );
}

List<DsSettingsSection> _sections() => const [
  DsSettingsSection(
    id: 'general',
    label: 'General',
    icon: Icons.tune_outlined,
    child: DsSurfaceCard(child: Text('General parameters')),
  ),
  DsSettingsSection(
    id: 'network',
    label: 'Network',
    icon: Icons.hub_outlined,
    child: DsSurfaceCard(child: Text('Network parameters')),
  ),
  DsSettingsSection(
    id: 'security',
    label: 'Security',
    icon: Icons.shield_outlined,
    child: DsSurfaceCard(child: Text('Security parameters')),
  ),
];

void _size(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
}

void main() {
  testWidgets('embedded DsSettingsTemplate renders inside DsSectionTemplate', (
    tester,
  ) async {
    _size(tester, const Size(1440, 900));
    var section = 'general';
    var saved = 0;
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) => DsSectionTemplate(
            title: 'Setup',
            subtitle: 'Configure this harness',
            wrapInCard: false,
            toolbar: DsTabs(
              selectedId: 'parameters',
              tabs: const [
                DsTabItem(id: 'overview', label: 'Overview'),
                DsTabItem(id: 'parameters', label: 'Parameters'),
                DsTabItem(id: 'mcp', label: 'MCP'),
              ],
            ),
            child: DsSettingsTemplate(
              embedded: true,
              title: 'Parameters',
              subtitle: 'Hidden when embedded',
              selectedSectionId: section,
              onSectionSelected: (id) => setState(() => section = id),
              onSave: () => saved++,
              onDiscard: () {},
              sections: _sections(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Setup'), findsOneWidget);
    expect(
      find.text('Parameters'),
      findsOneWidget,
    ); // the page tab, not the hidden settings title
    expect(find.text('Hidden when embedded'), findsNothing);
    expect(find.text('General parameters'), findsOneWidget);
    expect(find.text('Network'), findsOneWidget);
    expect(find.byType(DsCatalogButton), findsNWidgets(2));
    expect(find.byType(FilledButton), findsNothing);
    expect(find.byType(OutlinedButton), findsNothing);

    await tester.tap(find.text('Network'));
    await tester.pumpAndSettle();
    expect(find.text('Network parameters'), findsOneWidget);
    expect(find.text('General parameters'), findsNothing);

    await tester.tap(find.text('Save changes'));
    await tester.pump();
    expect(saved, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('embedded settings stay usable on a narrow width', (
    tester,
  ) async {
    _size(tester, const Size(390, 844));
    var section = 'general';
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) => DsSectionTemplate(
            title: 'Setup',
            wrapInCard: false,
            child: DsSettingsTemplate(
              embedded: true,
              title: 'Parameters',
              selectedSectionId: section,
              onSectionSelected: (id) => setState(() => section = id),
              onSave: () {},
              onDiscard: () {},
              sections: _sections(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(DsTabs), findsWidgets);
    await tester.ensureVisible(find.text('Security'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Security'));
    await tester.pumpAndSettle();
    expect(find.text('Security parameters'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'standalone settings without bounded height degrade instead of throwing',
    (tester) async {
      _size(tester, const Size(1280, 800));
      await tester.pumpWidget(
        _host(
          ListView(
            children: [
              DsSettingsTemplate(
                title: 'Workspace settings',
                subtitle: 'Shown in the fallback layout',
                selectedSectionId: 'general',
                onSectionSelected: (_) {},
                onSave: () {},
                sections: _sections(),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Workspace settings'), findsOneWidget);
      expect(find.text('Shown in the fallback layout'), findsOneWidget);
      expect(find.text('General parameters'), findsOneWidget);
    },
  );

  testWidgets('standalone settings keep title, scroll and save bar', (
    tester,
  ) async {
    _size(tester, const Size(1280, 800));
    await tester.pumpWidget(
      _host(
        DsSettingsTemplate(
          title: 'Workspace settings',
          selectedSectionId: 'general',
          onSectionSelected: (_) {},
          onSave: () {},
          onDiscard: () {},
          sections: _sections(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Workspace settings'), findsOneWidget);
    expect(find.byType(ListView), findsOneWidget);
    final save = tester.getRect(find.text('Save changes'));
    expect(save.bottom, lessThanOrEqualTo(800));
    expect(save.top, greaterThan(600));
  });

  testWidgets('DsCatalogButton renders every variant and a leading widget', (
    tester,
  ) async {
    for (final look in DsVisualLook.values) {
      await tester.pumpWidget(
        _host(
          Wrap(
            children: [
              for (final variant in DsCatalogButtonVariant.values)
                DsCatalogButton(
                  label: variant.name,
                  variant: variant,
                  onPressed: () {},
                ),
              const DsCatalogButton(label: 'Disabled'),
              DsCatalogButton(
                label: 'Continue with GitHub',
                variant: DsCatalogButtonVariant.outline,
                leading: const Icon(Icons.code, key: Key('logo')),
                onPressed: () {},
              ),
            ],
          ),
          look: look,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      final logo = tester.getSize(find.byKey(const Key('logo')));
      expect(logo.width, lessThanOrEqualTo(18));
      expect(logo.height, lessThanOrEqualTo(18));
    }
  });

  testWidgets('onboarding and confirm dialog use catalog buttons', (
    tester,
  ) async {
    _size(tester, const Size(1280, 900));
    await tester.pumpWidget(
      _host(
        DsOnboardingTemplate(
          steps: const ['Workspace', 'Tier', 'Review'],
          currentStep: 1,
          title: 'Choose tier',
          onBack: () {},
          onSkip: () {},
          onContinue: () {},
          child: const Text('Step body'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DsCatalogButton), findsNWidgets(3));
    expect(find.byType(FilledButton), findsNothing);
    expect(find.byType(TextButton), findsNothing);

    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) => DsCatalogButton(
            label: 'Open',
            onPressed: () => showDsConfirmDialog(
              context,
              title: 'Delete?',
              destructive: true,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Delete?'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    expect(find.byType(TextButton), findsNothing);
    expect(find.widgetWithText(DsCatalogButton, 'Confirm'), findsOneWidget);
  });
}
