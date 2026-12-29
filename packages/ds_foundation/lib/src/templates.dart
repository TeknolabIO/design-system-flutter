import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter/material.dart';

import 'atoms.dart';
import 'locale.dart';
import 'look.dart';
import 'molecules.dart';
import 'organisms.dart';
import 'side_nav_panel.dart';

/// Top bar, optional side nav, scrollable body and optional footer.
class DsAppShell extends StatelessWidget {
  const DsAppShell({
    super.key,
    required this.title,
    required this.navItems,
    required this.selectedNavId,
    required this.body,
    this.subtitle,
    this.breadcrumb,
    this.search,
    this.onNavSelected,
    this.actions = const [],
    this.footer,
    this.sideNavTone = DsSideNavTone.surface,
    this.brandHeader,
    this.sideNavFooter,
    this.maxContentWidth,
    this.sideNavPanel = true,
    this.railSubmenuBehavior = DsRailSubmenuBehavior.flyout,
    this.sideNavStyleMode,
    this.initialSideNavStyleMode = DsSideNavStyleMode.auto,
    this.onSideNavStyleModeChanged,
    this.sideNavWidth,
    this.initialSideNavWidth = 272,
    this.onSideNavWidthChanged,
    this.sideNavHidden,
    this.onSideNavHiddenChanged,
    this.sideNavResizable = true,
    this.sideNavHideable = true,
    this.openNavigationTooltip,
    this.sideNavLabels = const DsSideNavLabels(),
  });

  final String title;
  final String? subtitle;
  final String? breadcrumb;
  final Widget? search;
  final List<DsNavItem> navItems;
  final String selectedNavId;
  final ValueChanged<String>? onNavSelected;
  final Widget body;
  final List<Widget> actions;
  final Widget? footer;
  final DsSideNavTone sideNavTone;
  final Widget? brandHeader;
  final Widget? sideNavFooter;
  final double? maxContentWidth;

  /// Wraps the side navigation in a [DsSideNavPanel] (drag resizing, style
  /// toggle, hide/restore). Set to false for the fixed 248 px side nav.
  final bool sideNavPanel;

  /// Group behavior in the large-icon rail style.
  final DsRailSubmenuBehavior railSubmenuBehavior;
  final DsSideNavStyleMode? sideNavStyleMode;
  final DsSideNavStyleMode initialSideNavStyleMode;
  final ValueChanged<DsSideNavStyleMode>? onSideNavStyleModeChanged;
  final double? sideNavWidth;
  final double initialSideNavWidth;
  final ValueChanged<double>? onSideNavWidthChanged;
  final bool? sideNavHidden;
  final ValueChanged<bool>? onSideNavHiddenChanged;
  final bool sideNavResizable;
  final bool sideNavHideable;

  /// Tooltip of the narrow-layout menu button. Defaults to
  /// [MaterialLocalizations.openAppDrawerTooltip], or `Open navigation`.
  final String? openNavigationTooltip;

  /// Tooltips and the resize label of the side navigation panel.
  final DsSideNavLabels sideNavLabels;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        final nav = DsSideNav(
          items: navItems,
          selectedId: selectedNavId,
          onSelected: onNavSelected,
          tone: sideNavTone,
          header: brandHeader,
          footer: sideNavFooter,
          railSubmenuBehavior: railSubmenuBehavior,
        );

