import 'package:ds_starter/ds_starter.dart';
import 'package:flutter/material.dart';

import 'shared_widgets.dart';
import 'showcase_state.dart';

/// Tier 1: Restricted & Opinionated (`ds_starter`).
/// Demonstrates DsStarterApp, DsLoginPage, DsOnboardingPage, DsAdminShell,
/// section-specific options/actions, KPI DsStatCard, filterable DsDataTable,
/// and DsEmptyState / DsLoadingState / DsErrorState.
class StarterTierShowcase extends StatefulWidget {
  const StarterTierShowcase({super.key});

  @override
  State<StarterTierShowcase> createState() => _StarterTierShowcaseState();
}

class _StarterTierShowcaseState extends State<StarterTierShowcase> {
  BrandPreset _preset = kBrandPresets.first;
  bool _darkMode = false;
  ShowcaseFlow _flow = ShowcaseFlow.dashboard;

  String _sectionId = 'overview';
  String _optionId = 'all';
  String _searchQuery = '';
  String _statePreview = 'empty';

  String _workspaceName = 'Teknolab Core';
  String _region = 'us-east-1';
  bool _alerts = true;

  @override
  Widget build(BuildContext context) {
    final brand = _preset.toBrandConfig();
    return DsStarterApp(
      brand: brand,
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      home: Builder(
        builder: (context) {
          return Column(
            children: [
              ShowcaseControlBar(
                tier: ShowcaseTier.starter,
                flow: _flow,
                onFlowChanged: (next) => setState(() => _flow = next),
                preset: _preset,
                onPresetChanged: (next) => setState(() => _preset = next),
                darkMode: _darkMode,
                onDarkModeChanged: (next) => setState(() => _darkMode = next),
              ),
              Expanded(child: _buildActiveFlow(context)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildActiveFlow(BuildContext context) {
    return switch (_flow) {
      ShowcaseFlow.login => DsLoginPage(
          title: 'Welcome back',
          subtitle: 'Sign in to ${_preset.brandName} (frontend-only preview — any input works).',
          onSubmit: (email, _) {
            showPreviewSnack(
              context,
              'Signed in as ${email.isEmpty ? "demo@teknolab.example" : email}',
            );
            setState(() => _flow = ShowcaseFlow.onboarding);
          },
          onForgotPassword: () => showPreviewSnack(
            context,
            'Password reset flow triggered (fictional preview).',
          ),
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
          onFinished: () {
            showPreviewSnack(context, 'Onboarding completed for $_workspaceName.');
            setState(() => _flow = ShowcaseFlow.dashboard);
          },
        ),
      ShowcaseFlow.dashboard => _buildDashboard(context),
    };
  }

  Widget _buildDashboard(BuildContext context) {
    final sections = [
      DsNavSection(
        id: 'overview',
        label: 'Overview',
        icon: Icons.dashboard_outlined,
        options: const [
          DsSectionOption(id: 'all', label: 'All metrics', icon: Icons.insights),
          DsSectionOption(id: 'healthy', label: 'Healthy only', icon: Icons.check_circle_outline),
          DsSectionOption(id: 'incidents', label: 'Attention needed', icon: Icons.warning_amber_outlined),
        ],
        actions: [
          DsSectionAction(
            id: 'export',
            label: 'Export CSV',
            icon: Icons.download_outlined,
            onPressed: () => showPreviewSnack(context, 'Exported fictional telemetry CSV.'),
          ),
          DsSectionAction(
            id: 'deploy',
            label: 'New release',
            icon: Icons.add,
            onPressed: () => showPreviewSnack(context, 'Simulated release modal opened.'),
          ),
        ],
      ),
      DsNavSection(
        id: 'team',
        label: 'Team & Roles',
        icon: Icons.group_outlined,
        options: const [
          DsSectionOption(id: 'members', label: 'Members'),
          DsSectionOption(id: 'roles', label: 'Role matrix'),
        ],
        actions: [
          DsSectionAction(
            id: 'invite',
            label: 'Invite member',
            icon: Icons.person_add_alt_1_outlined,
            onPressed: () => showPreviewSnack(context, 'Invite dialog simulated (frontend-only).'),
          ),
        ],
      ),
      DsNavSection(
        id: 'states',
        label: 'Screen States',
        icon: Icons.layers_outlined,
        options: const [
          DsSectionOption(id: 'empty', label: 'Empty state'),
          DsSectionOption(id: 'loading', label: 'Loading state'),
          DsSectionOption(id: 'error', label: 'Error state'),
        ],
      ),
      DsNavSection(
        id: 'settings',
        label: 'Brand & Settings',
        icon: Icons.tune_outlined,
        options: const [
          DsSectionOption(id: 'tokens', label: 'Active BrandConfig'),
          DsSectionOption(id: 'buttons', label: 'Button variants'),
        ],
      ),
    ];

    return DsAdminShell(
      sections: sections,
      selectedSectionId: _sectionId,
      selectedOptionId: _optionId,
      userLabel: 'Leandro (Preview)',
      onSectionSelected: (id) {
        final target = sections.firstWhere((s) => s.id == id);
        setState(() {
          _sectionId = id;
          _optionId = target.options.isNotEmpty ? target.options.first.id : '';
          if (id == 'states') _statePreview = 'empty';
        });
      },
      onOptionSelected: (opt) {
        setState(() {
          _optionId = opt;
          if (_sectionId == 'states') _statePreview = opt;
        });
      },
      body: switch (_sectionId) {
        'overview' => _buildOverviewBody(context),
        'team' => _buildTeamBody(context),
        'states' => _buildStatesBody(context),
        _ => _buildSettingsBody(context),
      },
    );
  }

  Widget _buildOverviewBody(BuildContext context) {
    final brand = context.brand;
    final filtered = kSampleDeployments.where((row) {
      if (_optionId == 'healthy' && row.status != 'Healthy') return false;
      if (_optionId == 'incidents' && row.status == 'Healthy') return false;
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return row.service.toLowerCase().contains(q) ||
            row.owner.toLowerCase().contains(q) ||
            row.region.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return SingleChildScrollView(
      padding: EdgeInsets.all(brand.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth > 960
                  ? 4
                  : constraints.maxWidth > 560
                      ? 2
                      : 1;
              final itemWidth =
                  (constraints.maxWidth - (columns - 1) * brand.spacing.md) / columns;
              final stats = const [
                ('Active services', '24', '+3 this week', Icons.cloud_done_outlined),
                ('Success rate', '99.94%', '+0.12% vs 30d', Icons.verified_outlined),
                ('Median latency', '42 ms', '-8 ms faster', Icons.speed_outlined),
                ('Open incidents', '2', '1 degraded, 1 failed', Icons.notifications_active_outlined),
              ];
              return Wrap(
                spacing: brand.spacing.md,
                runSpacing: brand.spacing.md,
                children: [
                  for (final stat in stats)
                    SizedBox(
                      width: itemWidth,
                      child: DsStatCard(
                        label: stat.$1,
                        value: stat.$2,
                        delta: stat.$3,
                        icon: stat.$4,
                      ),
                    ),
                ],
              );
            },
          ),
          SizedBox(height: brand.spacing.lg),
          Row(
            children: [
              Expanded(
                child: DsTextField(
                  label: 'Filter deployments',
                  hint: 'Search by service, owner, or region...',
                  onSubmitted: (value) => setState(() => _searchQuery = value.trim()),
                  suffix: _searchQuery.isEmpty
                      ? const Icon(Icons.search)
                      : IconButton(
                          onPressed: () => setState(() => _searchQuery = ''),
                          icon: const Icon(Icons.clear),
                        ),
                ),
              ),
              SizedBox(width: brand.spacing.md),
              DsButton(
                label: 'Reset filter',
                variant: DsButtonVariant.secondary,
                onPressed: () => setState(() {
                  _searchQuery = '';
                  _optionId = 'all';
                }),
              ),
            ],
          ),
          SizedBox(height: brand.spacing.md),
          if (filtered.isEmpty)
            DsEmptyState(
              title: 'No matching deployments',
              message: 'Adjust the section filter or search query to see fictional rows.',
              actionLabel: 'Show all',
              onAction: () => setState(() {
                _searchQuery = '';
                _optionId = 'all';
              }),
            )
          else
            DsDataTable(
              columns: const ['ID', 'Service', 'Region', 'Status', 'Owner', 'Latency', 'Updated'],
              rows: [
                for (final row in filtered)
                  [
                    Text(row.id, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(row.service),
                    Text(row.region),
                    DsBadge(label: row.status, tone: row.tone),
                    Text(row.owner),
                    Text(row.latencyMs > 0 ? '${row.latencyMs} ms' : '—'),
                    Text(row.updatedAt),
                  ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildTeamBody(BuildContext context) {
    final brand = context.brand;
    return SingleChildScrollView(
      padding: EdgeInsets.all(brand.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_optionId == 'roles')
            DsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Role Permissions Matrix', style: Theme.of(context).textTheme.titleMedium),
                  SizedBox(height: brand.spacing.sm),
                  const Text('Owner: full billing + infra + members'),
                  const Text('Admin: deployments + members'),
                  const Text('Operator: deployments + logs'),
                  const Text('Viewer: read-only dashboards'),
                ],
              ),
            )
          else
            DsDataTable(
              columns: const ['Member', 'Email', 'Role', 'Status', 'Last active'],
              rows: [
                for (final m in kSampleMembers)
                  [
                    Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(m.email),
                    DsBadge(label: m.role, tone: DsBadgeTone.neutral),
                    DsBadge(label: m.status, tone: m.tone),
                    Text(m.lastActive),
                  ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildStatesBody(BuildContext context) {
    return switch (_statePreview) {
      'loading' => const DsLoadingState(label: 'Synchronizing fictional metrics...'),
      'error' => DsErrorState(
          title: 'Could not reach upstream API',
          message: 'Simulated error state for reviewing recovery UX in ds_starter.',
          onRetry: () => showPreviewSnack(context, 'Retry tapped (simulated).'),
        ),
      _ => DsEmptyState(
          title: 'No audit events yet',
          message: 'Once fictional jobs run, structured audit entries appear here.',
          actionLabel: 'Create sample event',
          onAction: () => showPreviewSnack(context, 'Sample event created (simulated).'),
        ),
    };
  }

  Widget _buildSettingsBody(BuildContext context) {
    final brand = context.brand;
    return SingleChildScrollView(
      padding: EdgeInsets.all(brand.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Active BrandConfig', style: Theme.of(context).textTheme.titleMedium),
                SizedBox(height: brand.spacing.sm),
                Text('Brand name: ${brand.brandName}'),
                Text('Primary: #${brand.primary.toARGB32().toRadixString(16).toUpperCase()}'),
                Text('Secondary: #${brand.secondary.toARGB32().toRadixString(16).toUpperCase()}'),
                Text('Breakpoints: medium=${brand.breakpoints.medium}, expanded=${brand.breakpoints.expanded}, large=${brand.breakpoints.large}'),
                SizedBox(height: brand.spacing.md),
                Wrap(
                  spacing: brand.spacing.sm,
                  runSpacing: brand.spacing.sm,
                  children: [
                    DsButton(
                      label: 'Primary',
                      onPressed: () => showPreviewSnack(context, 'Primary button clicked'),
                    ),
                    DsButton(
                      label: 'Secondary',
                      variant: DsButtonVariant.secondary,
                      onPressed: () => showPreviewSnack(context, 'Secondary button clicked'),
                    ),
                    DsButton(
                      label: 'Ghost',
                      variant: DsButtonVariant.ghost,
                      onPressed: () => showPreviewSnack(context, 'Ghost button clicked'),
                    ),
                    DsButton(
                      label: 'Destructive',
                      variant: DsButtonVariant.destructive,
                      onPressed: () => showPreviewSnack(context, 'Destructive button clicked'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
