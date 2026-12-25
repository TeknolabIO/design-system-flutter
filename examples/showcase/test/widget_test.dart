import 'package:ds_showcase/main.dart';
import 'package:ds_showcase/src/showcase_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final tier in ShowcaseTier.values) {
    testWidgets('renders ${tier.slug} tier showcase cleanly', (tester) async {
      await tester.pumpWidget(ShowcaseBootstrap(tier: tier));
      await tester.pumpAndSettle();
      expect(find.textContaining(tier.packageName), findsOneWidget);
    });
  }
}
