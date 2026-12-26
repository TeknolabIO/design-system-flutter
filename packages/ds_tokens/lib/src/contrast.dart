import 'package:flutter/material.dart';

import 'brand_config.dart';

/// Preferred appearance. [system] follows the platform brightness.
enum DsThemeMode { light, dark, system }

/// Contrast preference applied on top of light or dark appearance.
enum DsContrastMode { normal, high }

/// Semantic tone shared by chips, badges, metrics, toasts and progress.
enum DsTone { neutral, primary, secondary, success, warning, danger, info }

/// Opacity steps used by disabled, muted, hover and overlay treatments.
@immutable
class DsOpacity {
  const DsOpacity({
    this.disabled = 0.46,
    this.muted = 0.72,
    this.hover = 0.08,
    this.pressed = 0.14,
    this.overlay = 0.48,
    this.soft = 0.12,
  });

  final double disabled;
  final double muted;
  final double hover;
  final double pressed;
  final double overlay;
  final double soft;
}

/// Resolves [DsThemeMode] against a platform [Brightness].
Brightness resolveDsBrightness(DsThemeMode mode, Brightness platform) {
  switch (mode) {
    case DsThemeMode.light:
      return Brightness.light;
    case DsThemeMode.dark:
      return Brightness.dark;
    case DsThemeMode.system:
      return platform;
  }
}

/// Colors resolved for one brightness and contrast combination.
@immutable
class DsResolvedColors {
  const DsResolvedColors({
    required this.brightness,
    required this.contrast,
    required this.ink,
    required this.muted,
    required this.border,
    required this.surface,
    required this.canvas,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.focus,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.borderWidth,
    required this.focusWidth,
  });

  final Brightness brightness;
  final DsContrastMode contrast;
  final Color ink;
  final Color muted;
  final Color border;
  final Color surface;
  final Color canvas;
  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color focus;
  final Color success;
  final Color warning;
  final Color danger;
  final Color info;
  final double borderWidth;
  final double focusWidth;

  bool get isHighContrast => contrast == DsContrastMode.high;
  bool get isDark => brightness == Brightness.dark;

  Color tone(DsTone tone) {
    switch (tone) {
      case DsTone.neutral:
        return muted;
      case DsTone.primary:
        return primary;
      case DsTone.secondary:
        return secondary;
      case DsTone.success:
        return success;
      case DsTone.warning:
        return warning;
      case DsTone.danger:
        return danger;
      case DsTone.info:
        return info;
    }
  }
}

Color _onColor(Color background) {
  return background.computeLuminance() > 0.45
      ? const Color(0xFF0A0A0A)
      : const Color(0xFFFFFFFF);
}

Color _strengthen(Color color, Brightness brightness) {
  final hsl = HSLColor.fromColor(color);
  if (brightness == Brightness.dark) {
    return hsl.withLightness((hsl.lightness + 0.18).clamp(0.0, 0.96)).toColor();
  }
  return hsl.withLightness((hsl.lightness - 0.16).clamp(0.04, 1.0)).toColor();
}

/// Resolves brand colors for light/dark and normal/high contrast.
extension DsContrastResolver on BrandConfig {
  DsResolvedColors resolveColors({
    Brightness brightness = Brightness.light,
    DsContrastMode contrast = DsContrastMode.normal,
  }) {
    final dark = brightness == Brightness.dark;
    final high = contrast == DsContrastMode.high;
    var ink = dark ? neutrals.inkDark : neutrals.ink;
    var muted = dark ? neutrals.mutedDark : neutrals.muted;
    var border = dark ? neutrals.borderDark : neutrals.border;
    var surface = dark ? neutrals.surfaceDark : neutrals.surface;
    var canvas = dark ? neutrals.canvasDark : neutrals.canvas;
    var primaryColor = primary;
    var secondaryColor = secondary;
    var success = semantic.success;
    var warning = semantic.warning;
    var danger = semantic.danger;
    var info = semantic.info;

    if (high) {
      ink = dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
      muted = dark ? const Color(0xFFF3F4F6) : const Color(0xFF111827);
      border = ink;
      surface = dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
      canvas = dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
      primaryColor = _strengthen(primaryColor, brightness);
      secondaryColor = _strengthen(secondaryColor, brightness);
      success = _strengthen(success, brightness);
      warning = _strengthen(warning, brightness);
      danger = _strengthen(danger, brightness);
      info = _strengthen(info, brightness);
      if (dark) {
        primaryColor = HSLColor.fromColor(primaryColor)
            .withLightness(
              HSLColor.fromColor(primaryColor).lightness.clamp(0.72, 0.92),
            )
            .toColor();
      }
    }

    return DsResolvedColors(
      brightness: brightness,
      contrast: contrast,
      ink: ink,
      muted: muted,
      border: border,
      surface: surface,
      canvas: canvas,
      primary: primaryColor,
      onPrimary: _onColor(primaryColor),
      secondary: secondaryColor,
      focus: high ? ink : primaryColor,
      success: success,
      warning: warning,
      danger: danger,
      info: info,
      borderWidth: high ? 2 : 1,
      focusWidth: high ? 3 : 2,
    );
  }
}

/// Shared opacity scale. Kept as a const so tiers can read it without context.
const DsOpacity dsOpacity = DsOpacity();
