import 'package:ds_shadcn/ds_shadcn.dart';
import 'package:ds_starter/ds_starter.dart';
import 'package:flutter/material.dart';

import 'shared_widgets.dart';
import 'showcase_state.dart';

/// Tier 2: Minimalist (`ds_shadcn`).
/// Uses ShadApp + ShadcnBrandBridge + ShadcnAdminShellAdapter + real shadcn_ui components.
class ShadcnTierShowcase extends StatefulWidget {
  const ShadcnTierShowcase({super.key});

  @override
  State<ShadcnTierShowcase> createState() => _ShadcnTierShowcaseState();
}

class _ShadcnTierShowcaseState extends State<ShadcnTierShowcase> {
  BrandPreset _preset = kBrandPresets[5]; // Zinc Mono default for crisp shadcn look
  bool _darkMode = false;
  ShowcaseFlow _flow = ShowcaseFlow.dashboard;

  String _sectionId = 'dashboard';
  String _optionId = 'overview';
  bool _autoRollout = true;
  bool _strictAudit = false;

  String _workspaceName = 'Teknolab Studio';
  String _region = 'us-east-1';
  bool _alerts = true;

  @override
  Widget build(BuildContext context) {
    final brand = _preset.toBrandConfig();
    final materialTheme = _darkMode ? BrandTheme.dark(brand) : BrandTheme.light(brand);

    return ShadApp(
      title: '${brand.brandName} • Shadcn Tier',
      localizationsDelegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      theme: ShadcnBrandBridge.theme(
        brand,
        brightness: _darkMode ? Brightness.dark : Brightness.light,
      ),
      home: Theme(
        data: materialTheme,
        child: Builder(
          builder: (context) {
            return Column(
              children: [
                ShowcaseControlBar(
                  tier: ShowcaseTier.shadcn,
                  flow: _flow,
                  onFlowChanged: (next) => setState(() => _flow = next),
                  preset: _preset,
                  onPresetChanged: (next) => setState(() => _preset = next),
                  darkMode: _darkMode,
                  onDarkModeChanged: (next) => setState(() => _darkMode = next),
                ),
                Expanded(child: _buildFlow(context)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildFlow(BuildContext context) {
    return switch (_flow) {
      ShowcaseFlow.login => _buildShadcnLogin(context),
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

  Widget _buildShadcnLogin(BuildContext context) {
    final shadTheme = ShadTheme.of(context);
    return Scaffold(
      backgroundColor: shadTheme.colorScheme.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ShadCard(
              title: Text('Sign in to ${_preset.brandName}'),
              description: const Text(
                'Minimalist shadcn_ui authentication card powered by ShadcnBrandBridge.',
              ),
              footer: Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  ShadButton.outline(
                    onPressed: () => setState(() => _flow = ShowcaseFlow.dashboard),
                    child: const Text('Skip to Dashboard'),
                  ),
                  ShadButton(
                    onPressed: () {
                      showPreviewSnack(context, 'Signed in (shadcn preview).');
                      setState(() => _flow = ShowcaseFlow.onboarding);
                    },
                    child: const Text('Continue'),
                  ),
                ],
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ShadInput(
                      placeholder: Text('name@teknolab.example'),
                    ),
                    SizedBox(height: 12),
                    ShadInput(
                      placeholder: Text('••••••••••••'),
                      obscureText: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboard(BuildContext context) {
    final sections = [
      DsNavSection(
        id: 'dashboard',
        label: 'Console',
        icon: Icons.grid_view_outlined,
        options: const [
          DsSectionOption(id: 'overview', label: 'Overview'),
          DsSectionOption(id: 'deployments', label: 'Deployments'),
        ],
        actions: [
          DsSectionAction(
            id: 'sync',
            label: 'Sync state',
            icon: Icons.refresh,
            onPressed: () => showPreviewSnack(context, 'Synchronized shadcn workspace.'),
          ),
        ],
      ),
      DsNavSection(
        id: 'gallery',
        label: 'Shadcn Gallery',
        icon: Icons.widgets_outlined,
        options: const [
          DsSectionOption(id: 'components', label: 'Core components'),
          DsSectionOption(id: 'alerts', label: 'Alerts & toggles'),
        ],
      ),
    ];

    return ShadcnAdminShellAdapter(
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
      body: _sectionId == 'gallery'
          ? _buildGallery(context)
          : _buildConsoleBody(context),
    );
  }

  Widget _buildConsoleBody(BuildContext context) {
    final brand = context.brand;
    return SingleChildScrollView(
      padding: EdgeInsets.all(brand.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: const [
              SizedBox(
                width: 240,
                child: ShadCard(
                  title: Text('Monthly Requests'),
                  description: Text('+18.4% from last month'),
                  child: Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      '1.42M',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 240,
                child: ShadCard(
                  title: Text('Edge Cache Hit'),
                  description: Text('CloudFront OAC ratio'),
                  child: Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      '96.8%',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 240,
                child: ShadCard(
                  title: Text('Active Tenants'),
                  description: Text('4 enterprise workspaces'),
                  child: Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      '128',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ShadCard(
            title: const Text('Recent Deployments'),
            description: const Text('Crisp bordered table using BrandConfig + shadcn_ui badges.'),
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('ID')),
                    DataColumn(label: Text('Service')),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Region')),
                    DataColumn(label: Text('Owner')),
                  ],
                  rows: [
                    for (final item in kSampleDeployments)
                      DataRow(cells: [
                        DataCell(Text(item.id)),
                        DataCell(Text(item.service)),
                        DataCell(
                          item.status == 'Healthy'
                              ? ShadBadge(child: Text(item.status))
                              : item.status == 'Failed'
                                  ? ShadBadge.destructive(child: Text(item.status))
                                  : ShadBadge.outline(child: Text(item.status)),
                        ),
                        DataCell(Text(item.region)),
                        DataCell(Text(item.owner)),
                      ]),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGallery(BuildContext context) {
    final brand = context.brand;
    return SingleChildScrollView(
      padding: EdgeInsets.all(brand.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShadCard(
            title: const Text('Buttons & Badges'),
            description: const Text('Direct shadcn_ui primitives mapped from BrandConfig.'),
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ShadButton(
                        onPressed: () => showPreviewSnack(context, 'ShadButton primary'),
                        child: const Text('Primary'),
                      ),
                      ShadButton.secondary(
                        onPressed: () => showPreviewSnack(context, 'ShadButton secondary'),
                        child: const Text('Secondary'),
                      ),
                      ShadButton.outline(
                        onPressed: () => showPreviewSnack(context, 'ShadButton outline'),
                        child: const Text('Outline'),
                      ),
                      ShadButton.ghost(
                        onPressed: () => showPreviewSnack(context, 'ShadButton ghost'),
                        child: const Text('Ghost'),
                      ),
                      ShadButton.destructive(
                        onPressed: () => showPreviewSnack(context, 'ShadButton destructive'),
                        child: const Text('Destructive'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ShadBadge(child: Text('Production')),
                      ShadBadge.secondary(child: Text('Staging')),
                      ShadBadge.outline(child: Text('Preview')),
                      ShadBadge.destructive(child: Text('Deprecated')),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ShadCard(
            title: const Text('Interactive Switches & Progress'),
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShadSwitch(
                    value: _autoRollout,
                    onChanged: (v) => setState(() => _autoRollout = v),
                    label: const Text('Automatic canary rollout'),
                    sublabel: const Text('Promotes green builds after 5 minutes.'),
                  ),
                  const SizedBox(height: 12),
                  ShadSwitch(
                    value: _strictAudit,
                    onChanged: (v) => setState(() => _strictAudit = v),
                    label: const Text('Require hardware MFA for destructive actions'),
                  ),
                  const SizedBox(height: 16),
                  const ShadProgress(value: 0.76),
                  const SizedBox(height: 16),
                  const ShadAlert(
                    icon: Icon(Icons.info_outline),
                    title: Text('Shadcn Brand Bridge Active'),
                    description: Text(
                      'Switch brand presets or dark mode in the top bar to see ShadColorScheme update live.',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
