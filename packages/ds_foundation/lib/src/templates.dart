import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter/material.dart';

import 'look.dart';
import 'molecules.dart';
import 'organisms.dart';

/// Top bar, optional side navigation, footer and responsive body.
class DsAppShell extends StatelessWidget {
  const DsAppShell({
    super.key,
    required this.title,
    required this.body,
    this.navItems = const [],
    this.selectedNavId,
    this.onNavSelected,
    this.topActions = const [],
    this.footer,
    this.sideNavTone = DsSideNavTone.surface,
  });

  final String title;
  final Widget body;
  final List<DsNavItem> navItems;
  final String? selectedNavId;
  final ValueChanged<String>? onNavSelected;
  final List<Widget> topActions;
  final Widget? footer;
  final DsSideNavTone sideNavTone;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final window = paint.brand.breakpoints.classify(constraints.maxWidth);
        final compact = window == DsWindowClass.compact;
        final collapsed = window == DsWindowClass.medium;
        final showSide = navItems.isNotEmpty && !compact;
        return ColoredBox(
          color: paint.colors.canvas,
          child: Column(
            children: [
              DsTopBar(title: title, actions: topActions),
              Expanded(
                child: Row(
                  children: [
                    if (showSide)
                      DsSideNav(
                        items: navItems,
                        selectedId: selectedNavId ?? navItems.first.id,
                        onSelected: onNavSelected,
                        collapsed: collapsed,
                        tone: sideNavTone,
                      ),
                    Expanded(child: body),
                  ],
                ),
              ),
              if (compact && navItems.isNotEmpty)
                NavigationBar(
                  selectedIndex: mathMax(0, navItems.indexWhere((item) => item.id == selectedNavId)),
                  onDestinationSelected: (index) => onNavSelected?.call(navItems[index].id),
                  destinations: [
                    for (final item in navItems)
                      NavigationDestination(icon: Icon(item.icon), label: item.label),
                  ],
                ),
              ?footer,
            ],
          ),
        );
      },
    );
  }
}

int mathMax(int a, int b) => a > b ? a : b;

/// Page header, actions, responsive metric grid and body.
class DsHubTemplate extends StatelessWidget {
  const DsHubTemplate({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.metrics = const [],
    required this.body,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final List<Widget> metrics;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1024
            ? 4
            : constraints.maxWidth >= 640
                ? 2
                : 1;
        return ListView(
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
                    Text(title, style: TextStyle(color: paint.colors.ink, fontSize: 24, fontWeight: FontWeight.w700)),
                    if (subtitle != null) Text(subtitle!, style: TextStyle(color: paint.colors.muted)),
                  ],
                ),
                Wrap(spacing: paint.brand.spacing.sm, children: actions),
              ],
            ),
            if (metrics.isNotEmpty) ...[
              SizedBox(height: paint.brand.spacing.lg),
              GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: paint.brand.spacing.md,
                mainAxisSpacing: paint.brand.spacing.md,
                childAspectRatio: columns == 1 ? 2.6 : 1.7,
                children: metrics,
              ),
            ],
            SizedBox(height: paint.brand.spacing.lg),
            body,
          ],
        );
      },
    );
  }
}

/// Centered card, max width 420, for login, signup and password recovery.
class DsAuthTemplate extends StatelessWidget {
  const DsAuthTemplate({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.footer,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return ColoredBox(
      color: paint.colors.canvas,
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(paint.brand.spacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: DsSurfaceCard(
              padding: EdgeInsets.all(paint.brand.spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: TextStyle(color: paint.colors.ink, fontSize: 22, fontWeight: FontWeight.w700)),
                  if (subtitle != null) ...[
                    SizedBox(height: paint.brand.spacing.xs),
                    Text(subtitle!, style: TextStyle(color: paint.colors.muted)),
                  ],
                  SizedBox(height: paint.brand.spacing.lg),
                  child,
                  if (footer != null) ...[
                    SizedBox(height: paint.brand.spacing.md),
                    footer!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Header, actions and a surface card holding a form or table inside a shell.
class DsSectionTemplate extends StatelessWidget {
  const DsSectionTemplate({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final paint = DsPaint.of(context);
    return ListView(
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
                Text(title, style: TextStyle(color: paint.colors.ink, fontSize: 22, fontWeight: FontWeight.w700)),
                if (subtitle != null) Text(subtitle!, style: TextStyle(color: paint.colors.muted)),
              ],
            ),
            Wrap(spacing: paint.brand.spacing.sm, children: actions),
          ],
        ),
        SizedBox(height: paint.brand.spacing.md),
        DsSurfaceCard(child: child),
      ],
    );
  }
}