        final content = maxContentWidth != null
            ? Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxContentWidth!),
                  child: body,
                ),
              )
            : body;

        return Scaffold(
          backgroundColor: paint.colors.canvas,
          drawer: wide ? null : Drawer(backgroundColor: paint.colors.surface, child: nav),
          body: wide && navItems.isNotEmpty && sideNavPanel
              ? DsSideNavPanel(
                  items: navItems,
                  selectedId: selectedNavId,
                  onSelected: onNavSelected,
                  tone: sideNavTone,
                  header: brandHeader,
                  navFooter: sideNavFooter,
                  railSubmenuBehavior: railSubmenuBehavior,
                  styleMode: sideNavStyleMode,
                  initialStyleMode: initialSideNavStyleMode,
                  onStyleModeChanged: onSideNavStyleModeChanged,
                  width: sideNavWidth,
                  initialWidth: initialSideNavWidth,
                  onWidthChanged: onSideNavWidthChanged,
                  hidden: sideNavHidden,
                  onHiddenChanged: onSideNavHiddenChanged,
                  resizable: sideNavResizable,
                  hideable: sideNavHideable,
                  labels: sideNavLabels,
                  child: Column(
                    children: [
                      Builder(
                        builder: (context) => DsTopBar(
                          title: title,
                          subtitle: subtitle,
                          breadcrumb: breadcrumb,
                          search: search,
                          actions: actions,
                        ),
                      ),
                      Expanded(child: content),
                      ?footer,
                    ],
                  ),
                )
              : Row(
            children: [
              if (wide && navItems.isNotEmpty) nav,
              Expanded(
                child: Column(
                  children: [
                    Builder(
                      builder: (context) => DsTopBar(
                        title: title,
                        subtitle: subtitle,
                        breadcrumb: breadcrumb,
                        search: wide ? search : null,
                        leading: wide || navItems.isEmpty
                            ? null
                            : DsIconButton(
                                icon: Icons.menu,
                                tooltip: openNavigationTooltip ??
                                    dsMaterialLocalizations(context)
                                        ?.openAppDrawerTooltip ??
                                    'Open navigation',
                                onPressed: () => Scaffold.of(context).openDrawer(),
                              ),
                        actions: actions,
                      ),
                    ),
                    Expanded(child: content),
                    ?footer,
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Executive hub with page header, responsive KPI grid and primary/secondary body.
class DsHubTemplate extends StatelessWidget {
  const DsHubTemplate({
    super.key,
    required this.title,
    required this.body,
    this.eyebrow,
    this.subtitle,
    this.actions = const [],
    this.metrics = const [],
    this.secondaryBody,
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final List<Widget> actions;
  final List<Widget> metrics;
  final Widget body;
  final Widget? secondaryBody;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isWide = width >= 960;
        final cols = width >= 1024
            ? 4
            : width >= 600
                ? 2
                : 1;
        const gap = 16.0;
        final pad = width >= 600 ? paint.brand.spacing.lg : paint.brand.spacing.md;
        final innerWidth = (width - pad * 2).clamp(200.0, 2400.0);
        final cardWidth = (innerWidth - gap * (cols - 1)) / cols;

        return ColoredBox(
          color: paint.colors.canvas,
          child: ListView(
            padding: EdgeInsets.all(pad),
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: paint.brand.spacing.md,
                runSpacing: paint.brand.spacing.sm,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (eyebrow != null) ...[
                        Text(
                          eyebrow!.toUpperCase(),
                          style: TextStyle(
                            color: paint.colors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.9,
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                      Text(
                        title,
                        style: TextStyle(
                          color: paint.colors.ink,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle!,
                          style: TextStyle(color: paint.colors.muted, fontSize: 14),
                        ),
                      ],
                    ],
                  ),
                  if (actions.isNotEmpty)
                    Wrap(
                      spacing: paint.brand.spacing.sm,
                      runSpacing: paint.brand.spacing.xs,
                      children: actions,
                    ),
                ],
              ),
              if (metrics.isNotEmpty) ...[
                const SizedBox(height: 24),
                Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final metric in metrics)
                      SizedBox(width: cardWidth, child: metric),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              if (secondaryBody != null && isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: body),
                    const SizedBox(width: 20),
                    Expanded(flex: 1, child: secondaryBody!),
                  ],
                )
              else if (secondaryBody != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    body,
                    const SizedBox(height: 20),
                    secondaryBody!,
                  ],
                )
              else
                body,
            ],
          ),
        );
      },
    );
  }
}

