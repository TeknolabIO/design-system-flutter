import 'package:flutter/material.dart';

/// Semantic colors that do not change with the brand hue.
@immutable
class BrandSemanticColors {
  const BrandSemanticColors({
    this.success = const Color(0xFF1B7F4E),
    this.warning = const Color(0xFFB86E00),
    this.danger = const Color(0xFFB42318),
    this.info = const Color(0xFF175CD3),
  });

  final Color success;
  final Color warning;
  final Color danger;
  final Color info;
}

/// Neutral scale used for text, borders and surfaces.
@immutable
class BrandNeutralColors {
  const BrandNeutralColors({
    this.ink = const Color(0xFF111827),
    this.muted = const Color(0xFF4B5563),
    this.border = const Color(0xFFE5E7EB),
    this.surface = const Color(0xFFFFFFFF),
    this.canvas = const Color(0xFFF8FAFC),
    this.inkDark = const Color(0xFFF9FAFB),
    this.mutedDark = const Color(0xFFD1D5DB),
    this.borderDark = const Color(0xFF374151),
    this.surfaceDark = const Color(0xFF111827),
    this.canvasDark = const Color(0xFF0B1220),
  });

  final Color ink;
  final Color muted;
  final Color border;
  final Color surface;
  final Color canvas;
  final Color inkDark;
  final Color mutedDark;
  final Color borderDark;
  final Color surfaceDark;
  final Color canvasDark;
}

/// Typography choices a consuming project may override.
@immutable
class BrandTypography {
  const BrandTypography({
    this.fontFamily,
    this.displayFontFamily,
    this.baseSize = 14,
  });

  /// Body font family. Null keeps the platform default.
  final String? fontFamily;

  /// Optional display family for titles. Falls back to [fontFamily].
  final String? displayFontFamily;

  /// Base body size in logical pixels.
  final double baseSize;
}

/// Spacing scale in logical pixels.
@immutable
class BrandSpacing {
  const BrandSpacing({
    this.xs = 4,
    this.sm = 8,
    this.md = 16,
    this.lg = 24,
    this.xl = 32,
    this.xxl = 48,
  });

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
}

/// Corner radii in logical pixels.
@immutable
class BrandRadii {
  const BrandRadii({
    this.sm = 6,
    this.md = 10,
    this.lg = 16,
    this.pill = 999,
  });

  final double sm;
  final double md;
  final double lg;
  final double pill;
}

/// Layout breakpoints in logical pixels.
@immutable
class BrandBreakpoints {
  const BrandBreakpoints({
    this.medium = 600,
    this.expanded = 1024,
    this.large = 1440,
  });

  final double medium;
  final double expanded;
  final double large;

  DsWindowClass classify(double width) {
    if (width < medium) return DsWindowClass.compact;
    if (width < expanded) return DsWindowClass.medium;
    if (width < large) return DsWindowClass.expanded;
    return DsWindowClass.large;
  }
}

/// Responsive window class used by admin shells.
enum DsWindowClass { compact, medium, expanded, large }

/// Single brand configuration consumed by every tier.
///
/// A restricted project usually sets only [brandName], [primary] and
/// [secondary]. Every other field has a usable default.
@immutable
class BrandConfig {
  const BrandConfig({
    this.brandName = 'Teknolab',
    this.primary = const Color(0xFF1D4ED8),
    this.secondary = const Color(0xFF0F766E),
    this.neutrals = const BrandNeutralColors(),
    this.semantic = const BrandSemanticColors(),
    this.typography = const BrandTypography(),
    this.spacing = const BrandSpacing(),
    this.radii = const BrandRadii(),
    this.breakpoints = const BrandBreakpoints(),
  });

  final String brandName;
  final Color primary;
  final Color secondary;
  final BrandNeutralColors neutrals;
  final BrandSemanticColors semantic;
  final BrandTypography typography;
  final BrandSpacing spacing;
  final BrandRadii radii;
  final BrandBreakpoints breakpoints;

  /// Minimal configuration used by restricted tiers.
  factory BrandConfig.basic({
    required String brandName,
    required Color primary,
    required Color secondary,
    String? fontFamily,
  }) {
    return BrandConfig(
      brandName: brandName,
      primary: primary,
      secondary: secondary,
      typography: BrandTypography(fontFamily: fontFamily),
    );
  }

  BrandConfig copyWith({
    String? brandName,
    Color? primary,
    Color? secondary,
    BrandNeutralColors? neutrals,
    BrandSemanticColors? semantic,
    BrandTypography? typography,
    BrandSpacing? spacing,
    BrandRadii? radii,
    BrandBreakpoints? breakpoints,
  }) {
    return BrandConfig(
      brandName: brandName ?? this.brandName,
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      neutrals: neutrals ?? this.neutrals,
      semantic: semantic ?? this.semantic,
      typography: typography ?? this.typography,
      spacing: spacing ?? this.spacing,
      radii: radii ?? this.radii,
      breakpoints: breakpoints ?? this.breakpoints,
    );
  }

  /// Parses the minimal map produced by the MCP token generator.
  ///
  /// Accepted keys: brandName, primary, secondary, fontFamily.
  /// Colors are #RRGGBB strings.
  factory BrandConfig.fromBasicMap(Map<String, Object?> map) {
    return BrandConfig.basic(
      brandName: (map['brandName'] as String?) ?? 'Teknolab',
      primary: parseHexColor(map['primary'] as String? ?? '#1D4ED8'),
      secondary: parseHexColor(map['secondary'] as String? ?? '#0F766E'),
      fontFamily: map['fontFamily'] as String?,
    );
  }
}

/// Parses #RGB, #RRGGBB or #AARRGGBB.
Color parseHexColor(String input) {
  var hex = input.trim();
  if (hex.startsWith('#')) hex = hex.substring(1);
  if (hex.length == 3) {
    hex = hex.split('').map((c) => '$c$c').join();
  }
  if (hex.length == 6) hex = 'FF$hex';
  if (hex.length != 8) {
    throw FormatException('Expected #RRGGBB color, got $input');
  }
  return Color(int.parse(hex, radix: 16));
}

/// Formats a color as #RRGGBB.
String formatHexColor(Color color) {
  final value = color.toARGB32() & 0xFFFFFF;
  final hex = value.toRadixString(16).padLeft(6, '0').toUpperCase();
  return '#$hex';
}
