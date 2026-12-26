import 'package:ds_foundation/ds_foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, {DsVisualLook look = DsVisualLook.shadcn, DsContrastMode contrast = DsContrastMode.normal}) {
  return MaterialApp(
    theme: BrandTheme.light(const BrandConfig()),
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

  testWidgets('catalog atoms and templates render for every look', (tester) async {
    for (final look in DsVisualLook.values) {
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
              DsLineChart(points: [DsLinePoint(0, 1), DsLinePoint(1, 2)]),
              DsBarChart(data: [DsBarDatum(label: 'A', value: 2)]),
              DsAuthTemplate(title: 'Sign in', child: Text('Form')),
            ],
          ),
          look: look,
          contrast: DsContrastMode.high,
        ),
      );
      await tester.pump();
      expect(find.text('Create'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
    }
  });
}
