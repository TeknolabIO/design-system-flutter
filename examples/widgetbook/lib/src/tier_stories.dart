import 'package:ds_material/ds_material.dart';
import 'package:ds_mix/ds_mix.dart';
import 'package:ds_shadcn/ds_shadcn.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

List<DsNavSection> _sampleSections() => const [
  DsNavSection(
    id: 'overview',
    label: 'Overview',
    icon: Icons.dashboard_outlined,
    options: [
      DsSectionOption(id: 'kpis', label: 'KPIs', icon: Icons.analytics_outlined),
      DsSectionOption(id: 'activity', label: 'Activity', icon: Icons.bolt_outlined),
    ],
  ),
  DsNavSection(
    id: 'users',
    label: 'Users',
    icon: Icons.people_outline,
    options: [
      DsSectionOption(id: 'active', label: 'Active'),
      DsSectionOption(id: 'invited', label: 'Invited'),
    ],
  ),
  DsNavSection(
    id: 'settings',
    label: 'Settings',
    icon: Icons.settings_outlined,
    options: [
      DsSectionOption(id: 'brand', label: 'Brand'),
      DsSectionOption(id: 'security', label: 'Security'),
    ],
  ),
];

List<WidgetbookNode> buildTierDirectories(String tier) {
  switch (tier) {
    case 'shadcn':
      return _buildShadcnNodes();
    case 'mix':
      return _buildMixNodes();
    case 'material':
      return _buildMaterialNodes();
    case 'starter':
    default:
      return _buildStarterNodes();
  }
}

Widget _centered(Widget child) => Center(
  child: SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: child,
  ),
);

