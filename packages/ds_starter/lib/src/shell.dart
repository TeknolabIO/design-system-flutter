import 'package:ds_tokens/ds_tokens.dart';
import 'package:flutter/material.dart';

import 'navigation.dart';

/// Responsive admin shell for web, desktop and mobile.
///
/// Compact widths use a bottom navigation bar, medium widths use a rail, and
/// expanded widths use a side navigation. The selected section can expose
/// sub-options and section-specific actions.
class DsAdminShell extends StatelessWidget {
  const DsAdminShell({
    super.key,
    required this.sections,
    required this.selectedSectionId,
    required this.onSectionSelected,
    required this.body,
    this.selectedOptionId,
    this.onOptionSelected,
    this.title,
    this.actions = const [],
    this.userLabel,
  });

  final List<DsNavSection> sections;
  final String selectedSectionId;
  final ValueChanged<String> onSectionSelected;
  final String? selectedOptionId;
  final ValueChanged<String>? onOptionSelected;
  final Widget body;
  final String? title;
  final List<Widget> actions;
  final String? userLabel;

  DsNavSection get _selected {
    return sections.firstWhere(
      (section) => section.id == selectedSectionId,
      orElse: () => sections.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final width = MediaQuery.sizeOf(context).width;
    final windowClass = brand.breakpoints.classify(width);
    final section = _selected;
    final pageTitle = title ?? section.label;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          title: pageTitle,
          section: section,
          selectedOptionId: selectedOptionId,
          onOptionSelected: onOptionSelected,
        ),
        Expanded(child: body),
      ],
    );

    final topBar = AppBar(
      title: Text(brand.brandName),
      actions: [
        ...actions,
        if (userLabel != null)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: brand.spacing.md),
            child: Center(child: Text(userLabel!)),
          ),
      ],
    );

    switch (windowClass) {
      case DsWindowClass.compact:
        return Scaffold(
          appBar: topBar,
          body: content,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _indexOf(selectedSectionId),
            onDestinationSelected: (index) => onSectionSelected(sections[index].id),
            destinations: [
              for (final item in sections)
                NavigationDestination(icon: Icon(item.icon), label: item.label),
            ],
          ),
        );
      case DsWindowClass.medium:
        return Scaffold(
          appBar: topBar,
          body: Row(
            children: [
              NavigationRail(
                selectedIndex: _indexOf(selectedSectionId),
                onDestinationSelected: (index) => onSectionSelected(sections[index].id),
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final item in sections)
                    NavigationRailDestination(
                      icon: Icon(item.icon),
                      label: Text(item.label),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: content),
            ],
          ),
        );
      case DsWindowClass.expanded:
      case DsWindowClass.large:
        return Scaffold(
          appBar: topBar,
          body: Row(
            children: [
              SizedBox(
                width: windowClass == DsWindowClass.large ? 280 : 240,
                child: _SideNavigation(
                  sections: sections,
                  selectedSectionId: selectedSectionId,
                  onSectionSelected: onSectionSelected,
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(child: content),
            ],
          ),
        );
    }
  }

  int _indexOf(String id) {
    final index = sections.indexWhere((section) => section.id == id);
    return index < 0 ? 0 : index;
  }
}

class _SideNavigation extends StatelessWidget {
  const _SideNavigation({
    required this.sections,
    required this.selectedSectionId,
    required this.onSectionSelected,
  });

  final List<DsNavSection> sections;
  final String selectedSectionId;
  final ValueChanged<String> onSectionSelected;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return ListView(
      padding: EdgeInsets.symmetric(vertical: brand.spacing.sm),
      children: [
        for (final section in sections)
          ListTile(
            selected: section.id == selectedSectionId,
            leading: Icon(section.icon),
            title: Text(section.label),
            onTap: () => onSectionSelected(section.id),
          ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.section,
    required this.selectedOptionId,
    required this.onOptionSelected,
  });

  final String title;
  final DsNavSection section;
  final String? selectedOptionId;
  final ValueChanged<String>? onOptionSelected;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        brand.spacing.lg,
        brand.spacing.md,
        brand.spacing.lg,
        brand.spacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
              ),
              for (final action in section.actions)
                Padding(
                  padding: EdgeInsets.only(left: brand.spacing.sm),
                  child: action.icon == null
                      ? TextButton(
                          onPressed: action.onPressed,
                          child: Text(action.label),
                        )
                      : TextButton.icon(
                          onPressed: action.onPressed,
                          icon: Icon(action.icon),
                          label: Text(action.label),
                        ),
                ),
            ],
          ),
          if (section.options.isNotEmpty) ...[
            SizedBox(height: brand.spacing.sm),
            Wrap(
              spacing: brand.spacing.sm,
              children: [
                for (final option in section.options)
                  ChoiceChip(
                    label: Text(option.label),
                    selected: option.id == selectedOptionId,
                    onSelected: (_) => onOptionSelected?.call(option.id),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
