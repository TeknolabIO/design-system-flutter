import 'package:ds_foundation/ds_foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _items = <DsNavItem>[
  DsNavItem(id: 'overview', label: 'Overview', icon: Icons.dashboard_outlined),
  DsNavItem(
    id: 'network',
    label: 'Network',
    icon: Icons.hub_outlined,
    children: [
      DsNavItem(id: 'nodes', label: 'Computers / Nodes'),
      DsNavItem(id: 'machines', label: 'Machines'),
    ],
  ),
];

Widget _host(Widget child) {
  return MaterialApp(
    theme: BrandTheme.light(const BrandConfig()),
    home: DsCatalogScope(
      look: DsVisualLook.shadcn,
      child: Scaffold(body: child),
    ),
  );
}

class _PanelHost extends StatefulWidget {
  const _PanelHost({
    this.behavior = DsRailSubmenuBehavior.flyout,
    this.initialWidth = 272,
    this.initialMode = DsSideNavStyleMode.auto,
  });

  final DsRailSubmenuBehavior behavior;
  final double initialWidth;
  final DsSideNavStyleMode initialMode;

  @override
  State<_PanelHost> createState() => _PanelHostState();
}

class _PanelHostState extends State<_PanelHost> {
  String selected = 'overview';
  final widths = <double>[];
  final modes = <DsSideNavStyleMode>[];

  @override
  Widget build(BuildContext context) {
    return DsSideNavPanel(
      items: _items,
      selectedId: selected,
      onSelected: (id) => setState(() => selected = id),
      railSubmenuBehavior: widget.behavior,
      initialWidth: widget.initialWidth,
      initialStyleMode: widget.initialMode,
      onWidthChanged: widths.add,
      onStyleModeChanged: modes.add,
      child: const Center(child: Text('Content')),
    );
  }
}

Finder _row(String id) => find.byKey(ValueKey('ds-side-nav-$id'));
Finder get _divider => find.byKey(const ValueKey('ds-side-nav-resize-divider'));

double _navWidth(WidgetTester tester) => tester.getSize(find.byType(DsSideNav)).width;

