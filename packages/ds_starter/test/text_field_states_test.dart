import 'package:ds_starter/ds_starter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(
      theme: BrandTheme.light(const BrandConfig()),
      home: Scaffold(body: child),
    );

void main() {
  testWidgets('DsTextField defaults are unchanged', (tester) async {
    await tester.pumpWidget(_host(const DsTextField(label: 'Name')));
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.enabled, isTrue);
    expect(field.readOnly, isFalse);
    expect(field.maxLines, 1);
  });

  testWidgets('DsTextField enabled false blocks focus and input', (tester) async {
    final controller = TextEditingController(text: 'inherited');
    await tester.pumpWidget(_host(DsTextField(label: 'Cache max size', controller: controller, enabled: false)));
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.enabled, isFalse);
    expect(field.decoration!.enabled, isFalse);
    await tester.tap(find.byType(TextField), warnIfMissed: false);
    await tester.pump();
    expect(tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus, isFalse);
    await tester.enterText(find.byType(TextField), 'custom');
    expect(controller.text, 'inherited');
  });

  testWidgets('DsTextField readOnly blocks edits but stays focusable', (tester) async {
    final controller = TextEditingController(text: 'node-group-1');
    await tester.pumpWidget(_host(DsTextField(label: 'Node Group ID', controller: controller, readOnly: true)));
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus, isTrue);
    tester.testTextInput.updateEditingValue(const TextEditingValue(text: 'changed'));
    await tester.pump();
    expect(controller.text, 'node-group-1');
  });

  testWidgets('DsTextField multiline grows', (tester) async {
    await tester.pumpWidget(_host(const DsTextField(label: 'Prompt')));
    final single = tester.getSize(find.byType(TextField)).height;
    await tester.pumpWidget(_host(const DsTextField(label: 'Prompt', minLines: 3, maxLines: 6)));
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.keyboardType, TextInputType.multiline);
    expect(field.textInputAction, TextInputAction.newline);
    expect(tester.getSize(find.byType(TextField)).height, greaterThan(single * 1.8));
  });
}
