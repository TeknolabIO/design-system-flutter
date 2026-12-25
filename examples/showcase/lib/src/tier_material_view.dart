import 'package:ds_material/ds_material.dart';
import 'package:flutter/material.dart';

import 'shared_widgets.dart';
import 'showcase_state.dart';

/// Tier 4: Material 3 Catalog-Ready (`ds_material`).
/// Demonstrates DsMaterialThemes (comfortable / compact / highContrast),
/// DsMaterialAdminShell, tonal surfaces, and Material 3 controls.
class MaterialTierShowcase extends StatefulWidget {
  const MaterialTierShowcase({super.key});

  @override
  State<MaterialTierShowcase> createState() => _MaterialTierShowcaseState();
}

class _MaterialTierShowcaseState extends State<MaterialTierShowcase> {
  BrandPreset _preset = kBrandPresets[2]; // Supercash Emerald default
  bool _darkMode = false;
  ShowcaseFlow _flow = ShowcaseFlow.dashboard;
  DsMaterialPreset _densityPreset = DsMaterialPreset.comfortable;

  String _sectionId = 'dashboard';
  String _optionId = 'tonal';
  final Set<String> _selectedFilters = {'Healthy', 'Degraded'};

  String _workspaceName = 'Supercash Ops';
  String _region = 'sa-east-1';
  bool _alerts = true;

