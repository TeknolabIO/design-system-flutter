import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter/material.dart';

/// Visual line that styles the shared catalog.
enum DsVisualLook { starter, shadcn, mix, material }

/// Installs the tier look and contrast mode for catalog widgets below it.
class DsCatalogScope extends InheritedWidget {
  const DsCatalogScope({
    super.key,
    required super.child,
    this.look = DsVisualLook.starter,
    this.contrast = DsContrastMode.normal,
  });

  final DsVisualLook look;
  final DsContrastMode contrast;

  static DsCatalogScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<DsCatalogScope>();
  }

  @override
  bool updateShouldNotify(DsCatalogScope oldWidget) {
    return look != oldWidget.look || contrast != oldWidget.contrast;
  }
}

/// Resolved paint values for the current tier, brightness and contrast.
@immutable
class DsPaint {
  const DsPaint({
    required this.brand,
    required this.colors,
    required this.look,
    required this.radius,
    required this.controlRadius,
    required this.borderWidth,
    required this.focusWidth,
    required this.controlHeight,
    required this.elevation,
  });

  final BrandConfig brand;
  final DsResolvedColors colors;
  final DsVisualLook look;
  final double radius;
  final double controlRadius;
  final double borderWidth;
  final double focusWidth;
  final double controlHeight;
  final double elevation;

  BorderRadius get shape => BorderRadius.circular(radius);
  BorderRadius get controlShape => BorderRadius.circular(controlRadius);

  Color tone(DsTone tone) => colors.tone(tone);

  Color soft(DsTone value) => tone(value).withValues(alpha: colors.isHighContrast ? 0.22 : dsOpacity.soft);

  static DsPaint of(BuildContext context) {
    final brand = context.brand;
    final scope = DsCatalogScope.maybeOf(context);
    final look = scope?.look ?? DsVisualLook.starter;
    final contrast = scope?.contrast ?? DsContrastMode.normal;
    final brightness = Theme.of(context).brightness;
    final colors = brand.resolveColors(brightness: brightness, contrast: contrast);

    final radius = switch (look) {
      DsVisualLook.shadcn => brand.radii.sm,
      DsVisualLook.mix => brand.radii.lg,
      DsVisualLook.material => brand.radii.lg,
      DsVisualLook.starter => brand.radii.md,
    };
    final controlRadius = switch (look) {
      DsVisualLook.material => brand.radii.pill,
      DsVisualLook.shadcn => brand.radii.sm,
      DsVisualLook.mix => brand.radii.md,
      DsVisualLook.starter => brand.radii.md,
    };
    final height = switch (look) {
      DsVisualLook.shadcn => 36.0,
      DsVisualLook.material => 44.0,
      DsVisualLook.mix => 42.0,
      DsVisualLook.starter => 40.0,
    };
    final elevation = look == DsVisualLook.material ? 1.0 : 0.0;

    return DsPaint(
      brand: brand,
      colors: colors,
      look: look,
      radius: radius,
      controlRadius: controlRadius,
      borderWidth: colors.borderWidth,
      focusWidth: colors.focusWidth,
      controlHeight: height,
      elevation: elevation,
    );
  }
}

/// Applies resolved ink and surface colors to descendants.
class DsCatalogCanvas extends StatelessWidget {
  const DsCatalogCanvas({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return ColoredBox(
      color: paint.colors.canvas,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: paint.colors.ink),
        child: IconTheme.merge(
          data: IconThemeData(color: paint.colors.ink),
          child: child,
        ),
      ),
    );
  }
}
