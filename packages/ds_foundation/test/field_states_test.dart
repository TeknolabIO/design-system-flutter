import 'package:ds_foundation/ds_foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, {DsVisualLook look = DsVisualLook.shadcn}) {
  return MaterialApp(
    theme: BrandTheme.light(const BrandConfig()),
    home: DsCatalogScope(
      look: look,
      child: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  testWidgets('DsCatalogTextField defaults stay single line and editable', (tester) async {
    final controller = TextEditingController();
    await tester.pumpWidget(_host(DsCatalogTextField(label: 'Name', controller: controller)));
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.maxLines, 1);
    expect(field.minLines, isNull);
    expect(field.readOnly, isFalse);
    expect(field.enabled, isTrue);
    await tester.enterText(find.byType(TextField), 'node-a');
    expect(controller.text, 'node-a');
  });

  testWidgets('DsCatalogTextField multiline grows and uses newline input', (tester) async {
    await tester.pumpWidget(_host(const DsCatalogTextField(label: 'Single', hint: 'one')));
    final singleHeight = tester.getSize(find.byType(TextField)).height;

    await tester.pumpWidget(
      _host(const DsCatalogTextField(label: 'Prompt', minLines: 3, maxLines: 6)),
    );
    final multi = tester.widget<TextField>(find.byType(TextField));
    expect(multi.minLines, 3);
    expect(multi.maxLines, 6);
    expect(multi.keyboardType, TextInputType.multiline);
    expect(multi.textInputAction, TextInputAction.newline);
    final minHeight = tester.getSize(find.byType(TextField)).height;
    expect(minHeight, greaterThan(singleHeight * 1.5));

    await tester.enterText(find.byType(TextField), 'line 1\nline 2\nline 3\nline 4\nline 5');
    await tester.pump();
    expect(tester.getSize(find.byType(TextField)).height, greaterThan(minHeight));
  });

  testWidgets('DsCatalogTextField readOnly blocks edits but keeps normal look and selection', (tester) async {
    final controller = TextEditingController(text: 'grp-immutable');
    await tester.pumpWidget(_host(DsCatalogTextField(label: 'Editable', controller: TextEditingController(text: 'grp-immutable'))));
    final normalDecoration = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).decoration as BoxDecoration;

    await tester.pumpWidget(
      _host(DsCatalogTextField(label: 'Group ID', controller: controller, readOnly: true)),
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.readOnly, isTrue);
    expect(field.enabled, isTrue);
    final readOnlyDecoration = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).decoration as BoxDecoration;
    expect(readOnlyDecoration.color, normalDecoration.color);

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus, isTrue);
    tester.testTextInput.updateEditingValue(const TextEditingValue(text: 'changed'));
    await tester.pump();
    expect(controller.text, 'grp-immutable');

    final editable = tester.state<EditableTextState>(find.byType(EditableText));
    editable.selectAll(SelectionChangedCause.toolbar);
    await tester.pump();
    final selection = tester.widget<EditableText>(find.byType(EditableText)).controller.selection;
    expect(selection.textInside(controller.text), 'grp-immutable');
  });

  testWidgets('DsCatalogTextField disabled is muted, not focusable and blocks input', (tester) async {
    final controller = TextEditingController(text: 'default');
    var changes = 0;
    await tester.pumpWidget(
      _host(DsCatalogTextField(label: 'Cache size', controller: controller, enabled: false, onChanged: (_) => changes++)),
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.enabled, isFalse);
    await tester.tap(find.byType(TextField), warnIfMissed: false);
    await tester.pump();
    expect(field.focusNode!.hasFocus, isFalse);
    await tester.enterText(find.byType(TextField), 'custom');
    expect(controller.text, 'default');
    expect(changes, 0);
    final label = tester.widget<DsLabel>(find.byType(DsLabel));
    expect(label.disabled, isTrue);
  });

  testWidgets('DsSelect disabled does not open and enabled opens', (tester) async {
    Widget build(bool enabled) => _host(
          DsSelect<String>(
            label: 'Node',
            enabled: enabled,
            value: 'a',
            onChanged: (_) {},
            items: const [
              DsSelectItem(value: 'a', label: 'Node A'),
              DsSelectItem(value: 'b', label: 'Node B'),
            ],
          ),
        );
    await tester.pumpWidget(build(false));
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    expect(find.text('Node B'), findsNothing);

    await tester.pumpWidget(build(true));
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    expect(find.text('Node B'), findsWidgets);
  });

  testWidgets('toggles and groups honor enabled false', (tester) async {
    var switches = 0;
    var checks = 0;
    var radios = 0;
    var segments = 0;
    var steps = 0;
    await tester.pumpWidget(
      _host(
        Column(
          children: [
            DsSwitch(value: false, label: 'Switch', enabled: false, onChanged: (_) => switches++),
            DsCheckbox(value: false, label: 'Check', enabled: false, onChanged: (_) => checks++),
            DsRadio<int>(value: 1, groupValue: 0, label: 'Radio', enabled: false, onChanged: (_) => radios++),
            DsRadioGroup<String>(
              label: 'Mode',
              enabled: false,
              groupValue: 'default',
              onChanged: (_) => radios++,
              options: const [
                DsRadioOption(value: 'default', label: 'Use default'),
                DsRadioOption(value: 'custom', label: 'Customized'),
              ],
            ),
            DsSegmentedControl<String>(
              enabled: false,
              value: 'a',
              onChanged: (_) => segments++,
              segments: const [DsSegment(value: 'a', label: 'Seg A'), DsSegment(value: 'b', label: 'Seg B')],
            ),
            DsQuantityStepper(value: 2, enabled: false, onChanged: (_) => steps++),
          ],
        ),
      ),
    );
    await tester.tap(find.byType(Switch));
    await tester.tap(find.byType(Checkbox));
    await tester.tap(find.text('Radio'));
    await tester.tap(find.text('Customized'));
    await tester.tap(find.text('Seg B'));
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect([switches, checks, radios, segments, steps], [0, 0, 0, 0, 0]);
    expect(tester.widget<Switch>(find.byType(Switch)).onChanged, isNull);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).onChanged, isNull);
  });

  testWidgets('enabled toggles still change', (tester) async {
    var switches = 0;
    await tester.pumpWidget(_host(DsSwitch(value: false, label: 'Switch', onChanged: (_) => switches++)));
    await tester.tap(find.byType(Switch));
    expect(switches, 1);
  });

  testWidgets('DsDateTimePicker and DsFileDrop disabled ignore interaction', (tester) async {
    var dates = 0;
    var browses = 0;
    await tester.pumpWidget(
      _host(
        Column(
          children: [
            DsDateTimePicker(enabled: false, initialDate: DateTime(2026, 12, 26), onDateChanged: (_) => dates++),
            DsFileDrop(enabled: false, onBrowse: () async {
              browses++;
              return const [];
            }),
          ],
        ),
      ),
    );
    await tester.tap(find.text('15'), warnIfMissed: false);
    await tester.tap(find.text('Browse files'), warnIfMissed: false);
    await tester.pump();
    expect(dates, 0);
    expect(browses, 0);
  });
}