/// Centered authentication card with subtle surface backdrop and optional split aside.
class DsAuthTemplate extends StatelessWidget {
  const DsAuthTemplate({
    super.key,
    required this.title,
    required this.child,
    this.eyebrow,
    this.subtitle,
    this.brandMark,
    this.footer,
    this.aside,
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final Widget? brandMark;
  final Widget child;
  final Widget? footer;
  final Widget? aside;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final card = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: paint.shape,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: paint.colors.isDark ? 0.36 : 0.07),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: DsSurfaceCard(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (brandMark != null) ...[
                Align(alignment: Alignment.centerLeft, child: brandMark!),
                const SizedBox(height: 20),
              ],
              if (eyebrow != null) ...[
                Text(
                  eyebrow!.toUpperCase(),
                  style: TextStyle(
                    color: paint.colors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 6),
              ],
              Text(
                title,
                style: TextStyle(
                  color: paint.colors.ink,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(
                  subtitle!,
                  style: TextStyle(color: paint.colors.muted, fontSize: 14, height: 1.4),
                ),
              ],
              const SizedBox(height: 24),
              child,
              if (footer != null) ...[
                const SizedBox(height: 20),
                Divider(color: paint.colors.border, height: 1),
                const SizedBox(height: 16),
                footer!,
              ],
            ],
          ),
        ),
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: paint.colors.canvas,
        gradient: RadialGradient(
          center: const Alignment(0, -0.65),
          radius: 1.15,
          colors: [
            paint.colors.primary.withValues(alpha: paint.colors.isDark ? 0.14 : 0.08),
            paint.colors.canvas,
          ],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showSplit = aside != null && constraints.maxWidth >= 900;
          if (showSplit) {
            return Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      border: Border(
                        right: BorderSide(color: paint.colors.border, width: paint.borderWidth),
                      ),
                    ),
                    child: Center(child: aside!),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(32),
                      child: card,
                    ),
                  ),
                ),
              ],
            );
          }
          return Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(paint.brand.spacing.lg),
              child: card,
            ),
          );
        },
      ),
    );
  }
}

/// Admin management section with header, optional toolbar and card/table body.
class DsSectionTemplate extends StatelessWidget {
  const DsSectionTemplate({
    super.key,
    required this.title,
    required this.child,
    this.breadcrumb,
    this.subtitle,
    this.actions = const [],
    this.toolbar,
    this.wrapInCard = true,
  });

  final String title;
  final String? breadcrumb;
  final String? subtitle;
  final List<Widget> actions;
  final Widget? toolbar;
  final Widget child;
  final bool wrapInCard;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return ColoredBox(
      color: paint.colors.canvas,
      child: ListView(
        padding: EdgeInsets.all(paint.brand.spacing.lg),
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: paint.brand.spacing.md,
            runSpacing: paint.brand.spacing.sm,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (breadcrumb != null) ...[
                    Text(
                      breadcrumb!,
                      style: TextStyle(
                        color: paint.colors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    title,
                    style: TextStyle(
                      color: paint.colors.ink,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: TextStyle(color: paint.colors.muted, fontSize: 14),
                    ),
                  ],
                ],
              ),
              if (actions.isNotEmpty)
                Wrap(
                  spacing: paint.brand.spacing.sm,
                  runSpacing: paint.brand.spacing.xs,
                  children: actions,
                ),
            ],
          ),
          if (toolbar != null) ...[
            const SizedBox(height: 20),
            toolbar!,
          ],
          const SizedBox(height: 20),
          if (wrapInCard) DsSurfaceCard(child: child) else child,
        ],
      ),
    );
  }
}


String _defaultStepLabel(int current, int total) => 'STEP $current OF $total';

/// Multi-step onboarding flow with DsStepper, elevated step card, and navigation footer.
class DsOnboardingTemplate extends StatelessWidget {
  const DsOnboardingTemplate({
    super.key,
    required this.steps,
    required this.currentStep,
    required this.title,
    required this.child,
    this.subtitle,
    this.brandMark,
    this.onBack,
    this.onSkip,
    this.onContinue,
    this.continueLabel,
    this.backLabel = 'Back',
    this.skipLabel = 'Skip for now',
    this.stepLabelBuilder,
  });

  final List<String> steps;
  final int currentStep;
  final String title;
  final String? subtitle;
  final Widget? brandMark;
  final Widget child;
  final VoidCallback? onBack;
  final VoidCallback? onSkip;
  final VoidCallback? onContinue;
  final String? continueLabel;
  final String backLabel;
  final String skipLabel;

