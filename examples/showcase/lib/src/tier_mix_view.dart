import 'package:ds_mix/ds_mix.dart';
import 'package:ds_starter/ds_starter.dart';
import 'package:flutter/material.dart';

import 'shared_widgets.dart';
import 'showcase_state.dart';

/// Tier 3: Highly Customizable (`ds_mix`).
/// Demonstrates DsMixScope, DsMixTokens, DsMixSurface, DsMixButton, and an
/// interactive token/radius/density playground.
class MixTierShowcase extends StatefulWidget {
  const MixTierShowcase({super.key});

  @override
  State<MixTierShowcase> createState() => _MixTierShowcaseState();
}

class _MixTierShowcaseState extends State<MixTierShowcase> {
  BrandPreset _preset = kBrandPresets[1]; // MyHarness Indigo default
  bool _darkMode = false;
  ShowcaseFlow _flow = ShowcaseFlow.dashboard;

  double _radius = 12;
  double _densityScale = 1.0;
  bool _borderedSurface = true;
  String _sectionId = 'playground';
  String _optionId = 'tokens';

  String _workspaceName = 'MyHarness Lab';
  String _region = 'us-east-1';
  bool _alerts = true;

  BrandConfig _buildBrand() {
    return _preset.toBrandConfig(
      spacing: BrandSpacing(
        xs: 4 * _densityScale,
        sm: 8 * _densityScale,
        md: 16 * _densityScale,
        lg: 24 * _densityScale,
        xl: 32 * _densityScale,
        xxl: 48 * _densityScale,
      ),
      radii: BrandRadii(
        sm: (_radius * 0.6).clamp(2, 24),
        md: _radius,
        lg: (_radius * 1.4).clamp(4, 32),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brand = _buildBrand();
    return MaterialApp(
      title: '${brand.brandName} • Mix Tier',
      theme: BrandTheme.light(brand),
      darkTheme: BrandTheme.dark(brand),
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      home: DsMixScope(
        brand: brand,
        child: Theme(
          data: _darkMode ? BrandTheme.dark(brand) : BrandTheme.light(brand),
          child: Builder(
            builder: (context) {
              return Column(
                children: [
                  ShowcaseControlBar(
                    tier: ShowcaseTier.mix,
                    flow: _flow,
                    onFlowChanged: (next) => setState(() => _flow = next),
                    preset: _preset,
                    onPresetChanged: (next) => setState(() => _preset = next),
                    darkMode: _darkMode,
                    onDarkModeChanged: (next) => setState(() => _darkMode = next),
                  ),
                  Expanded(child: _buildFlow(context, brand)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFlow(BuildContext context, BrandConfig brand) {
    return switch (_flow) {
      ShowcaseFlow.login => DsLoginPage(
          title: 'Composable Sign In',
          subtitle: 'Mix tier lets teams replace any BoxStyler while keeping BrandConfig tokens.',
          onSubmit: (_, _) => setState(() => _flow = ShowcaseFlow.onboarding),
        ),
      ShowcaseFlow.onboarding => DsOnboardingPage(
          steps: buildDemoOnboardingSteps(
            workspaceName: _workspaceName,
            onWorkspaceChanged: (v) {
              if (v.isNotEmpty) setState(() => _workspaceName = v);
            },
            selectedRegion: _region,
            onRegionChanged: (v) => setState(() => _region = v),
            enableAlerts: _alerts,
            onAlertsChanged: (v) => setState(() => _alerts = v),
          ),
          onSkip: () => setState(() => _flow = ShowcaseFlow.dashboard),
          onFinished: () => setState(() => _flow = ShowcaseFlow.dashboard),
        ),
      ShowcaseFlow.dashboard => _buildDashboard(context, brand),
    };
  }

  Widget _buildDashboard(BuildContext context, BrandConfig brand) {
    final sections = [
      DsNavSection(
        id: 'playground',
        label: 'Token Playground',
        icon: Icons.auto_awesome_outlined,
        options: const [
          DsSectionOption(id: 'tokens', label: 'Live Style Lab'),
          DsSectionOption(id: 'table', label: 'Composed Table'),
        ],
        actions: [
          DsSectionAction(
            id: 'reset',
            label: 'Reset tokens',
            icon: Icons.restore,
            onPressed: () => setState(() {
              _radius = 12;
              _densityScale = 1.0;
              _borderedSurface = true;
            }),
          ),
        ],
      ),
      const DsNavSection(
        id: 'primitives',
        label: 'Mix Primitives',
        icon: Icons.layers_outlined,
        options: [
          DsSectionOption(id: 'surfaces', label: 'DsMixSurface & DsMixButton'),
        ],
      ),
    ];

    return DsAdminShell(
      sections: sections,
      selectedSectionId: _sectionId,
      selectedOptionId: _optionId,
      userLabel: 'Mix Customizer',
      onSectionSelected: (id) {
        final target = sections.firstWhere((s) => s.id == id);
        setState(() {
          _sectionId = id;
          _optionId = target.options.first.id;
        });
      },
      onOptionSelected: (opt) => setState(() => _optionId = opt),
      body: _optionId == 'table'
          ? _buildComposedTable(context, brand)
          : _buildPlaygroundBody(context, brand),
    );
  }

  Widget _buildPlaygroundBody(BuildContext context, BrandConfig brand) {
    final surfaceColor =
        _darkMode ? brand.neutrals.surfaceDark : brand.neutrals.surface;
    final borderColor =
        _darkMode ? brand.neutrals.borderDark : brand.neutrals.border;

    BoxStyler cardStyle({Color? accent}) {
      var styler = BoxStyler()
          .color(accent ?? surfaceColor)
          .padding(EdgeInsetsMix.all(brand.spacing.md))
          .borderRadius(BorderRadiusMix.circular(brand.radii.md));
      if (_borderedSurface) {
        styler = styler.border(BoxBorderMix.all(BorderSideMix.color(borderColor)));
      }
      return styler;
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(brand.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DsMixSurface(
            style: cardStyle(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Live Mix Token Controls',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text('Corner radius: ${_radius.toStringAsFixed(0)} px'),
                Slider(
                  min: 0,
                  max: 24,
                  divisions: 12,
                  value: _radius,
                  onChanged: (v) => setState(() => _radius = v),
                ),
                Text('Spacing density scale: ${_densityScale.toStringAsFixed(2)}x'),
                Slider(
                  min: 0.75,
                  max: 1.5,
                  divisions: 6,
                  value: _densityScale,
                  onChanged: (v) => setState(() => _densityScale = v),
                ),
                Row(
                  children: [
                    const Expanded(child: Text('Crisp 1px surface border')),
                    Switch(
                      value: _borderedSurface,
                      onChanged: (v) => setState(() => _borderedSurface = v),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: brand.spacing.lg),
          Wrap(
            spacing: brand.spacing.md,
            runSpacing: brand.spacing.md,
            children: [
              SizedBox(
                width: 260,
                child: DsMixSurface(
                  style: cardStyle(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Composed KPI Surface', style: TextStyle(fontWeight: FontWeight.w600)),
                      SizedBox(height: brand.spacing.sm),
                      Text(
                        '\$48,920',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: _darkMode && brand.primary.computeLuminance() < 0.20
                                  ? Color.lerp(brand.primary, Colors.white, 0.78)!
                                  : brand.primary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      SizedBox(height: brand.spacing.xs),
                      Text('Radius ${_radius.toInt()}px • Density ${_densityScale.toStringAsFixed(2)}x'),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: 260,
                child: DsMixSurface(
                  style: cardStyle(accent: brand.primary.withValues(alpha: 0.10)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Custom BoxStyler Actions', style: TextStyle(fontWeight: FontWeight.w600)),
                      SizedBox(height: brand.spacing.md),
                      Wrap(
                        spacing: brand.spacing.sm,
                        runSpacing: brand.spacing.sm,
                        children: [
                          DsMixButton(
                            label: 'Primary Mix',
                            onPressed: () => showPreviewSnack(context, 'DsMixButton primary tapped'),
                          ),
                          DsMixButton(
                            label: 'Secondary Pill',
                            style: BoxStyler()
                                .color(brand.secondary)
                                .padding(EdgeInsetsMix.symmetric(
                                  horizontal: brand.spacing.md,
                                  vertical: brand.spacing.sm,
                                ))
                                .borderRadius(BorderRadiusMix.circular(999)),
                            onPressed: () => showPreviewSnack(context, 'Custom pill BoxStyler tapped'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildComposedTable(BuildContext context, BrandConfig brand) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(brand.spacing.lg),
      child: DsDataTable(
        columns: const ['ID', 'Service', 'Status', 'Region', 'Latency'],
        rows: [
          for (final item in kSampleDeployments)
            [
              Text(item.id),
              Text(item.service),
              DsBadge(label: item.status, tone: item.tone),
              Text(item.region),
              Text(item.latencyMs > 0 ? '${item.latencyMs} ms' : '—'),
            ],
        ],
      ),
    );
  }
}
