import 'package:ds_shadcn/ds_shadcn.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import 'src/brand_presets.dart';
import 'src/catalog_stories.dart';
import 'src/tier_stories.dart';
import 'src/tokens_stories.dart';

const String kDsTier = String.fromEnvironment('DS_TIER', defaultValue: 'shadcn');

void main() {
  runApp(const DsWidgetbookApp(tier: kDsTier));
}

class DsWidgetbookApp extends StatelessWidget {
  const DsWidgetbookApp({super.key, required this.tier});

  final String tier;

  @override
  Widget build(BuildContext context) {
    final isMaterialTier = tier == 'material';
    final isShadcnTier = tier == 'shadcn';

    return Widgetbook.material(
      directories: [
        buildTokensFolder(),
        ...buildTierDirectories(tier),
        ...buildCatalogFolders(),
      ],
      addons: [
        ThemeAddon<WbThemePreset>(
          themes: [
            for (final preset in wbThemePresets)
              WidgetbookTheme<WbThemePreset>(
                name: preset.name,
                data: preset,
              ),
          ],
          themeBuilder: (context, preset, child) {
            final materialTheme = preset.toMaterialTheme(isMaterialTier: isMaterialTier);
            Widget wrapped = Theme(
              data: materialTheme,
              child: ColoredBox(
                color: materialTheme.scaffoldBackgroundColor,
                child: DefaultTextStyle(
                  style: materialTheme.textTheme.bodyMedium ?? const TextStyle(),
                  child: child,
                ),
              ),
            );
            if (isShadcnTier) {
              wrapped = ShadTheme(
                data: ShadcnBrandBridge.theme(
                  preset.brand,
                  brightness: preset.brightness,
                ),
                child: wrapped,
              );
            }
            return DsCatalogScope(
              look: catalogLookForTier(tier),
              child: wrapped,
            );
          },
        ),
        ViewportAddon([
          Viewports.none,
          IosViewports.iPhone13,
          IosViewports.iPad,
          MacosViewports.macbookPro,
          MacosViewports.desktop,
        ]),
      ],
    );
  }
}
