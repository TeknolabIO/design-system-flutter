import 'package:flutter/material.dart';

import 'brand_config.dart';

/// Theme extension that carries the full [BrandConfig] through the widget tree.
@immutable
class DsTokens extends ThemeExtension<DsTokens> {
  const DsTokens(this.brand);

  final BrandConfig brand;

  @override
  DsTokens copyWith({BrandConfig? brand}) => DsTokens(brand ?? this.brand);

  @override
  DsTokens lerp(ThemeExtension<DsTokens>? other, double t) {
    if (other is! DsTokens) return this;
    return t < 0.5 ? this : other;
  }
}

/// Reads design tokens from a [BuildContext].
extension DsTokensContext on BuildContext {
  /// Tokens attached to the current theme, or defaults when none were installed.
  DsTokens get dsTokens =>
      Theme.of(this).extension<DsTokens>() ?? const DsTokens(BrandConfig());

  BrandConfig get brand => dsTokens.brand;
}
