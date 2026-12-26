import 'package:ds_widgetbook/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final tier in const ['starter', 'shadcn', 'mix', 'material']) {
    testWidgets('Widgetbook mounts cleanly for tier $tier', (tester) async {
      await tester.pumpWidget(DsWidgetbookApp(tier: tier));
      await tester.pump();
      expect(find.byType(DsWidgetbookApp), findsOneWidget);
    });
  }
}
