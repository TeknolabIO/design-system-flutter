import 'package:ds_foundation/ds_foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(
  Widget child, {
  DsVisualLook look = DsVisualLook.shadcn,
  DsContrastMode contrast = DsContrastMode.normal,
  Brightness brightness = Brightness.light,
  Size size = const Size(1200, 800),
}) {
  final theme = brightness == Brightness.dark
      ? BrandTheme.dark(const BrandConfig())
      : BrandTheme.light(const BrandConfig());
  return MaterialApp(
    theme: theme,
    home: MediaQuery(
      data: MediaQueryData(size: size),
      child: DsCatalogScope(
        look: look,
        contrast: contrast,
        child: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(height: size.height, child: child),
          ),
        ),
      ),
    ),
  );
}

const _items = <DsNavItem>[
  DsNavItem(id: 'overview', label: 'Overview', icon: Icons.dashboard_outlined, section: 'Products'),
  DsNavItem(
    id: 'network',
    label: 'Network',
    icon: Icons.hub_outlined,
    section: 'Products',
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
      DsNavItem(id: 'setup:general', label: 'General'),
      DsNavItem(id: 'setup:mcp', label: 'MCP servers'),
      DsNavItem(id: 'setup:tokens', label: 'Tokens'),
    ],
  ),
];

Finder _row(String id) => find.byKey(ValueKey('ds-side-nav-$id'));

class _Harness extends StatefulWidget {
  const _Harness({this.initial = 'overview', this.collapsed = false, this.withTabs = false});

  final String initial;
  final bool collapsed;
  final bool withTabs;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  late String selected = widget.initial;
  final List<String> events = [];

  void select(String id) => setState(() {
        selected = id;
        events.add(id);
      });

  @override
  Widget build(BuildContext context) {
    final nav = DsSideNav(
      items: _items,
      selectedId: selected,
      collapsed: widget.collapsed,
      onSelected: select,
    );
    if (!widget.withTabs) return nav;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        nav,
        Expanded(
          child: Column(
            children: [
              DsTabs(
                tabs: const [
                  DsTabItem(id: 'setup:general', label: 'General'),
                  DsTabItem(id: 'setup:mcp', label: 'MCP servers'),
                  DsTabItem(id: 'setup:tokens', label: 'Tokens'),
                ],
                selectedId: selected,
                onSelected: select,
              ),
              TextButton(
                key: const ValueKey('external-select-machines'),
                onPressed: () => select('machines'),
                child: const Text('Select machines externally'),
              ),
              Text('selected:$selected', key: const ValueKey('selected-label')),
            ],
          ),
        ),
      ],
    );
  }
}

