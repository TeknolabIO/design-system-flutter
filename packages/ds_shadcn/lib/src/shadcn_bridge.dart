import 'dart:math' as math;

import 'package:ds_starter/ds_starter.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Maps a [BrandConfig] to a shadcn color scheme and theme with WCAG-safe
/// dark-mode contrast (including dark or achromatic brand primaries like Zinc).
class ShadcnBrandBridge {
  const ShadcnBrandBridge._();

  static double contrastRatio(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    final lighter = math.max(la, lb);
    final darker = math.min(la, lb);
    return (lighter + 0.05) / (darker + 0.05);
  }

  static Color _contrastingForeground(
    Color background, {
    required Color light,
    required Color dark,
  }) {
    return contrastRatio(light, background) >= contrastRatio(dark, background)
        ? light
        : dark;
  }

  static Color _resolveDarkPrimary(Color raw, Color darkSurface, Color inkDark) {
    // Near-black / achromatic dark brand primaries (e.g. Zinc #18181B) invert
    // to a crisp light surface in dark mode, matching canonical shadcn/ui.
    if (raw.computeLuminance() < 0.06) {
      return inkDark;
    }
    if (contrastRatio(raw, darkSurface) >= 3.5) {
      return raw;
    }
    final hsl = HSLColor.fromColor(raw);
    return hsl.withLightness(math.max(hsl.lightness, 0.62)).toColor();
  }

  static ShadColorScheme colorScheme(
    BrandConfig brand, {
    Brightness brightness = Brightness.light,
  }) {
    final dark = brightness == Brightness.dark;
    final neutrals = brand.neutrals;
    final background = dark ? neutrals.canvasDark : neutrals.canvas;
    final foreground = dark ? neutrals.inkDark : neutrals.ink;
    final surface = dark ? neutrals.surfaceDark : neutrals.surface;
    final border = dark ? neutrals.borderDark : neutrals.border;
    final muted = dark ? neutrals.mutedDark : neutrals.muted;

    final primary = dark
        ? _resolveDarkPrimary(brand.primary, surface, neutrals.inkDark)
        : brand.primary;
    final primaryForeground = _contrastingForeground(
      primary,
      light: Colors.white,
      dark: neutrals.ink,
    );

    final secondary = dark
        ? _resolveDarkPrimary(brand.secondary, surface, neutrals.borderDark)
        : brand.secondary;
    final secondaryForeground = _contrastingForeground(
      secondary,
      light: Colors.white,
      dark: neutrals.ink,
    );

    final accent = dark ? neutrals.borderDark : neutrals.canvas;
    final accentForeground = dark ? neutrals.inkDark : neutrals.ink;

    return ShadColorScheme(
      background: background,
      foreground: foreground,
      card: surface,
      cardForeground: foreground,
      popover: surface,
      popoverForeground: foreground,
      primary: primary,
      primaryForeground: primaryForeground,
      secondary: secondary,
      secondaryForeground: secondaryForeground,
      muted: border,
      mutedForeground: muted,
      accent: accent,
      accentForeground: accentForeground,
      destructive: brand.semantic.danger,
      destructiveForeground: Colors.white,
      border: border,
      input: border,
      ring: primary,
      selection: primary.withValues(alpha: 0.24),
    );
  }

  static ShadThemeData theme(
    BrandConfig brand, {
    Brightness brightness = Brightness.light,
  }) {
    final scheme = colorScheme(brand, brightness: brightness);
    final radius = BorderRadius.circular(brand.radii.md);
    return ShadThemeData(
      brightness: brightness,
      colorScheme: scheme,
      radius: radius,
      outlineButtonTheme: ShadButtonTheme(
        foregroundColor: scheme.foreground,
        hoverForegroundColor: scheme.accentForeground,
        hoverBackgroundColor: scheme.accent,
        decoration: ShadDecoration(
          border: ShadBorder.all(
            radius: radius,
            color: scheme.input,
            width: 1,
          ),
        ),
      ),
      ghostButtonTheme: ShadButtonTheme(
        foregroundColor: scheme.foreground,
        hoverForegroundColor: scheme.accentForeground,
        hoverBackgroundColor: scheme.accent,
      ),
    );
  }
}

/// App root for the minimalist tier.
class ShadcnBrandApp extends StatelessWidget {
  const ShadcnBrandApp({
    super.key,
    required this.brand,
    required this.home,
    this.brightness = Brightness.light,
  });

  final BrandConfig brand;
  final Widget home;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final dark = brightness == Brightness.dark;
    return ShadApp(
      title: brand.brandName,
      localizationsDelegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      theme: ShadcnBrandBridge.theme(brand, brightness: brightness),
      home: Theme(
        data: dark ? BrandTheme.dark(brand) : BrandTheme.light(brand),
        child: DsCatalogScope(look: DsVisualLook.shadcn, child: home),
      ),
    );
  }
}

/// Admin shell adapter that keeps the restricted shell structure while the
/// surrounding app uses shadcn_ui theming.
class ShadcnAdminShellAdapter extends StatelessWidget {
  const ShadcnAdminShellAdapter({
    super.key,
    required this.sections,
    required this.selectedSectionId,
    required this.onSectionSelected,
    required this.body,
    this.selectedOptionId,
    this.onOptionSelected,
    this.title,
    this.railSubmenuBehavior = DsRailSubmenuBehavior.flyout,
    this.sideNavStyleMode,
    this.onSideNavStyleModeChanged,
    this.sideNavWidth,
    this.onSideNavWidthChanged,
    this.sideNavHidden,
    this.onSideNavHiddenChanged,
  });

  final List<DsNavSection> sections;
  final String selectedSectionId;
  final ValueChanged<String> onSectionSelected;
  final String? selectedOptionId;
  final ValueChanged<String>? onOptionSelected;
  final Widget body;
  final String? title;

  /// Group behavior in the large-icon rail style of the side menu.
  final DsRailSubmenuBehavior railSubmenuBehavior;
  final DsSideNavStyleMode? sideNavStyleMode;
  final ValueChanged<DsSideNavStyleMode>? onSideNavStyleModeChanged;
  final double? sideNavWidth;
  final ValueChanged<double>? onSideNavWidthChanged;
  final bool? sideNavHidden;
  final ValueChanged<bool>? onSideNavHiddenChanged;

  @override
  Widget build(BuildContext context) {
    return DsAdminShell(
      sections: sections,
      selectedSectionId: selectedSectionId,
      onSectionSelected: onSectionSelected,
      selectedOptionId: selectedOptionId,
      onOptionSelected: onOptionSelected,
      title: title,
      railSubmenuBehavior: railSubmenuBehavior,
      sideNavStyleMode: sideNavStyleMode,
      onSideNavStyleModeChanged: onSideNavStyleModeChanged,
      sideNavWidth: sideNavWidth,
      onSideNavWidthChanged: onSideNavWidthChanged,
      sideNavHidden: sideNavHidden,
      onSideNavHiddenChanged: onSideNavHiddenChanged,
      body: body,
    );
  }
}
