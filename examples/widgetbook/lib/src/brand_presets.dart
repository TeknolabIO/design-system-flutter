import 'package:ds_material/ds_material.dart';
import 'package:flutter/material.dart';

@immutable
class WbThemePreset {
  const WbThemePreset({
    required this.name,
    required this.brand,
    required this.brightness,
    this.materialPreset = DsMaterialPreset.comfortable,
  });

  final String name;
  final BrandConfig brand;
  final Brightness brightness;
  final DsMaterialPreset materialPreset;

  ThemeData toMaterialTheme({required bool isMaterialTier}) {
    if (isMaterialTier) {
      return brightness == Brightness.dark
          ? DsMaterialThemes.dark(brand, preset: materialPreset)
          : DsMaterialThemes.light(brand, preset: materialPreset);
    }
    return brightness == Brightness.dark
        ? BrandTheme.dark(brand)
        : BrandTheme.light(brand);
  }
}

final List<WbThemePreset> wbThemePresets = [
  WbThemePreset(
    name: 'Cobalt Dark',
    brand: BrandConfig.basic(
      brandName: 'Teknolab Cobalt',
      primary: parseHexColor('#3B82F6'),
      secondary: parseHexColor('#14B8A6'),
    ),
    brightness: Brightness.dark,
  ),
  WbThemePreset(
    name: 'Cobalt Light',
    brand: BrandConfig.basic(
      brandName: 'Teknolab Cobalt',
      primary: parseHexColor('#1D4ED8'),
      secondary: parseHexColor('#0F766E'),
    ),
    brightness: Brightness.light,
  ),
  WbThemePreset(
    name: 'Zinc Dark (shadcn)',
    brand: BrandConfig.basic(
      brandName: 'Teknolab Zinc',
      primary: parseHexColor('#18181B'),
      secondary: parseHexColor('#3F3F46'),
    ),
    brightness: Brightness.dark,
  ),
  WbThemePreset(
    name: 'Zinc Light (shadcn)',
    brand: BrandConfig.basic(
      brandName: 'Teknolab Zinc',
      primary: parseHexColor('#18181B'),
      secondary: parseHexColor('#52525B'),
    ),
    brightness: Brightness.light,
  ),
  WbThemePreset(
    name: 'Emerald Dark',
    brand: BrandConfig.basic(
      brandName: 'Teknolab Emerald',
      primary: parseHexColor('#10B981'),
      secondary: parseHexColor('#0EA5E9'),
    ),
    brightness: Brightness.dark,
  ),
  WbThemePreset(
    name: 'Emerald Light',
    brand: BrandConfig.basic(
      brandName: 'Teknolab Emerald',
      primary: parseHexColor('#059669'),
      secondary: parseHexColor('#0284C7'),
    ),
    brightness: Brightness.light,
  ),
  WbThemePreset(
    name: 'Violet Dark',
    brand: BrandConfig.basic(
      brandName: 'Teknolab Violet',
      primary: parseHexColor('#8B5CF6'),
      secondary: parseHexColor('#EC4899'),
    ),
    brightness: Brightness.dark,
  ),
  WbThemePreset(
    name: 'Amber Light',
    brand: BrandConfig.basic(
      brandName: 'Teknolab Amber',
      primary: parseHexColor('#D97706'),
      secondary: parseHexColor('#B45309'),
    ),
    brightness: Brightness.light,
  ),
];