void main() {
  testWidgets('flat list stays backward compatible and selectable', (tester) async {
    String? picked;
    await tester.pumpWidget(
      _host(
        DsSideNav(
          selectedId: 'home',
          items: const [
            DsNavItem(id: 'home', label: 'Home', icon: Icons.home_outlined, section: 'Main'),
            DsNavItem(id: 'team', label: 'Team', icon: Icons.group_outlined, badge: '4', section: 'Main'),
          ],
          onSelected: (id) => picked = id,
        ),
      ),
    );
    expect(find.text('MAIN'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
    await tester.tap(find.text('Team'));
    expect(picked, 'team');
    expect(tester.getSize(find.byType(DsSideNav)).width, 272);
  });

  testWidgets('group expands and collapses with animation and chevron', (tester) async {
    await tester.pumpWidget(_host(const _Harness()));
    expect(find.text('Computers / Nodes'), findsNothing);
    expect(find.byIcon(Icons.chevron_right), findsNWidgets(2));

    await tester.tap(find.text('Network'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    // Mid-animation the submenu is present but still growing.
    expect(find.text('Computers / Nodes'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Node groups'), findsOneWidget);
    expect(find.text('Machines'), findsOneWidget);

    final rotations = tester.widgetList<AnimatedRotation>(find.byType(AnimatedRotation)).toList();
    expect(rotations.first.turns, 0.25);
    expect(rotations.last.turns, 0);

    final semantics = tester.getSemantics(_row('network'));
    expect(semantics.flagsCollection.isExpanded.toBoolOrNull(), isTrue);

    await tester.tap(find.text('Network'));
    await tester.pumpAndSettle();
    expect(find.text('Computers / Nodes'), findsNothing);
    expect(tester.getSemantics(_row('network')).flagsCollection.isExpanded.toBoolOrNull(), isFalse);
  });

  testWidgets('tapping a group does not change selection unless selectParentOnTap', (tester) async {
    await tester.pumpWidget(_host(const _Harness()));
    final state = tester.state<_HarnessState>(find.byType(_Harness));
    await tester.tap(find.text('Network'));
    await tester.pumpAndSettle();
    expect(state.selected, 'overview');
    expect(state.events, isEmpty);

    await tester.tap(find.text('Machines'));
    await tester.pumpAndSettle();
    expect(state.selected, 'machines');
  });

  testWidgets('selectParentOnTap reports the group id and toggles', (tester) async {
    final picked = <String>[];
    await tester.pumpWidget(
      _host(
        DsSideNav(
          selectedId: 'x',
          items: const [
            DsNavItem(
              id: 'network',
              label: 'Network',
              icon: Icons.hub_outlined,
              selectParentOnTap: true,
              children: [DsNavItem(id: 'nodes', label: 'Nodes')],
            ),
          ],
          onSelected: picked.add,
        ),
      ),
    );
    await tester.tap(find.text('Network'));
    await tester.pumpAndSettle();
    expect(picked, ['network']);
    expect(find.text('Nodes'), findsOneWidget);
  });

  testWidgets('submenu selection syncs both ways with DsTabs and auto-expands', (tester) async {
    await tester.pumpWidget(_host(const _Harness(withTabs: true)));
    expect(find.text('MCP servers'), findsOneWidget); // only the tab, submenu collapsed

    // External tab change selects a child: the group auto-expands and highlights it.
    await tester.tap(find.widgetWithText(InkWell, 'Tokens').first);
    await tester.pumpAndSettle();
    expect(find.text('selected:setup:tokens'), findsOneWidget);
    expect(_row('setup:tokens'), findsOneWidget);
    expect(tester.getSemantics(_row('setup')).flagsCollection.isExpanded.toBoolOrNull(), isTrue);
    expect(tester.getSemantics(_row('setup:tokens')).flagsCollection.isSelected.toBoolOrNull(), isTrue);

    // Clicking a submenu option switches the tab.
    await tester.tap(_row('setup:mcp'));
    await tester.pumpAndSettle();
    expect(find.text('selected:setup:mcp'), findsOneWidget);
    expect(tester.getSemantics(_row('setup:mcp')).flagsCollection.isSelected.toBoolOrNull(), isTrue);
    expect(tester.getSemantics(_row('setup:tokens')).flagsCollection.isSelected.toBoolOrNull(), isFalse);

    // External selection of a Network child expands Network.
    expect(_row('machines'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('external-select-machines')));
    await tester.pumpAndSettle();
    expect(_row('machines'), findsOneWidget);
    expect(tester.getSemantics(_row('machines')).flagsCollection.isSelected.toBoolOrNull(), isTrue);
  });

  testWidgets('group containing the initial selection starts expanded', (tester) async {
    await tester.pumpWidget(_host(const _Harness(initial: 'node-groups')));
    await tester.pumpAndSettle();
    expect(_row('node-groups'), findsOneWidget);
    // User can still collapse it afterwards.
    await tester.tap(find.text('Network'));
    await tester.pumpAndSettle();
    expect(_row('node-groups'), findsNothing);
  });

  testWidgets('controlled expansion follows expandedIds and reports changes', (tester) async {
    Set<String>? reported;
    await tester.pumpWidget(
      _host(
        DsSideNav(
          selectedId: 'overview',
          items: _items,
          expandedIds: const {'setup'},
          onExpandedChanged: (ids) => reported = ids,
          onSelected: (_) {},
        ),
      ),
    );
    expect(_row('setup:mcp'), findsOneWidget);
    expect(_row('nodes'), findsNothing);
    await tester.tap(find.text('Network'));
    await tester.pumpAndSettle();
    expect(reported, {'setup', 'network'});
    // Still collapsed because the parent did not update expandedIds.
    expect(_row('nodes'), findsNothing);
  });

  testWidgets('keyboard: arrows move, expand, collapse and Enter/Space activate', (tester) async {
    await tester.pumpWidget(_host(const _Harness()));
    final state = tester.state<_HarnessState>(find.byType(_Harness));

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    // Focus the first row directly to be independent of other focusable widgets.
    tester.widget<InkWell>(_row('overview')).focusNode!.requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(tester.widget<InkWell>(_row('network')).focusNode!.hasFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(_row('nodes'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(tester.widget<InkWell>(_row('nodes')).focusNode!.hasFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(tester.widget<InkWell>(_row('node-groups')).focusNode!.hasFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(state.selected, 'node-groups');

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(_row('nodes'), findsNothing);
    expect(tester.widget<InkWell>(_row('network')).focusNode!.hasFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(_row('nodes'), findsOneWidget);

    // network > nodes > node-groups > machines > setup
    for (var i = 0; i < 4; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
    }
    expect(tester.widget<InkWell>(_row('setup')).focusNode!.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(tester.widget<InkWell>(_row('machines')).focusNode!.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump();
    expect(tester.widget<InkWell>(_row('setup')).focusNode!.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pump();
    expect(tester.widget<InkWell>(_row('overview')).focusNode!.hasFocus, isTrue);
  });

  testWidgets('collapsed rail opens a flyout with the submenu children', (tester) async {
    await tester.pumpWidget(_host(const _Harness(collapsed: true)));
    final state = tester.state<_HarnessState>(find.byType(_Harness));
    expect(tester.getSize(find.byType(DsSideNav)).width, 88);
    expect(find.text('Network'), findsOneWidget); // rail shows the label under the icon
    await tester.tap(_row('network'));
    await tester.pumpAndSettle();
    expect(find.text('Computers / Nodes'), findsOneWidget);
    await tester.tap(find.text('Machines'));
    await tester.pumpAndSettle();
    expect(state.selected, 'machines');
    expect(find.text('Computers / Nodes'), findsNothing);
  });

  testWidgets('renders in dark mode and high contrast for every look', (tester) async {
    for (final look in DsVisualLook.values) {
      for (final brightness in Brightness.values) {
        for (final contrast in DsContrastMode.values) {
          await tester.pumpWidget(
            _host(
              const _Harness(initial: 'setup:mcp'),
              look: look,
              brightness: brightness,
              contrast: contrast,
            ),
          );
          await tester.pumpAndSettle();
          expect(_row('setup:mcp'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      }
    }
  });

  testWidgets('DsAppShell drawer shows the submenu on compact widths', (tester) async {
    tester.view.physicalSize = const Size(600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    String selected = 'overview';
    await tester.pumpWidget(
      MaterialApp(
        theme: BrandTheme.light(const BrandConfig()),
        home: DsCatalogScope(
          look: DsVisualLook.shadcn,
          child: StatefulBuilder(
            builder: (context, setState) => DsAppShell(
              title: 'Portal',
              navItems: _items,
              selectedNavId: selected,
              onNavSelected: (id) => setState(() => selected = id),
              body: const Text('Body'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Setup / MCP'));
    await tester.pumpAndSettle();
    await tester.tap(_row('setup:tokens'));
    await tester.pumpAndSettle();
    expect(selected, 'setup:tokens');
  });

  testWidgets('item tooltips appear only for truncated labels and use DsTooltip', (tester) async {
    await tester.pumpWidget(
      _host(
        DsSideNav(
          items: const [
            DsNavItem(id: 'short', label: 'Bots', icon: Icons.smart_toy_outlined),
            DsNavItem(
              id: 'long',
              label: 'A very long navigation label that cannot possibly fit',
              icon: Icons.label_outline,
            ),
          ],
          selectedId: 'short',
          width: 200,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: _row('short'), matching: find.byType(DsTooltip)),
      findsNothing,
    );
    expect(
      find.descendant(of: _row('long'), matching: find.byType(DsTooltip)),
      findsOneWidget,
    );
  });

  testWidgets('rail flyout suppresses item tooltips while it is open', (tester) async {
    await tester.pumpWidget(
      _host(
        DsSideNav(
          items: _items,
          selectedId: 'nodes',
          collapsed: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(_row('network'));
    await tester.pumpAndSettle();
    expect(find.text('Node groups'), findsWidgets);
    expect(find.byType(DsTooltip), findsNothing);
  });
}
