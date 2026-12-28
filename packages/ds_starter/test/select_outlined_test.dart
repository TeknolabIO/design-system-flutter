import 'package:ds_starter/ds_starter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, {Brightness brightness = Brightness.light}) => MaterialApp(
      theme: brightness == Brightness.dark
          ? BrandTheme.dark(const BrandConfig())
          : BrandTheme.light(const BrandConfig()),
      home: Scaffold(body: Padding(padding: const EdgeInsets.all(24), child: child)),
    );

const _items = [
  DsSelectItem(value: 'writes', label: 'writes'),
  DsSelectItem(value: 'full', label: 'full'),
];

void main() {
  for (final brightness in Brightness.values) {
    for (final enabled in [true, false]) {
      testWidgets('outlined DsSelect matches DsTextField height (${brightness.name}, enabled=$enabled)', (tester) async {
        await tester.pumpWidget(
          _host(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: DsTextField(label: 'VFS cache max size', enabled: enabled, controller: TextEditingController(text: '10G'))),
                const SizedBox(width: 16),
                Expanded(
                  child: DsSelect<String>(
                    label: 'VFS cache mode',
                    style: DsFieldStyle.outlined,
                    enabled: enabled,
                    value: 'writes',
                    onChanged: (_) {},
                    items: _items,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(child: DsTextField(label: 'VFS cache max age', enabled: enabled, controller: TextEditingController(text: '1h'))),
              ],
            ),
            brightness: brightness,
          ),
        );
        await tester.pumpAndSettle();
        final a = tester.getRect(find.byType(TextField).at(0));
        final b = tester.getRect(find.byType(DropdownButtonFormField<String>));
        final c = tester.getRect(find.byType(TextField).at(1));
        // ignore: avoid_print
        print('HEIGHTS ${brightness.name} enabled=$enabled text=${a.height} select=${b.height} text2=${c.height} tops=${a.top}/${b.top}/${c.top} bottoms=${a.bottom}/${b.bottom}');
        expect(b.height, a.height);
        expect(b.top, a.top);
        expect(b.bottom, a.bottom);
        expect(c.height, a.height);
      });
    }
  }

  testWidgets('default DsSelect keeps label above', (tester) async {
    await tester.pumpWidget(_host(DsSelect<String>(label: 'Mode', value: 'writes', onChanged: (_) {}, items: _items)));
    expect(find.byType(DsLabel), findsOneWidget);
    final select = tester.widget<DsSelect<String>>(find.byType(DsSelect<String>));
    expect(select.style, DsFieldStyle.labelAbove);
  });

  testWidgets('outlined DsSelect shows helper and error text and disabled state', (tester) async {
    await tester.pumpWidget(
      _host(
        DsSelect<String>(
          label: 'Mode',
          style: DsFieldStyle.outlined,
          value: 'writes',
          onChanged: (_) {},
          items: _items,
          helper: 'Applies to this folder',
        ),
      ),
    );
    expect(find.text('Applies to this folder'), findsOneWidget);
    expect(find.byType(DsLabel), findsNothing);

    await tester.pumpWidget(
      _host(
        DsSelect<String>(
          label: 'Mode',
          style: DsFieldStyle.outlined,
          value: 'writes',
          enabled: false,
          onChanged: (_) {},
          items: _items,
          errorText: 'Required',
        ),
      ),
    );
    expect(find.text('Required'), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    expect(find.text('full'), findsNothing);
  });
}
