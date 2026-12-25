import 'package:flutter/material.dart';

import 'brand_config.dart';
import 'ds_tokens_extension.dart';

/// Builds Material [ThemeData] from a [BrandConfig].
class BrandTheme {
  const BrandTheme._();

  static ThemeData light(BrandConfig brand) => _build(brand, Brightness.light);

  static ThemeData dark(BrandConfig brand) => _build(brand, Brightness.dark);

  static ThemeData _build(BrandConfig brand, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final neutrals = brand.neutrals;
    final scheme = ColorScheme.fromSeed(
      seedColor: brand.primary,
      brightness: brightness,
      primary: brand.primary,
      secondary: brand.secondary,
      error: brand.semantic.danger,
      surface: dark ? neutrals.surfaceDark : neutrals.surface,
    );

    final typography = Typography.material2021(platform: TargetPlatform.android);
    final textTheme = (dark ? typography.white : typography.black).apply(
      fontFamily: brand.typography.fontFamily,
      bodyColor: dark ? neutrals.inkDark : neutrals.ink,
      displayColor: dark ? neutrals.inkDark : neutrals.ink,
      fontSizeFactor: brand.typography.baseSize / 14,
    );

    final radius = BorderRadius.circular(brand.radii.md);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? neutrals.canvasDark : neutrals.canvas,
      fontFamily: brand.typography.fontFamily,
      textTheme: textTheme,
      dividerColor: dark ? neutrals.borderDark : neutrals.border,
      cardTheme: CardThemeData(
        elevation: 0,
        color: dark ? neutrals.surfaceDark : neutrals.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: dark ? neutrals.borderDark : neutrals.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: radius),
        filled: true,
        fillColor: dark ? neutrals.surfaceDark : neutrals.surface,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: radius),
          minimumSize: const Size(48, 44),
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[DsTokens(brand)],
    );
  }
}
