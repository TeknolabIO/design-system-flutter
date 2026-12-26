import 'package:ds_foundation/ds_foundation.dart';
import 'package:flutter/material.dart';
import 'package:mix/mix.dart';

/// Named Mix tokens derived from a [BrandConfig].
class DsMixTokens {
  const DsMixTokens._();

  static const primary = ColorToken('ds.color.primary');
  static const secondary = ColorToken('ds.color.secondary');
  static const surface = ColorToken('ds.color.surface');
  static const ink = ColorToken('ds.color.ink');
  static const danger = ColorToken('ds.color.danger');

  static const spaceSm = SpaceToken('ds.space.sm');
  static const spaceMd = SpaceToken('ds.space.md');
  static const spaceLg = SpaceToken('ds.space.lg');

  static const radiusMd = RadiusToken('ds.radius.md');
  static const radiusLg = RadiusToken('ds.radius.lg');

  static Map<ColorToken, Color> colors(BrandConfig brand) => {
        primary: brand.primary,
        secondary: brand.secondary,
        surface: brand.neutrals.surface,
        ink: brand.neutrals.ink,
        danger: brand.semantic.danger,
      };

  static Map<SpaceToken, double> spaces(BrandConfig brand) => {
        spaceSm: brand.spacing.sm,
        spaceMd: brand.spacing.md,
        spaceLg: brand.spacing.lg,
      };

  static Map<RadiusToken, Radius> radii(BrandConfig brand) => {
        radiusMd: Radius.circular(brand.radii.md),
        radiusLg: Radius.circular(brand.radii.lg),
      };
}

/// Installs Mix tokens and the Material brand theme for custom compositions.
class DsMixScope extends StatelessWidget {
  const DsMixScope({
    super.key,
    required this.brand,
    required this.child,
  });

  final BrandConfig brand;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MixScope(
      colors: DsMixTokens.colors(brand),
      spaces: DsMixTokens.spaces(brand),
      radii: DsMixTokens.radii(brand),
      child: Theme(
        data: BrandTheme.light(brand),
        child: DsCatalogScope(look: DsVisualLook.mix, child: child),
      ),
    );
  }
}
