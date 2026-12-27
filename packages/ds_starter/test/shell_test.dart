import 'package:ds_starter/ds_starter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const sections = [
    DsNavSection(
      id: 'overview',
      label: 'Overview',
      icon: Icons.dashboard_outlined,
      options: [
        DsSectionOption(id: 'today', label: 'Today'),
        DsSectionOption(id: 'week', label: 'Week'),
      ],
    ),
    DsNavSection(
      id: 'users',
      label: 'Users',
      icon: Icons.people_outline,
    ),
  ];

  testWidgets('login shows brand name', (tester) async {
    await tester.pumpWidget(
      DsStarterApp(
        brand: const BrandConfig(brandName: 'Acme'),
        home: const DsLoginPage(),
      ),
    );
    expect(find.text('Acme'), findsWidgets);
    expect(find.text('Sign in'), findsWidgets);
  });

  testWidgets('shell shows section options', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      DsStarterApp(
        brand: const BrandConfig(brandName: 'Acme'),
        home: DsAdminShell(
          sections: sections,
          selectedSectionId: 'overview',
          selectedOptionId: 'today',
          onSectionSelected: (_) {},
          body: const DsEmptyState(title: 'No records'),
        ),
      ),
    );
    expect(find.text('Overview'), findsWidgets);
    expect(find.text('Today'), findsWidgets); // header chip and sidebar submenu
    expect(find.text('No records'), findsOneWidget);
  });
}
