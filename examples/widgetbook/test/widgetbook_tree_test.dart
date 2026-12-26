import 'package:ds_widgetbook/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook/widgetbook.dart';

void main() {
  test('every tier exposes the exact 7 unified numbered folders with zero duplicates', () {
    const expected = <String>[
      '01. Foundations & Theme',
      '02. Atoms',
      '03. Molecules',
      '04. States',
      '05. Organisms',
      '06. Charts & Media',
      '07. Templates & Pages',
    ];
    for (final tier in const ['shadcn', 'starter', 'mix', 'material']) {
      final dirs = buildUnifiedDirectories(tier);
      final names = dirs.whereType<WidgetbookFolder>().map((f) => f.name).toList();
      expect(names, expected, reason: 'Tier $tier folder mismatch');
      expect(names.toSet().length, names.length, reason: 'Duplicate folders in tier $tier');
      for (final folder in dirs.whereType<WidgetbookFolder>()) {
        expect(folder.children, isNotEmpty, reason: 'Empty folder ${folder.name} in tier $tier');
      }
    }
  });
}