  /// Builds the step counter above the title. [current] is 1-based.
  /// Defaults to the English text `STEP X OF Y`.
  final String Function(int current, int total)? stepLabelBuilder;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final isLast = steps.isNotEmpty && currentStep >= steps.length - 1;
    final resolvedContinue = continueLabel ?? (isLast ? 'Finish setup' : 'Continue');

    return DecoratedBox(
      decoration: BoxDecoration(
        color: paint.colors.canvas,
        gradient: RadialGradient(
          center: const Alignment(0, -0.75),
          radius: 1.2,
          colors: [
            paint.colors.primary.withValues(alpha: paint.colors.isDark ? 0.12 : 0.06),
            paint.colors.canvas,
          ],
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(paint.brand.spacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (brandMark != null) ...[
                  Align(alignment: Alignment.centerLeft, child: brandMark!),
                  const SizedBox(height: 20),
                ],
                DsStepper(steps: steps, currentIndex: currentStep),
                const SizedBox(height: 24),
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: paint.shape,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: paint.colors.isDark ? 0.30 : 0.06),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: DsSurfaceCard(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          (stepLabelBuilder ?? _defaultStepLabel)(currentStep + 1, steps.length),
                          style: TextStyle(
                            color: paint.colors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.9,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          title,
                          style: TextStyle(
                            color: paint.colors.ink,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            subtitle!,
                            style: TextStyle(
                              color: paint.colors.muted,
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        child,
                        const SizedBox(height: 24),
                        const DsDivider(),
                        const SizedBox(height: 16),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: paint.brand.spacing.sm,
                          runSpacing: paint.brand.spacing.sm,
                          children: [
                            if (onBack != null && currentStep > 0)
                              DsCatalogButton(
                                label: backLabel,
                                variant: DsCatalogButtonVariant.outline,
                                icon: Icons.arrow_back,
                                onPressed: onBack,
                              )
                            else
                              const SizedBox.shrink(),
                            Wrap(
                              spacing: paint.brand.spacing.sm,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (onSkip != null && !isLast)
                                  DsCatalogButton(
                                    label: skipLabel,
                                    variant: DsCatalogButtonVariant.ghost,
                                    onPressed: onSkip,
                                  ),
                                DsCatalogButton(
                                  label: resolvedContinue,
                                  trailingIcon: isLast ? Icons.check : Icons.arrow_forward,
                                  onPressed: onContinue,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


@immutable
class DsSettingsSection {
  const DsSettingsSection({
    required this.id,
    required this.label,
    required this.icon,
    required this.child,
  });

  final String id;
  final String label;
  final IconData icon;
  final Widget child;
}

/// Sectioned settings/preferences layout with sub-nav and sticky save bar.
///
/// Standalone (default) the template fills a bounded height, scrolls its own
/// content and pins the save bar to the bottom. Set [embedded] to true to place
/// it inside another scrolling template, such as [DsSectionTemplate] or a tab
/// body: the outer scroll, the page title and the stretched layout are dropped,
/// while the section menu, the content and the optional save bar stay, and the
/// template sizes itself to its content. A standalone template that receives an
/// unbounded height also falls back to this content-sized layout instead of
/// throwing a layout error.
class DsSettingsTemplate extends StatelessWidget {
  const DsSettingsTemplate({
    super.key,
    required this.title,
    required this.sections,
    required this.selectedSectionId,
    required this.onSectionSelected,
    this.subtitle,
    this.onSave,
    this.onDiscard,
    this.saveLabel = 'Save changes',
    this.discardLabel = 'Discard',
    this.embedded = false,
    this.wideBreakpoint = 820,
  });

  final String title;
  final String? subtitle;
  final List<DsSettingsSection> sections;
  final String selectedSectionId;
  final ValueChanged<String> onSectionSelected;
  final VoidCallback? onSave;
  final VoidCallback? onDiscard;
  final String saveLabel;
  final String discardLabel;

  /// Render inside another scrolling container. Hides [title] and [subtitle],
  /// removes the outer padding and canvas background, and sizes to content.
  final bool embedded;

  /// Minimum width at which the section menu is shown as a left column.
  /// Below it, sections are shown as horizontally scrollable tabs.
  final double wideBreakpoint;

  bool get _hasSaveBar => onSave != null || onDiscard != null;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    final active = sections.firstWhere(
      (s) => s.id == selectedSectionId,
      orElse: () => sections.first,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= wideBreakpoint;
        final boundedHeight = constraints.hasBoundedHeight;
        final fillsHeight = !embedded && boundedHeight;

        final body = _SettingsBody(
          paint: paint,
          sections: sections,
          active: active,
          wide: wide,
          onSectionSelected: onSectionSelected,
          header: embedded ? null : _header(paint),
          compact: embedded,
        );

        if (fillsHeight) {
          return ColoredBox(
            color: paint.colors.canvas,
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.all(paint.brand.spacing.lg),
                    children: [body],
                  ),
                ),
                if (_hasSaveBar) _saveBar(paint, attached: true),
              ],
            ),
          );
        }

        final content = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (embedded)
              body
            else
              Padding(
                padding: EdgeInsets.all(paint.brand.spacing.lg),
                child: body,
              ),
            if (_hasSaveBar) ...[
              SizedBox(height: embedded ? paint.brand.spacing.md : 0),
              _saveBar(paint, attached: !embedded),
            ],
          ],
        );
        if (embedded) return content;
        return ColoredBox(color: paint.colors.canvas, child: content);
      },
    );
  }

  Widget _header(DsPaint paint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: paint.colors.ink,
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(subtitle!, style: TextStyle(color: paint.colors.muted, fontSize: 14)),
        ],
      ],
    );
  }

