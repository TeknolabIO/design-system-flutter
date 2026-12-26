import 'package:ds_shadcn/ds_shadcn.dart';
import 'package:ds_showcase/main.dart';
import 'package:ds_showcase/src/showcase_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
    final continueContext = tester.element(find.text('Continue'));
    final shadTheme = ShadTheme.of(skipContext);

    final skipRendered = tester
        .renderObject<RenderParagraph>(find.text('Skip to Dashboard'))
        .text
        .style
        ?.color;
    final continueRendered = tester
        .renderObject<RenderParagraph>(find.text('Continue'))
        .text
        .style
        ?.color;
    final skipDefault = DefaultTextStyle.of(skipContext).style.color;
    final continueDefault = DefaultTextStyle.of(continueContext).style.color;

    expect(skipRendered, isNotNull);
    expect(skipRendered!.computeLuminance(), greaterThan(0.7));
    expect(skipDefault, isNotNull);
    expect(skipDefault!.computeLuminance(), greaterThan(0.7));
    expect(
      ShadcnBrandBridge.contrastRatio(skipRendered, shadTheme.colorScheme.card),
      greaterThanOrEqualTo(4.5),
    );

    final continueBg = shadTheme.primaryButtonTheme.backgroundColor!;
    expect(continueRendered, isNotNull);
    expect(continueDefault, isNotNull);
    expect(
      ShadcnBrandBridge.contrastRatio(continueBg, continueRendered!),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      ShadcnBrandBridge.contrastRatio(continueBg, continueDefault!),
      greaterThanOrEqualTo(4.5),
    );
    // Dark Zinc primary must invert to a light fill, not stay #18181B.
    expect(continueBg.computeLuminance(), greaterThan(0.7));
  });
}
