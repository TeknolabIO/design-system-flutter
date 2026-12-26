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

List<WidgetbookNode> buildUnifiedDirectories(String tier) {
  final tokensFolder = buildTokensFolder();
  final tierNodes = buildTierDirectories(tier);

  final tierAtoms = <WidgetbookNode>[];
  final tierMolecules = <WidgetbookNode>[];
  final tierStates = <WidgetbookNode>[];
  final tierOrganisms = <WidgetbookNode>[];
  final tierTemplates = <WidgetbookNode>[];

  for (final node in tierNodes) {
    if (node is! WidgetbookFolder) continue;
    final name = node.name;
    final children = node.children ?? const <WidgetbookNode>[];
    if (name.startsWith('02.')) {
      tierAtoms.addAll(children);
    } else if (name.startsWith('03.')) {
      for (final child in children) {
        if (child.name == 'DsDataTable') {
          tierOrganisms.add(child);
        } else {
          tierMolecules.add(child);
        }
      }
    } else if (name.startsWith('04.')) {
      tierStates.addAll(children);
    } else if (name.startsWith('05.')) {
      tierTemplates.addAll(children);
    }
  }

  return [
    WidgetbookFolder(
      name: '01. Foundations & Theme',
      children: [
        ...(tokensFolder.children ?? const <WidgetbookNode>[]),
        ...buildFoundationThemeComponents(),
      ],
    ),
    WidgetbookFolder(
      name: '02. Atoms',
      children: [
        ...tierAtoms,
        ...buildFoundationAtomComponents(),
      ],
    ),
    WidgetbookFolder(
      name: '03. Molecules',
      children: [
        ...tierMolecules,
        ...buildFoundationMoleculeComponents(),
      ],
    ),
    WidgetbookFolder(
      name: '04. States',
      children: tierStates,
    ),
    WidgetbookFolder(
      name: '05. Organisms',
      children: [
        ...tierOrganisms,
        ...buildFoundationOrganismComponents(),
      ],
    ),
    WidgetbookFolder(
      name: '06. Charts & Media',
      children: buildFoundationChartMediaComponents(),
    ),
    WidgetbookFolder(
      name: '07. Templates & Pages',
      children: [
        ...tierTemplates,
        ...buildFoundationTemplateComponents(),
      ],
    ),
  ];
}

class DsWidgetbookApp extends StatelessWidget {
  const DsWidgetbookApp({super.key, required this.tier});

  final String tier;

  @override
  Widget build(BuildContext context) {
    final isMaterialTier = tier == 'material';
    final isShadcnTier = tier == 'shadcn';

    return Widgetbook.material(
      directories: buildUnifiedDirectories(tier),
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