  Widget _saveBar(DsPaint paint, {required bool attached}) {
    final buttons = Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: paint.brand.spacing.sm,
      runSpacing: paint.brand.spacing.sm,
      children: [
        if (onDiscard != null)
          DsCatalogButton(
            label: discardLabel,
            variant: DsCatalogButtonVariant.outline,
            onPressed: onDiscard,
          ),
        if (onSave != null)
          DsCatalogButton(
            label: saveLabel,
            icon: Icons.check,
            onPressed: onSave,
          ),
      ],
    );
    if (attached) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: paint.brand.spacing.lg,
          vertical: paint.brand.spacing.md,
        ),
        decoration: BoxDecoration(
          color: paint.colors.surface,
          border: Border(
            top: BorderSide(color: paint.colors.border, width: paint.borderWidth),
          ),
        ),
        child: Align(alignment: Alignment.centerRight, child: buttons),
      );
    }
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(top: paint.brand.spacing.md),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: paint.colors.border, width: paint.borderWidth),
        ),
      ),
      child: Align(alignment: Alignment.centerRight, child: buttons),
    );
  }
}

class _SettingsBody extends StatelessWidget {
  const _SettingsBody({
    required this.paint,
    required this.sections,
    required this.active,
    required this.wide,
    required this.onSectionSelected,
    required this.header,
    required this.compact,
  });

  final DsPaint paint;
  final List<DsSettingsSection> sections;
  final DsSettingsSection active;
  final bool wide;
  final ValueChanged<String> onSectionSelected;
  final Widget? header;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null) ...[
          header!,
          const SizedBox(height: 20),
        ],
        if (!wide) ...[
          DsTabs(
            selectedId: active.id,
            onSelected: onSectionSelected,
            tabs: [
              for (final s in sections) DsTabItem(id: s.id, label: s.label, icon: s.icon),
            ],
          ),
          SizedBox(height: compact ? 16 : 20),
          active.child,
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: compact ? 208 : 220,
                child: _SettingsSectionMenu(
                  sections: sections,
                  activeId: active.id,
                  onSectionSelected: onSectionSelected,
                ),
              ),
              SizedBox(width: compact ? 20 : 24),
              Expanded(child: active.child),
            ],
          ),
      ],
    );
  }
}

class _SettingsSectionMenu extends StatelessWidget {
  const _SettingsSectionMenu({
    required this.sections,
    required this.activeId,
    required this.onSectionSelected,
  });