  @override
  Widget build(BuildContext context) {
    final brand = _preset.toBrandConfig();
    return MaterialApp(
      title: '${brand.brandName} • Material 3 Tier',
      theme: DsMaterialThemes.light(brand, preset: _densityPreset),
      darkTheme: DsMaterialThemes.dark(brand, preset: _densityPreset),
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      home: Builder(
        builder: (context) {
          return Column(
            children: [
              ShowcaseControlBar(
                tier: ShowcaseTier.material,
                flow: _flow,
                onFlowChanged: (next) => setState(() => _flow = next),
                preset: _preset,
                onPresetChanged: (next) => setState(() => _preset = next),
                darkMode: _darkMode,
                onDarkModeChanged: (next) => setState(() => _darkMode = next),
                extraTrailing: DropdownButtonHideUnderline(
                  child: DropdownButton<DsMaterialPreset>(
                    value: _densityPreset,
                    isDense: true,
                    onChanged: (next) {
                      if (next != null) setState(() => _densityPreset = next);
                    },
                    items: const [
                      DropdownMenuItem(
                        value: DsMaterialPreset.comfortable,
                        child: Text('Comfortable'),
                      ),
                      DropdownMenuItem(
                        value: DsMaterialPreset.compact,
                        child: Text('Compact'),
                      ),
                      DropdownMenuItem(
                        value: DsMaterialPreset.highContrast,
                        child: Text('High contrast'),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(child: _buildFlow(context)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFlow(BuildContext context) {
    return switch (_flow) {
      ShowcaseFlow.login => DsLoginPage(
          title: 'Material 3 Sign In',
          subtitle: 'Uses DsMaterialThemes with live density & contrast presets.',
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
      ShowcaseFlow.dashboard => _buildDashboard(context),
    };
  }

  Widget _buildDashboard(BuildContext context) {
    final sections = [
      DsNavSection(
        id: 'dashboard',
        label: 'M3 Dashboard',
        icon: Icons.space_dashboard_outlined,
        options: const [
          DsSectionOption(id: 'tonal', label: 'Tonal overview'),
          DsSectionOption(id: 'catalog', label: 'M3 controls'),
        ],
        actions: [
          DsSectionAction(
            id: 'preset',
            label: 'Cycle preset',
            icon: Icons.contrast,
            onPressed: () {
              final values = DsMaterialPreset.values;
              final next = values[(_densityPreset.index + 1) % values.length];
              setState(() => _densityPreset = next);
            },
          ),
        ],
      ),
      const DsNavSection(
        id: 'data',
        label: 'Data & Chips',
        icon: Icons.table_chart_outlined,
        options: [
          DsSectionOption(id: 'filtered', label: 'Filterable table'),
        ],
      ),
    ];

    return DsMaterialAdminShell(
      sections: sections,
      selectedSectionId: _sectionId,
      selectedOptionId: _optionId,
      onSectionSelected: (id) {
        final target = sections.firstWhere((s) => s.id == id);
        setState(() {
          _sectionId = id;
          _optionId = target.options.first.id;
        });
      },
      onOptionSelected: (opt) => setState(() => _optionId = opt),
      body: _sectionId == 'data'
          ? _buildDataBody(context)
          : _buildTonalBody(context),
    );
  }

  Widget _buildTonalBody(BuildContext context) {
    final brand = context.brand;
    final cs = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: EdgeInsets.all(brand.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card.filled(
            color: cs.primaryContainer,
            child: Padding(
              padding: EdgeInsets.all(brand.spacing.lg),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Material 3 Preset: ${_densityPreset.name}',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: cs.onPrimaryContainer,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Tonal surfaces, NavigationRail/NavigationBar adaptation, and BrandConfig seed derivation.',
                          style: TextStyle(color: cs.onPrimaryContainer),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: () => showPreviewSnack(context, 'Material 3 primary action'),
                    child: const Text('Run check'),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: brand.spacing.md),
          Wrap(
            spacing: brand.spacing.md,
            runSpacing: brand.spacing.md,
            children: const [
              SizedBox(
                width: 240,
                child: DsStatCard(
                  label: 'Settlement volume',
                  value: 'R\$ 842k',
                  delta: '+14.2% MoM',
                  icon: Icons.payments_outlined,
                ),
              ),
              SizedBox(
                width: 240,
                child: DsStatCard(
                  label: 'P95 API Latency',
                  value: '64 ms',
                  delta: 'Within SLA',
                  icon: Icons.bolt_outlined,
                ),
              ),
              SizedBox(
                width: 240,
                child: DsStatCard(
                  label: 'Active Merchants',
                  value: '1,290',
                  delta: '+48 this week',
                  icon: Icons.storefront_outlined,
                ),
              ),
            ],
          ),
          SizedBox(height: brand.spacing.lg),
          Card.outlined(
            child: Padding(
              padding: EdgeInsets.all(brand.spacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Material 3 Control Gallery', style: Theme.of(context).textTheme.titleMedium),
                  SizedBox(height: brand.spacing.md),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton(onPressed: () {}, child: const Text('Filled')),
                      FilledButton.tonal(onPressed: () {}, child: const Text('Tonal')),
                      OutlinedButton(onPressed: () {}, child: const Text('Outlined')),
                      TextButton(onPressed: () {}, child: const Text('Text')),
                    ],
                  ),
                  SizedBox(height: brand.spacing.md),
                  const LinearProgressIndicator(value: 0.68),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataBody(BuildContext context) {
    final brand = context.brand;
    final rows = kSampleDeployments
        .where((item) => _selectedFilters.isEmpty || _selectedFilters.contains(item.status))
        .toList();

    return SingleChildScrollView(
      padding: EdgeInsets.all(brand.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['Healthy', 'Degraded', 'Failed', 'Queued'].map((status) {
              final selected = _selectedFilters.contains(status);
              return FilterChip(
                label: Text(status),
                selected: selected,
                onSelected: (v) {
                  setState(() {
                    if (v) {
                      _selectedFilters.add(status);
                    } else {
                      _selectedFilters.remove(status);
                    }
                  });
                },
              );
            }).toList(),
          ),
          SizedBox(height: brand.spacing.md),
          DsDataTable(
            columns: const ['ID', 'Service', 'Status', 'Region', 'Owner'],
            rows: [
              for (final item in rows)
                [
                  Text(item.id),
                  Text(item.service),
                  DsBadge(label: item.status, tone: item.tone),
                  Text(item.region),
                  Text(item.owner),
                ],
            ],
          ),
        ],
      ),
    );
  }
}