Future<void> _drag(WidgetTester tester, double dx) async {
  await tester.drag(_divider, Offset(dx, 0));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('starts expanded and drag below threshold switches to rail, not below rail width', (tester) async {
    await tester.pumpWidget(_host(const _PanelHost()));
    await tester.pumpAndSettle();
    expect(_navWidth(tester), 272);
    expect(tester.widget<DsSideNav>(find.byType(DsSideNav)).collapsed, isFalse);

    await _drag(tester, -120); // 248 -> ~128, below 168 threshold
    expect(_navWidth(tester), lessThan(168));
    expect(_navWidth(tester), greaterThanOrEqualTo(88));
    expect(tester.widget<DsSideNav>(find.byType(DsSideNav)).collapsed, isTrue);

    await _drag(tester, -400);
    expect(_navWidth(tester), 88);

    await _drag(tester, 200);
    expect(_navWidth(tester), greaterThanOrEqualTo(168));
    expect(tester.widget<DsSideNav>(find.byType(DsSideNav)).collapsed, isFalse);
  });

  testWidgets('style toggle pins rail and expanded, drag returns to auto', (tester) async {
    await tester.pumpWidget(_host(const _PanelHost()));
    await tester.pumpAndSettle();
    final state = tester.state<_PanelHostState>(find.byType(_PanelHost));

    await tester.tap(find.byKey(const ValueKey('ds-side-nav-style-toggle')));
    await tester.pumpAndSettle();
    expect(state.modes.last, DsSideNavStyleMode.rail);
    expect(_navWidth(tester), 88);
    expect(tester.widget<DsSideNav>(find.byType(DsSideNav)).collapsed, isTrue);

    await tester.tap(find.byKey(const ValueKey('ds-side-nav-style-toggle')));
    await tester.pumpAndSettle();
    expect(state.modes.last, DsSideNavStyleMode.expanded);
    expect(_navWidth(tester), 272);
    expect(tester.widget<DsSideNav>(find.byType(DsSideNav)).collapsed, isFalse);

    await _drag(tester, -20);
    expect(state.modes.last, DsSideNavStyleMode.auto);
  });

  testWidgets('pinned rail stays rail when widened by the toggle only', (tester) async {
    await tester.pumpWidget(
      _host(const _PanelHost(initialMode: DsSideNavStyleMode.rail, initialWidth: 300)),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<DsSideNav>(find.byType(DsSideNav)).collapsed, isTrue);
  });

  testWidgets('divider resizes with keyboard arrows, Home and End', (tester) async {
    await tester.pumpWidget(_host(const _PanelHost()));
    await tester.pumpAndSettle();
    final focus = Focus.of(tester.element(find.byKey(const ValueKey('ds-side-nav-resize-divider'))));
    // Focus the divider through traversal.
    var focused = false;
    for (var i = 0; i < 30 && !focused; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      focused = FocusManager.instance.primaryFocus?.context
              ?.findAncestorWidgetOfExactType<Semantics>()
              ?.properties
              .label ==
          'Resize navigation';
    }
    expect(focused, isTrue, reason: 'divider should be reachable with Tab');
    expect(focus, isNotNull);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(_navWidth(tester), 256);

    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pumpAndSettle();
    expect(_navWidth(tester), 88);
    expect(tester.widget<DsSideNav>(find.byType(DsSideNav)).collapsed, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pumpAndSettle();
    expect(_navWidth(tester), 420);
    expect(tester.widget<DsSideNav>(find.byType(DsSideNav)).collapsed, isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(_navWidth(tester), 420);
  });

  testWidgets('hide collapses to a thin strip and restore brings the menu back', (tester) async {
    await tester.pumpWidget(_host(const _PanelHost()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ds-side-nav-hide')));
    await tester.pumpAndSettle();
    expect(find.byType(DsSideNav), findsNothing);
    final strip = find.byKey(const ValueKey('ds-side-nav-hidden-strip'));
    expect(strip, findsOneWidget);
    expect(tester.getSize(strip).width, 28);
    expect(find.byTooltip('Show menu'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('ds-side-nav-restore')));
    await tester.pumpAndSettle();
    expect(find.byType(DsSideNav), findsOneWidget);
    expect(_navWidth(tester), 272);
  });

  testWidgets('rail flyout behavior opens a popover submenu', (tester) async {
    await tester.pumpWidget(
      _host(const _PanelHost(initialWidth: 88, behavior: DsRailSubmenuBehavior.flyout)),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<DsSideNav>(find.byType(DsSideNav)).collapsed, isTrue);
    await tester.tap(_row('network'));
    await tester.pumpAndSettle();
    expect(find.text('Machines'), findsOneWidget);
    expect(_navWidth(tester), 88);
    await tester.tap(find.text('Machines'));
    await tester.pumpAndSettle();
    expect(tester.state<_PanelHostState>(find.byType(_PanelHost)).selected, 'machines');
    expect(_navWidth(tester), 88);
  });

  testWidgets('rail expandInline behavior widens the column and opens the submenu inline', (tester) async {
    await tester.pumpWidget(
      _host(const _PanelHost(initialWidth: 88, behavior: DsRailSubmenuBehavior.expandInline)),
    );
    await tester.pumpAndSettle();
    await tester.tap(_row('network'));
    await tester.pumpAndSettle();
    expect(_navWidth(tester), 272);
    expect(tester.widget<DsSideNav>(find.byType(DsSideNav)).collapsed, isFalse);
    expect(_row('machines'), findsOneWidget);
    final state = tester.state<_PanelHostState>(find.byType(_PanelHost));
    expect(state.selected, 'overview');
    await tester.tap(_row('machines'));
    await tester.pumpAndSettle();
    expect(state.selected, 'machines');
  });

  testWidgets('standalone collapsed DsSideNav expands itself with expandInline', (tester) async {
    await tester.pumpWidget(
      _host(
        const Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            height: 600,
            child: DsSideNav(
              items: _items,
              selectedId: 'overview',
              collapsed: true,
              railSubmenuBehavior: DsRailSubmenuBehavior.expandInline,
            ),
          ),
        ),
      ),
    );
    expect(_navWidth(tester), 88);
    await tester.tap(_row('network'));
    await tester.pumpAndSettle();
    expect(_navWidth(tester), 272);
    expect(_row('machines'), findsOneWidget);
  });

  testWidgets('DsAppShell uses the panel on wide screens and the drawer on compact', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Widget shell() => MaterialApp(
          theme: BrandTheme.light(const BrandConfig()),
          home: DsCatalogScope(
            look: DsVisualLook.shadcn,
            child: DsAppShell(
              title: 'Portal',
              navItems: _items,
              selectedNavId: 'overview',
              onNavSelected: (_) {},
              body: const Text('Body'),
            ),
          ),
        );
    await tester.pumpWidget(shell());
    await tester.pumpAndSettle();
    expect(find.byType(DsSideNavPanel), findsOneWidget);
    expect(_divider, findsOneWidget);

    tester.view.physicalSize = const Size(600, 900);
    await tester.pumpWidget(shell());
    await tester.pumpAndSettle();
    expect(find.byType(DsSideNavPanel), findsNothing);
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Network'));
    await tester.pumpAndSettle();
    expect(find.text('Machines'), findsOneWidget);
  });
}
