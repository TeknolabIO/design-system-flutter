import 'package:ds_starter/ds_starter.dart';
import 'package:flutter/material.dart';

import 'showcase_state.dart';

/// Top control bar that lets reviewers switch flows (Login / Onboarding / Dashboard),
/// toggle light/dark mode, and test BrandConfig color presets live.
class ShowcaseControlBar extends StatelessWidget {
  const ShowcaseControlBar({
    super.key,
    required this.tier,
    required this.flow,
    required this.onFlowChanged,
    required this.preset,
    required this.onPresetChanged,
    required this.darkMode,
    required this.onDarkModeChanged,
    this.extraTrailing,
  });

  final ShowcaseTier tier;
  final ShowcaseFlow flow;
  final ValueChanged<ShowcaseFlow> onFlowChanged;
  final BrandPreset preset;
  final ValueChanged<BrandPreset> onPresetChanged;
  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;
  final Widget? extraTrailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
    final border = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    final pillAccent = isDark && preset.primary.computeLuminance() < 0.25
        ? Color.lerp(preset.primary, Colors.white, 0.80)!
        : preset.primary;

    return Material(
      color: bg,
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: border)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: pillAccent.withValues(alpha: isDark ? 0.16 : 0.14),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: pillAccent.withValues(alpha: isDark ? 0.42 : 0.35)),
                  ),
                  child: Text(
                    '${tier.packageName} • ${tier.title}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: pillAccent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SegmentedButton<ShowcaseFlow>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                  ),
                  segments: const [
                    ButtonSegment(
                      value: ShowcaseFlow.login,
                      label: Text('Login'),
                      icon: Icon(Icons.lock_outline, size: 16),
                    ),
                    ButtonSegment(
                      value: ShowcaseFlow.onboarding,
                      label: Text('Onboarding'),
                      icon: Icon(Icons.rocket_launch_outlined, size: 16),
                    ),
                    ButtonSegment(
                      value: ShowcaseFlow.dashboard,
                      label: Text('Dashboard'),
                      icon: Icon(Icons.dashboard_outlined, size: 16),
                    ),
                  ],
                  selected: {flow},
                  onSelectionChanged: (set) => onFlowChanged(set.first),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ...kBrandPresets.map((item) {
                  final selected = item.id == preset.id;
                  return Tooltip(
                    message: item.label,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => onPresetChanged(item),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [item.primary, item.secondary],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border: Border.all(
                            color: selected
                                ? (isDark ? Colors.white : Colors.black87)
                                : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                IconButton(
                  tooltip: darkMode ? 'Switch to light mode' : 'Switch to dark mode',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => onDarkModeChanged(!darkMode),
                  icon: Icon(darkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
                ),
                ?extraTrailing,
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Reusable onboarding steps for all tiers.
List<DsOnboardingStep> buildDemoOnboardingSteps({
  required String workspaceName,
  required ValueChanged<String> onWorkspaceChanged,
  required String selectedRegion,
  required ValueChanged<String> onRegionChanged,
  required bool enableAlerts,
  required ValueChanged<bool> onAlertsChanged,
}) {
  return [
    DsOnboardingStep(
      title: '1. Configure your workspace',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Define the organization name and primary AWS region for this fictional frontend preview.',
          ),
          const SizedBox(height: 16),
          DsTextField(
            label: 'Workspace name',
            hint: workspaceName,
            helper: 'Shown in the admin top bar and audit trail.',
            onSubmitted: onWorkspaceChanged,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['us-east-1', 'sa-east-1', 'eu-west-1'].map((region) {
              return ChoiceChip(
                label: Text(region),
                selected: selectedRegion == region,
                onSelected: (_) => onRegionChanged(region),
              );
            }).toList(),
          ),
        ],
      ),
    ),
    DsOnboardingStep(
      title: '2. Operational notifications',
      optional: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Optional step: choose whether deployment anomalies trigger instant alerts.',
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Enable latency & failure alerts'),
            subtitle: const Text('Simulated frontend toggle — no backend calls.'),
            value: enableAlerts,
            onChanged: onAlertsChanged,
          ),
        ],
      ),
    ),
    DsOnboardingStep(
      title: '3. Ready to enter dashboard',
      body: DsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Summary', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Workspace: $workspaceName'),
            Text('Primary region: $selectedRegion'),
            Text('Alerts: ${enableAlerts ? "Enabled" : "Disabled"}'),
            const SizedBox(height: 12),
            const DsBadge(label: 'Frontend Preview Ready', tone: DsBadgeTone.success),
          ],
        ),
      ),
    ),
  ];
}

void showPreviewSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
}