  final List<DsSettingsSection> sections;
  final String activeId;
  final ValueChanged<String> onSectionSelected;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final s in sections)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Semantics(
              button: true,
              selected: s.id == activeId,
              child: Material(
                color: s.id == activeId
                    ? paint.colors.primary.withValues(alpha: 0.12)
                    : Colors.transparent,
                borderRadius: paint.controlShape,
                child: InkWell(
                  borderRadius: paint.controlShape,
                  onTap: () => onSectionSelected(s.id),
                  hoverColor: paint.colors.ink.withValues(alpha: dsOpacity.hover),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Row(
                      children: [
                        Icon(
                          s.icon,
                          size: 18,
                          color: s.id == activeId ? paint.colors.primary : paint.colors.muted,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            s.label,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: s.id == activeId ? paint.colors.ink : paint.colors.muted,
                              fontSize: 13.5,
                              fontWeight: s.id == activeId ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

@immutable
class DsDetailMetaItem {
  const DsDetailMetaItem({required this.label, required this.value});

  final String label;
  final Widget value;
}

/// Entity/record detail page with breadcrumbs, header, main content, metadata sidebar, and timeline.
class DsDetailTemplate extends StatelessWidget {
  const DsDetailTemplate({
    super.key,
    required this.title,
    required this.body,
    this.breadcrumbs = const [],
    this.subtitle,
    this.status,
    this.actions = const [],
    this.metadata = const [],
    this.timeline = const [],
    this.detailsLabel = 'Details',
    this.timelineLabel = 'Activity Timeline',
  });

  final String title;
  final String? subtitle;
  final List<DsBreadcrumbItem> breadcrumbs;
  final Widget? status;
  final List<Widget> actions;
  final Widget body;
  final List<DsDetailMetaItem> metadata;
  final List<DsTimelineItem> timeline;

  /// Metadata sidebar heading. Defaults to `Details`.
  final String detailsLabel;

  /// Timeline heading. Defaults to `Activity Timeline`.
  final String timelineLabel;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return ColoredBox(
      color: paint.colors.canvas,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 920;

          final sidebar = DsSurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  detailsLabel,
                  style: TextStyle(
                    color: paint.colors.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < metadata.length; i++) ...[
                  Text(
                    metadata[i].label,
                    style: TextStyle(
                      color: paint.colors.muted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  metadata[i].value,
                  if (i < metadata.length - 1) ...[
                    const SizedBox(height: 12),
                    const DsDivider(),
                    const SizedBox(height: 12),
                  ],
                ],
              ],
            ),
          );

          final mainColumn = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              body,
              if (timeline.isNotEmpty) ...[
                const SizedBox(height: 20),
                DsSurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        timelineLabel,
                        style: TextStyle(
                          color: paint.colors.ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 16),
                      DsTimeline(items: timeline),
                    ],
                  ),
                ),
              ],
            ],
          );

          return ListView(
            padding: EdgeInsets.all(paint.brand.spacing.lg),
            children: [
              if (breadcrumbs.isNotEmpty) ...[
                DsBreadcrumbs(items: breadcrumbs),
                const SizedBox(height: 12),
              ],
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: paint.brand.spacing.md,
                runSpacing: paint.brand.spacing.sm,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              color: paint.colors.ink,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          ?status,
                        ],
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(subtitle!, style: TextStyle(color: paint.colors.muted, fontSize: 14)),
                      ],
                    ],
                  ),
                  if (actions.isNotEmpty)
                    Wrap(
                      spacing: paint.brand.spacing.sm,
                      runSpacing: paint.brand.spacing.xs,
                      children: actions,
                    ),
                ],
              ),
              const SizedBox(height: 24),
              if (metadata.isNotEmpty && wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: mainColumn),
                    const SizedBox(width: 20),
                    SizedBox(width: 300, child: sidebar),
                  ],
                )
              else if (metadata.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    sidebar,
                    const SizedBox(height: 20),
                    mainColumn,
                  ],
                )
              else
                mainColumn,
            ],
          );
        },
      ),
    );
  }
}