// ===================== STARTER TIER =====================
List<WidgetbookNode> _buildStarterNodes() => [
  WidgetbookFolder(
    name: '02. Atoms (ds_starter)',
    children: [
      WidgetbookComponent(
        name: 'DsButton',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive Button',
            builder: (context) {
              final label = context.knobs.string(label: 'Label', initialValue: 'Save changes');
              final variant = context.knobs.object.dropdown<DsButtonVariant>(
                label: 'Variant',
                options: DsButtonVariant.values,
                labelBuilder: (v) => v.name,
              );
              final loading = context.knobs.boolean(label: 'Loading', initialValue: false);
              final withIcon = context.knobs.boolean(label: 'Show icon', initialValue: true);
              return _centered(
                DsButton(
                  label: label,
                  variant: variant,
                  loading: loading,
                  icon: withIcon ? Icons.check_circle_outline : null,
                  onPressed: () {},
                ),
              );
            },
          ),
          WidgetbookUseCase(
            name: 'Leading logo widget',
            builder: (context) => _centered(
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  DsButton(
                    label: 'Continue with GitHub',
                    variant: DsButtonVariant.outline,
                    leading: const Icon(Icons.code, size: 18),
                    onPressed: () {},
                  ),
                  DsButton(
                    label: 'Continue with Google',
                    variant: DsButtonVariant.outline,
                    leading: const Icon(Icons.g_mobiledata, size: 22),
                    onPressed: () {},
                  ),
                  DsButton(
                    label: 'Saved',
                    icon: Icons.check,
                    leading: const Icon(Icons.verified_outlined),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
          WidgetbookUseCase(
            name: 'All Variants',
            builder: (context) => _centered(
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final v in DsButtonVariant.values)
                    DsButton(label: v.name.toUpperCase(), variant: v, onPressed: () {}),
                ],
              ),
            ),
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'DsBadge',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive Badge',
            builder: (context) {
              final label = context.knobs.string(label: 'Label', initialValue: 'Active');
              final tone = context.knobs.object.dropdown<DsBadgeTone>(
                label: 'Tone',
                options: DsBadgeTone.values,
                labelBuilder: (t) => t.name,
              );
              return _centered(DsBadge(label: label, tone: tone));
            },
          ),
          WidgetbookUseCase(
            name: 'All Tones',
            builder: (context) => _centered(
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final t in DsBadgeTone.values)
                    DsBadge(label: t.name.toUpperCase(), tone: t),
                ],
              ),
            ),
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'DsTextField',
        useCases: [
          WidgetbookUseCase(
            name: 'Input Field',
            builder: (context) {
              final label = context.knobs.string(label: 'Label', initialValue: 'Work email');
              final hint = context.knobs.string(label: 'Hint', initialValue: 'name@teknolab.io');
              final hasError = context.knobs.boolean(label: 'Show error', initialValue: false);
              final obscure = context.knobs.boolean(label: 'Obscure text', initialValue: false);
              return _centered(
                SizedBox(
                  width: 360,
                  child: DsTextField(
                    label: label,
                    hint: hint,
                    helper: hasError ? null : 'Used for workspace notifications',
                    errorText: hasError ? 'Please enter a valid email address' : null,
                    obscureText: obscure,
                  ),
                ),
              );
            },
          ),
          WidgetbookUseCase(
            name: 'Disabled / read-only / multiline fields',
            builder: (context) => _centered(
              SizedBox(
                width: 380,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DsTextField(label: 'Default', controller: TextEditingController(text: 'Editable value')),
                    const SizedBox(height: 16),
                    DsTextField(label: 'Balancer ID (read-only)', controller: TextEditingController(text: 'bal-19d0e4'), readOnly: true),
                    const SizedBox(height: 16),
                    DsTextField(label: 'Disabled', controller: TextEditingController(text: 'Inherited value'), enabled: false),
                    const SizedBox(height: 16),
                    DsTextField(
                      label: 'Prompt (multiline)',
                      controller: TextEditingController(text: 'First line.\\nSecond line.\\nThird line.'),
                      minLines: 3,
                      maxLines: 5,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: '03. Molecules & Organisms',
    children: [
      WidgetbookComponent(
        name: 'DsStatCard',
        useCases: [
          WidgetbookUseCase(
            name: 'KPI Metric Card',
            builder: (context) {
              final label = context.knobs.string(label: 'Metric label', initialValue: 'Monthly Active Users');
              final value = context.knobs.string(label: 'Value', initialValue: '12,480');
              final delta = context.knobs.string(label: 'Delta', initialValue: '+14.2%');
              return _centered(
                SizedBox(
                  width: 280,
                  child: DsStatCard(
                    label: label,
                    value: value,
                    delta: delta,
                    icon: Icons.trending_up,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'DsDataTable',
        useCases: [
          WidgetbookUseCase(
            name: 'Admin Table',
            builder: (context) => _centered(
              DsDataTable(
                columns: const ['Workspace', 'Owner', 'Status', 'Plan'],
                rows: const [
                  [Text('Supercash'), Text('Leandro'), DsBadge(label: 'Active', tone: DsBadgeTone.success), Text('Enterprise')],
                  [Text('MyHarness'), Text('Engineering'), DsBadge(label: 'Staging', tone: DsBadgeTone.info), Text('Pro')],
                  [Text('Enlive'), Text('Operations'), DsBadge(label: 'Pending', tone: DsBadgeTone.warning), Text('Starter')],
                ],
              ),
            ),
          ),
        ],
      ),
    ],
  ),
  _buildStatesFolder(),
  WidgetbookFolder(
    name: '05. Templates & Pages',
    children: [
      WidgetbookComponent(
        name: 'DsLoginPage',
        useCases: [
          WidgetbookUseCase(
            name: 'Default Login',
            builder: (context) {
              final title = context.knobs.string(label: 'Title', initialValue: 'Sign in to Admin');
              final submitting = context.knobs.boolean(label: 'Submitting', initialValue: false);
              return DsLoginPage(
                title: title,
                subtitle: 'Enter your workspace credentials to continue.',
                submitting: submitting,
                onSubmit: (_, _) {},
                onForgotPassword: () {},
              );
            },
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'DsOnboardingPage',
        useCases: [
          WidgetbookUseCase(
            name: 'Multi-step Onboarding',
            builder: (context) => DsOnboardingPage(
              steps: const [
                DsOnboardingStep(title: 'Connect brand tokens', body: Text('Configure primary, secondary, and typography in BrandConfig.')),
                DsOnboardingStep(title: 'Invite your team', body: Text('Assign roles for admins, analysts, and viewers.'), optional: true),
                DsOnboardingStep(title: 'Launch workspace', body: Text('Everything is ready for production.')),
              ],
              onFinished: () {},
              onSkip: () {},
            ),
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'DsAdminShell',
        useCases: [
          WidgetbookUseCase(
            name: 'Responsive Dashboard Shell',
            builder: (context) => const _InteractiveStarterShell(),
          ),
        ],
      ),
    ],
  ),
];

// ===================== SHADCN TIER (OFFICIAL DEFAULT) =====================
List<WidgetbookNode> _buildShadcnNodes() => [
  WidgetbookFolder(
    name: '02. Atoms (ds_shadcn — Default)',
    children: [
      WidgetbookComponent(
        name: 'ShadButton',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive ShadButton',
            builder: (context) {
              final label = context.knobs.string(label: 'Label', initialValue: 'Continue');
              final enabled = context.knobs.boolean(label: 'Enabled', initialValue: true);
              final style = context.knobs.object.dropdown<String>(
                label: 'Variant',
                options: const ['primary', 'secondary', 'outline', 'ghost', 'destructive'],
              );
              final onPressed = enabled ? () {} : null;
              return _centered(switch (style) {
                'secondary' => ShadButton.secondary(onPressed: onPressed, child: Text(label)),
                'outline' => ShadButton.outline(onPressed: onPressed, child: Text(label)),
                'ghost' => ShadButton.ghost(onPressed: onPressed, child: Text(label)),
                'destructive' => ShadButton.destructive(onPressed: onPressed, child: Text(label)),
                _ => ShadButton(onPressed: onPressed, child: Text(label)),
              });
            },
          ),
          WidgetbookUseCase(
            name: 'All Button Variants',
            builder: (context) => _centered(
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  ShadButton(onPressed: () {}, child: const Text('Primary')),
                  ShadButton.secondary(onPressed: () {}, child: const Text('Secondary')),
                  ShadButton.outline(onPressed: () {}, child: const Text('Outline')),
                  ShadButton.ghost(onPressed: () {}, child: const Text('Skip to Dashboard')),
                  ShadButton.destructive(onPressed: () {}, child: const Text('Destructive')),
                ],
              ),
            ),
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'ShadBadge',
        useCases: [
          WidgetbookUseCase(
            name: 'Badge Variants',
            builder: (context) {
              final text = context.knobs.string(label: 'Text', initialValue: 'Official Default');
              return _centered(
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ShadBadge(child: Text(text)),
                    const ShadBadge.secondary(child: Text('Secondary')),
                    const ShadBadge.outline(child: Text('Outline')),
                    const ShadBadge.destructive(child: Text('Alert')),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'ShadInput & Controls',
        useCases: [
          WidgetbookUseCase(
            name: 'Form Controls',
            builder: (context) {
              final placeholder = context.knobs.string(label: 'Placeholder', initialValue: 'admin@teknolab.io');
              final checked = context.knobs.boolean(label: 'Switch / Checkbox', initialValue: true);
              return _centered(
                SizedBox(
                  width: 360,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShadInput(placeholder: Text(placeholder)),
                      const SizedBox(height: 16),
                      ShadCheckbox(
                        value: checked,
                        onChanged: (_) {},
                        label: const Text('Enable instant notifications'),
                      ),
                      const SizedBox(height: 12),
                      ShadSwitch(
                        value: checked,
                        onChanged: (_) {},
                        label: const Text('Auto-sync design tokens'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    ],
  ),
  WidgetbookFolder(
    name: '03. Molecules & Contrast Bridge',
    children: [
      WidgetbookComponent(
        name: 'ShadCard & ShadAlert',
        useCases: [
          WidgetbookUseCase(
            name: 'Dashboard Card',
            builder: (context) {
              final title = context.knobs.string(label: 'Title', initialValue: 'Revenue Overview');
              final desc = context.knobs.string(label: 'Description', initialValue: 'Official default tier (ds_shadcn) bridged to BrandConfig.');
              return _centered(
                SizedBox(
                  width: 380,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ShadCard(
                        title: Text(title),
                        description: Text(desc),
                        footer: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ShadButton.ghost(onPressed: () {}, child: const Text('Cancel')),
                            const SizedBox(width: 8),
                            ShadButton(onPressed: () {}, child: const Text('Deploy')),
                          ],
                        ),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Text('MRR: \$48,920 (+18.4% MoM)'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const ShadAlert(
                        icon: Icon(Icons.verified_outlined),
                        title: Text('WCAG AA Contrast Guard Active'),
                        description: Text('ShadcnBrandBridge automatically ensures readable foregrounds in light & dark mode.'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'ShadcnBrandBridge Audit',
        useCases: [
          WidgetbookUseCase(
            name: 'Live Contrast Ratio',
            builder: (context) {
              final scheme = ShadTheme.of(context).colorScheme;
              final primaryRatio = ShadcnBrandBridge.contrastRatio(scheme.primary, scheme.primaryForeground);
              final bgRatio = ShadcnBrandBridge.contrastRatio(scheme.background, scheme.foreground);
              return _centered(
                ShadCard(
                  title: const Text('Live WCAG Contrast Check'),
                  description: const Text('Switch themes in the top addon bar (try Zinc Dark!).'),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Primary / PrimaryForeground: ${primaryRatio.toStringAsFixed(2)}:1'),
                        const SizedBox(height: 6),
                        Text('Background / Foreground: ${bgRatio.toStringAsFixed(2)}:1'),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    ],
  ),
  _buildStatesFolder(),
  WidgetbookFolder(
    name: '05. Templates & Pages',
    children: [
      WidgetbookComponent(
        name: 'ShadcnAdminShellAdapter',
        useCases: [
          WidgetbookUseCase(
            name: 'Responsive Admin Dashboard',
            builder: (context) => const _InteractiveShadcnShell(),
          ),
        ],
      ),
    ],
  ),
];

// ===================== MIX TIER =====================
List<WidgetbookNode> _buildMixNodes() => [
  WidgetbookFolder(
    name: '02. Primitives (ds_mix)',
    children: [
      WidgetbookComponent(
        name: 'DsMixButton',
        useCases: [
          WidgetbookUseCase(
            name: 'Customizable Mix Button',
            builder: (context) {
              final label = context.knobs.string(label: 'Label', initialValue: 'Compose Action');
              final radius = context.knobs.double.slider(
                label: 'Border Radius',
                initialValue: 10,
                min: 0,
                max: 32,
              );
              final customColor = context.knobs.color(
                label: 'Background Color',
                initialValue: context.brand.primary,
              );
              return _centered(
                DsMixButton(
                  label: label,
                  onPressed: () {},
                  style: BoxStyler()
                      .color(customColor)
                      .borderRounded(radius)
                      .paddingX(22)
                      .paddingY(14),
                ),
              );
            },
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'DsMixSurface',
        useCases: [
          WidgetbookUseCase(
            name: 'Styled Surface Container',
            builder: (context) {
              final radius = context.knobs.double.slider(
                label: 'Radius',
                initialValue: 16,
                min: 0,
                max: 32,
              );
              final pad = context.knobs.double.slider(
                label: 'Padding',
                initialValue: 20,
                min: 8,
                max: 40,
              );
              return _centered(
                SizedBox(
                  width: 340,
                  child: DsMixSurface(
                    style: BoxStyler()
                        .color(Theme.of(context).colorScheme.surface)
                        .borderRounded(radius)
                        .paddingAll(pad)
                        .borderAll(color: context.brand.primary.withValues(alpha: 0.45)),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Composable Mix Surface', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        const Text('Full token & BoxStyler control for bespoke UI components.'),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    ],
  ),
  _buildStatesFolder(),
  WidgetbookFolder(
    name: '05. Templates & Pages',
    children: [
      WidgetbookComponent(
        name: 'Mix Dashboard Shell',
        useCases: [
          WidgetbookUseCase(
            name: 'Responsive Admin Shell',
            builder: (context) => const _InteractiveStarterShell(titleOverride: 'Mix Composable Admin'),
          ),
        ],
      ),
    ],
  ),
];

// ===================== MATERIAL 3 TIER =====================
List<WidgetbookNode> _buildMaterialNodes() => [
  WidgetbookFolder(
    name: '02. Material 3 Presets (ds_material)',
    children: [
      WidgetbookComponent(
        name: 'DsMaterialThemes Presets',
        useCases: [
          WidgetbookUseCase(
            name: 'Density & Contrast Presets',
            builder: (context) {
              final preset = context.knobs.object.dropdown<DsMaterialPreset>(
                label: 'Preset',
                options: DsMaterialPreset.values,
                labelBuilder: (p) => p.name,
              );
              final label = context.knobs.string(label: 'Button label', initialValue: 'Create Report');
              final dark = Theme.of(context).brightness == Brightness.dark;
              final theme = dark
                  ? DsMaterialThemes.dark(context.brand, preset: preset)
                  : DsMaterialThemes.light(context.brand, preset: preset);
              return Theme(
                data: theme,
                child: Builder(
                  builder: (inner) => _centered(
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Preset: ${preset.name}', style: Theme.of(inner).textTheme.titleMedium),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                FilledButton(onPressed: () {}, child: Text(label)),
                                FilledButton.tonal(onPressed: () {}, child: const Text('Tonal')),
                                OutlinedButton(onPressed: () {}, child: const Text('Outlined')),
                                TextButton(onPressed: () {}, child: const Text('Text')),
                              ],
                            ),
                            const SizedBox(height: 16),
                            const Wrap(
                              spacing: 8,
                              children: [
                                Chip(label: Text('Material 3')),
                                Chip(label: Text('ds_tokens bridged')),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    ],
  ),
  _buildStatesFolder(),
  WidgetbookFolder(
    name: '05. Templates & Pages',
    children: [
      WidgetbookComponent(
        name: 'DsMaterialAdminShell',
        useCases: [
          WidgetbookUseCase(
            name: 'Material 3 Admin Dashboard',
            builder: (context) => const _InteractiveMaterialShell(),
          ),
        ],
      ),
    ],
  ),
];

// ===================== SHARED STATES FOLDER =====================
WidgetbookFolder _buildStatesFolder() => WidgetbookFolder(
  name: '04. States (Empty, Loading, Error)',
  children: [
    WidgetbookComponent(
      name: 'DsEmptyState',
      useCases: [
        WidgetbookUseCase(
          name: 'Empty State',
          builder: (context) {
            final title = context.knobs.string(label: 'Title', initialValue: 'No deployments yet');
            final msg = context.knobs.string(label: 'Message', initialValue: 'Create your first release to see live telemetry.');
            return _centered(
              DsEmptyState(
                title: title,
                message: msg,
                actionLabel: 'New Deployment',
                onAction: () {},
              ),
            );
          },
        ),
      ],
    ),
    WidgetbookComponent(
      name: 'DsLoadingState',
      useCases: [
        WidgetbookUseCase(
          name: 'Loading Indicator',
          builder: (context) {
            final label = context.knobs.string(label: 'Label', initialValue: 'Syncing metrics...');
            return _centered(DsLoadingState(label: label));
          },
        ),
      ],
    ),
    WidgetbookComponent(
      name: 'DsErrorState',
      useCases: [
        WidgetbookUseCase(
          name: 'Error State',
          builder: (context) {
            final title = context.knobs.string(label: 'Title', initialValue: 'Unable to load workspace');
            return _centered(
              DsErrorState(
                title: title,
                message: 'Check your network connection and try again.',
                onRetry: () {},
              ),
            );
          },
        ),
      ],
    ),
  ],
);

class _InteractiveStarterShell extends StatefulWidget {
  const _InteractiveStarterShell({this.titleOverride});
  final String? titleOverride;

  @override
  State<_InteractiveStarterShell> createState() => _InteractiveStarterShellState();
}

class _InteractiveStarterShellState extends State<_InteractiveStarterShell> {
  String _section = 'overview';
  String? _option = 'kpis';

  @override
  Widget build(BuildContext context) {
    final sections = _sampleSections();
    return DsAdminShell(
      title: widget.titleOverride,
      sections: sections,
      selectedSectionId: _section,
      onSectionSelected: (id) => setState(() {
        _section = id;
        final s = sections.firstWhere((e) => e.id == id);
        _option = s.options.isNotEmpty ? s.options.first.id : null;
      }),
      selectedOptionId: _option,
      onOptionSelected: (opt) => setState(() => _option = opt),
      userLabel: 'Leandro',
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            const SizedBox(width: 220, child: DsStatCard(label: 'Active Users', value: '12,480', delta: '+14%')),
            const SizedBox(width: 220, child: DsStatCard(label: 'Uptime', value: '99.98%', delta: 'SLA OK')),
            DsCard(child: Text('Section: $_section • Sub-option: ${_option ?? "none"}')),
          ],
        ),
      ),
    );
  }
}

class _InteractiveShadcnShell extends StatefulWidget {
  const _InteractiveShadcnShell();

  @override
  State<_InteractiveShadcnShell> createState() => _InteractiveShadcnShellState();
}

class _InteractiveShadcnShellState extends State<_InteractiveShadcnShell> {
  String _section = 'overview';
  String? _option = 'kpis';

  @override
  Widget build(BuildContext context) {
    final sections = _sampleSections();
    return ShadcnAdminShellAdapter(
      sections: sections,
      selectedSectionId: _section,
      onSectionSelected: (id) => setState(() {
        _section = id;
        final s = sections.firstWhere((e) => e.id == id);
        _option = s.options.isNotEmpty ? s.options.first.id : null;
      }),
      selectedOptionId: _option,
      onOptionSelected: (opt) => setState(() => _option = opt),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            ShadCard(
              title: const Text('Default Tier (ds_shadcn)'),
              description: Text('Section: $_section • Option: ${_option ?? "none"}'),
              child: const Padding(
                padding: EdgeInsets.only(top: 8),
                child: ShadBadge(child: Text('Ready for production')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InteractiveMaterialShell extends StatefulWidget {
  const _InteractiveMaterialShell();

  @override
  State<_InteractiveMaterialShell> createState() => _InteractiveMaterialShellState();
}

class _InteractiveMaterialShellState extends State<_InteractiveMaterialShell> {
  String _section = 'overview';
  String? _option = 'kpis';

  @override
  Widget build(BuildContext context) {
    final sections = _sampleSections();
    return DsMaterialAdminShell(
      sections: sections,
      selectedSectionId: _section,
      onSectionSelected: (id) => setState(() {
        _section = id;
        final s = sections.firstWhere((e) => e.id == id);
        _option = s.options.isNotEmpty ? s.options.first.id : null;
      }),
      selectedOptionId: _option,
      onOptionSelected: (opt) => setState(() => _option = opt),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: DsStatCard(
          label: 'Material 3 Section: $_section',
          value: _option ?? 'default',
          delta: 'M3 Ready',
        ),
      ),
    );
  }
}
