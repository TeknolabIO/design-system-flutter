import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookFolder buildTokensFolder() {
  return WidgetbookFolder(
    name: '01. Foundations (ds_tokens)',
    children: [
      WidgetbookComponent(
        name: 'Color Palette',
        useCases: [
          WidgetbookUseCase(
            name: 'Brand & Semantic Swatches',
            builder: (context) {
              final brand = context.brand;
              final swatches = <(String, Color)>[
                ('Primary', brand.primary),
                ('Secondary', brand.secondary),
                ('Success', brand.semantic.success),
                ('Warning', brand.semantic.warning),
                ('Danger', brand.semantic.danger),
                ('Info', brand.semantic.info),
                ('Canvas (Light)', brand.neutrals.canvas),
                ('Surface (Light)', brand.neutrals.surface),
                ('Canvas (Dark)', brand.neutrals.canvasDark),
                ('Surface (Dark)', brand.neutrals.surfaceDark),
              ];
              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    for (final (label, color) in swatches)
                      SizedBox(
                        width: 156,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 72,
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(brand.radii.md),
                                border: Border.all(
                                  color: Theme.of(context).dividerColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(label, style: Theme.of(context).textTheme.labelLarge),
                            Text(
                              '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'Typography Scale',
        useCases: [
          WidgetbookUseCase(
            name: 'Type Hierarchy',
            builder: (context) {
              final sample = context.knobs.string(
                label: 'Sample text',
                initialValue: 'TeknolabIO Design System',
              );
              final tt = Theme.of(context).textTheme;
              final styles = <(String, TextStyle?)>[
                ('displaySmall', tt.displaySmall),
                ('headlineMedium', tt.headlineMedium),
                ('titleLarge', tt.titleLarge),
                ('titleMedium', tt.titleMedium),
                ('bodyLarge', tt.bodyLarge),
                ('bodyMedium', tt.bodyMedium),
                ('labelLarge', tt.labelLarge),
                ('labelSmall', tt.labelSmall),
              ];
              return ListView.separated(
                padding: const EdgeInsets.all(24),
                itemCount: styles.length,
                separatorBuilder: (_, _) => const Divider(height: 24),
                itemBuilder: (context, index) {
                  final (name, style) = styles[index];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: tt.labelSmall),
                      const SizedBox(height: 4),
                      Text(sample, style: style),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'Spacing & Radii',
        useCases: [
          WidgetbookUseCase(
            name: 'Scale Tokens',
            builder: (context) {
              final brand = context.brand;
              final spaces = <(String, double)>[
                ('xs', brand.spacing.xs),
                ('sm', brand.spacing.sm),
                ('md', brand.spacing.md),
                ('lg', brand.spacing.lg),
                ('xl', brand.spacing.xl),
                ('xxl', brand.spacing.xxl),
              ];
              final radii = <(String, double)>[
                ('sm', brand.radii.sm),
                ('md', brand.radii.md),
                ('lg', brand.radii.lg),
                ('pill', brand.radii.pill),
              ];
              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Spacing', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    for (final (label, px) in spaces)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            SizedBox(width: 64, child: Text('$label (${px.toInt()}px)')),
                            Container(
                              width: px * 4,
                              height: 18,
                              decoration: BoxDecoration(
                                color: brand.primary,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 24),
                    Text('Border Radii', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        for (final (label, r) in radii)
                          Container(
                            width: 96,
                            height: 64,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: brand.primary.withValues(alpha: 0.16),
                              border: Border.all(color: brand.primary),
                              borderRadius: BorderRadius.circular(r),
                            ),
                            child: Text('$label (${r.toInt()})'),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    ],
  );
}
