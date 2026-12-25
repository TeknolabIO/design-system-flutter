import 'package:ds_starter/ds_starter.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Maps a [BrandConfig] to a shadcn color scheme and theme.
class ShadcnBrandBridge {
  const ShadcnBrandBridge._();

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

    return ShadColorScheme(
      background: background,
      foreground: foreground,
      card: surface,
      cardForeground: foreground,
      popover: surface,
      popoverForeground: foreground,
      primary: brand.primary,
      primaryForeground: Colors.white,
      secondary: brand.secondary,
      secondaryForeground: Colors.white,
      muted: border,
      mutedForeground: muted,
      accent: brand.secondary,
      accentForeground: Colors.white,
      destructive: brand.semantic.danger,
      destructiveForeground: Colors.white,
      border: border,
      input: border,
      ring: brand.primary,
      selection: brand.primary.withValues(alpha: 0.24),
    );
  }

  static ShadThemeData theme(
    BrandConfig brand, {
    Brightness brightness = Brightness.light,
  }) {
    return ShadThemeData(
      brightness: brightness,
      colorScheme: colorScheme(brand, brightness: brightness),
      radius: BorderRadius.circular(brand.radii.md),
    );
  }
}

/// App root for the minimalist tier.
class ShadcnBrandApp extends StatelessWidget {
  const ShadcnBrandApp({
    super.key,
    required this.brand,
    required this.home,
  });

  final BrandConfig brand;
  final Widget home;

  @override
  Widget build(BuildContext context) {
    return ShadApp(
      title: brand.brandName,
      theme: ShadcnBrandBridge.theme(brand),
      darkTheme: ShadcnBrandBridge.theme(brand, brightness: Brightness.dark),
      home: Theme(
        data: BrandTheme.light(brand),
        child: home,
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
  });

  final List<DsNavSection> sections;
  final String selectedSectionId;
  final ValueChanged<String> onSectionSelected;
  final String? selectedOptionId;
  final ValueChanged<String>? onOptionSelected;
  final Widget body;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return DsAdminShell(
      sections: sections,
      selectedSectionId: selectedSectionId,
      onSectionSelected: onSectionSelected,
      selectedOptionId: selectedOptionId,
      onOptionSelected: onOptionSelected,
      title: title,
      body: body,
    );
  }
}
