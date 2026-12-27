import 'package:ds_starter/ds_starter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'DsButton leading widget is sized like the icon and wins over icon',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: BrandTheme.light(const BrandConfig()),
          home: Scaffold(
            body: Column(
              children: [
                DsButton(
                  label: 'With icon',
                  icon: Icons.check,
                  onPressed: () {},
                ),
                DsButton(
                  label: 'With logo',
                  icon: Icons.check,
                  leading: const SizedBox(
                    key: Key('logo'),
                    width: 40,
                    height: 40,
                  ),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.check), findsOneWidget);
      final logo = tester.getRect(find.byKey(const Key('logo')));
      expect(logo.width, lessThanOrEqualTo(18.01));
      expect(logo.height, lessThanOrEqualTo(18.01));
      final iconCenter = tester.getCenter(find.byIcon(Icons.check));
      final logoCenter = tester.getCenter(find.byKey(const Key('logo')));
      final iconLabel = tester.getCenter(find.text('With icon'));
      final logoLabel = tester.getCenter(find.text('With logo'));
      expect(
        (logoLabel.dx - logoCenter.dx - (iconLabel.dx - iconCenter.dx)).abs(),
        lessThan(1.0),
      );
    },
  );
}
