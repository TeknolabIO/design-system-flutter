import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('basic config keeps brand colors', () {
    final brand = BrandConfig.basic(
      brandName: 'Acme',
      primary: const Color(0xFF112233),
      secondary: const Color(0xFF445566),
    );
    expect(brand.brandName, 'Acme');
    expect(formatHexColor(brand.primary), '#112233');
    expect(brand.spacing.md, 16);
  });

  test('parses hex colors', () {
    expect(parseHexColor('#abc'), const Color(0xFFAABBCC));
    expect(parseHexColor('112233'), const Color(0xFF112233));
  });

  test('classifies breakpoints', () {
    const breakpoints = BrandBreakpoints();
    expect(breakpoints.classify(390), DsWindowClass.compact);
    expect(breakpoints.classify(800), DsWindowClass.medium);
    expect(breakpoints.classify(1200), DsWindowClass.expanded);
    expect(breakpoints.classify(1600), DsWindowClass.large);
  });

  test('theme installs token extension', () {
    final theme = BrandTheme.light(const BrandConfig(brandName: 'Acme'));
    expect(theme.extension<DsTokens>()?.brand.brandName, 'Acme');
    expect(theme.useMaterial3, isTrue);
  });
}
