import 'package:ds_shadcn/ds_shadcn.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ShadcnBrandBridge dark-mode contrast', () {
    test('inverts dark Zinc primary to light surface with dark foreground', () {
      const zinc = BrandConfig(
        brandName: 'Zinc Workspace',
        primary: Color(0xFF18181B),
        secondary: Color(0xFF52525B),
      );
      final scheme = ShadcnBrandBridge.colorScheme(
        zinc,
        brightness: Brightness.dark,
      );

      expect(scheme.primary.computeLuminance(), greaterThan(0.8));
      expect(scheme.primaryForeground.computeLuminance(), lessThan(0.1));
      expect(
        ShadcnBrandBridge.contrastRatio(scheme.primary, scheme.primaryForeground),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        ShadcnBrandBridge.contrastRatio(scheme.primary, scheme.card),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('maintains high contrast for saturated dark brand primary', () {
      const teknolab = BrandConfig(
        brandName: 'Teknolab Console',
        primary: Color(0xFF1D4ED8),
        secondary: Color(0xFF0F766E),
      );
      final scheme = ShadcnBrandBridge.colorScheme(
        teknolab,
        brightness: Brightness.dark,
      );

      expect(
        ShadcnBrandBridge.contrastRatio(scheme.primary, scheme.primaryForeground),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        ShadcnBrandBridge.contrastRatio(scheme.primary, scheme.card),
        greaterThanOrEqualTo(3.5),
      );
    });

    test('outline and ghost button foregrounds stay crisp in dark mode', () {
      const zinc = BrandConfig(
        brandName: 'Zinc Workspace',
        primary: Color(0xFF18181B),
        secondary: Color(0xFF52525B),
      );
      final theme = ShadcnBrandBridge.theme(zinc, brightness: Brightness.dark);

      final outlineFg = theme.outlineButtonTheme.foregroundColor!;
      final ghostFg = theme.ghostButtonTheme.foregroundColor!;
      expect(outlineFg.computeLuminance(), greaterThan(0.8));
      expect(ghostFg.computeLuminance(), greaterThan(0.8));
      expect(
        ShadcnBrandBridge.contrastRatio(outlineFg, theme.colorScheme.card),
        greaterThanOrEqualTo(7.0),
      );
    });

    testWidgets('renders dark-mode outline and primary buttons with readable contrast', (tester) async {
      const zinc = BrandConfig(
        brandName: 'Zinc Workspace',
        primary: Color(0xFF18181B),
        secondary: Color(0xFF52525B),
      );
      await tester.pumpWidget(
        ShadcnBrandApp(
          brand: zinc,
          brightness: Brightness.dark,
          home: Scaffold(
            body: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShadButton.outline(
                    onPressed: () {},
                    child: const Text('Skip to Dashboard'),
                  ),
                  const SizedBox(width: 8),
                  ShadButton(
                    onPressed: () {},
                    child: const Text('Continue'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Skip to Dashboard'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
    });
  });
}
