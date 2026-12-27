import 'package:ds_starter/ds_starter.dart';
import 'package:flutter/material.dart';

/// Visual density presets inspired by catalog-ready Material 3 admin layouts.
enum DsMaterialPreset { comfortable, compact, highContrast }

/// Builds Material 3 themes from [BrandConfig] plus a catalog preset.
class DsMaterialThemes {
  const DsMaterialThemes._();

  static ThemeData light(
    BrandConfig brand, {
    DsMaterialPreset preset = DsMaterialPreset.comfortable,
  }) {
    return _apply(BrandTheme.light(brand), preset);
  }

  static ThemeData dark(
    BrandConfig brand, {
    DsMaterialPreset preset = DsMaterialPreset.comfortable,
  }) {
    return _apply(BrandTheme.dark(brand), preset);
  }

  static ThemeData _apply(ThemeData theme, DsMaterialPreset preset) {
    switch (preset) {
      case DsMaterialPreset.comfortable:
        return theme.copyWith(visualDensity: VisualDensity.comfortable);
      case DsMaterialPreset.compact:
        return theme.copyWith(visualDensity: VisualDensity.compact);
      case DsMaterialPreset.highContrast:
        return theme.copyWith(
          visualDensity: VisualDensity.standard,
          colorScheme: theme.colorScheme.copyWith(
            outline: theme.colorScheme.onSurface,
          ),
        );
    }
  }
}

/// Material 3 app that reuses the restricted admin templates.
class DsMaterialApp extends StatelessWidget {
  const DsMaterialApp({
    super.key,
    required this.brand,
    required this.home,
    this.preset = DsMaterialPreset.comfortable,
  });

  final BrandConfig brand;
  final Widget home;
  final DsMaterialPreset preset;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: brand.brandName,
      theme: DsMaterialThemes.light(brand, preset: preset),
      darkTheme: DsMaterialThemes.dark(brand, preset: preset),
      home: DsCatalogScope(look: DsVisualLook.material, child: home),
    );
  }
}

/// Catalog-ready admin shell. Structure stays the starter shell; density comes
/// from the selected Material preset.
class DsMaterialAdminShell extends StatelessWidget {
  const DsMaterialAdminShell({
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
