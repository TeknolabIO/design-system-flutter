import 'package:ds_shadcn/ds_shadcn.dart';
import 'package:ds_showcase/main.dart';
import 'package:ds_showcase/src/showcase_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final tier in ShowcaseTier.values) {
    testWidgets('renders ${tier.slug} tier showcase cleanly', (tester) async {
      await tester.pumpWidget(ShowcaseBootstrap(tier: tier));
      await tester.pumpAndSettle();
      expect(find.textContaining(tier.packageName), findsOneWidget);
    });
  }

  testWidgets('shadcn dark-mode login keeps Skip to Dashboard and Continue high-contrast', (tester) async {
    await tester.pumpWidget(const ShowcaseBootstrap(tier: ShowcaseTier.shadcn));
    await tester.pumpAndSettle();

    // Switch to dark mode and Login view
    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Skip to Dashboard'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);

    final skipContext = tester.element(find.text('Skip to Dashboard'));
    final shadTheme = ShadTheme.of(skipContext);
    final outlineFg = shadTheme.outlineButtonTheme.foregroundColor!;
    expect(outlineFg.computeLuminance(), greaterThan(0.8));
    expect(
      ShadcnBrandBridge.contrastRatio(outlineFg, shadTheme.colorScheme.card),
      greaterThanOrEqualTo(7.0),
    );
    expect(
      ShadcnBrandBridge.contrastRatio(
        shadTheme.colorScheme.primary,
        shadTheme.colorScheme.primaryForeground,
      ),
      greaterThanOrEqualTo(4.5),
    );
  });
}
